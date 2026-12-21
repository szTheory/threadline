defmodule Threadline.Policy.RedactionPresenterTest do
  use ExUnit.Case, async: true

  alias Threadline.Capture.{RedactionPolicy, TriggerCaptureConfig, TriggerSQL}
  alias Threadline.Policy.RedactionPresenter

  describe "TriggerCaptureConfig.load/1" do
    test "normalizes and validates configured tables" do
      config = [
        tables: %{
          users: %{
            exclude: [:password_hash],
            mask: ["email"],
            mask_placeholder: "[MASKED]"
          }
        }
      ]

      loaded = TriggerCaptureConfig.load(config)

      assert Map.keys(loaded) == ["users"]
      assert Keyword.get(loaded["users"], :exclude) == ["password_hash"]
      assert Keyword.get(loaded["users"], :mask) == ["email"]
      assert Keyword.get(loaded["users"], :mask_placeholder) == "[MASKED]"
    end

    test "raises through the canonical overlap validator" do
      assert_raise ArgumentError, ~r/exclude and mask overlap/, fn ->
        TriggerCaptureConfig.load(tables: %{users: [exclude: ["email"], mask: ["email"]]})
      end
    end

    test "raises through the canonical placeholder validator" do
      assert_raise ArgumentError, ~r/placeholder/, fn ->
        TriggerCaptureConfig.load(tables: %{users: [mask: ["email"], mask_placeholder: ""]})
      end
    end
  end

  describe "build_report/2" do
    test "treats config-only empty policy and legacy global trigger as a match" do
      report =
        RedactionPresenter.build_report(
          %{"accounts" => []},
          [
            %{
              table: "accounts",
              trigger_name: "threadline_audit_accounts",
              function_name: "threadline_capture_changes",
              function_language: "plpgsql",
              function_source: TriggerSQL.install_function()
            }
          ]
        )

      assert report.summary == %{
               drift_detected: 0,
               could_not_introspect: 0,
               config_matches_deployed: 1
             }

      assert [
               %{
                 table: "accounts",
                 status: :config_matches_deployed,
                 diff: %{placeholder_mismatch: false}
               }
             ] =
               report.tables
    end

    test "matches a configured exclude and mask policy against generated SQL" do
      report =
        RedactionPresenter.build_report(
          %{
            "users" => [
              exclude: ["password_hash"],
              mask: ["email"],
              mask_placeholder: RedactionPolicy.default_placeholder()
            ]
          },
          [
            %{
              table: "users",
              trigger_name: "threadline_audit_users",
              function_name: "threadline_capture_changes_users",
              function_language: "plpgsql",
              function_source:
                TriggerSQL.install_function_for_table("users",
                  exclude: ["password_hash"],
                  mask: ["email"],
                  store_changed_from: true
                )
            }
          ]
        )

      assert [%{status: :config_matches_deployed, diff: diff}] = report.tables
      assert diff.exclude_only_in_config == []
      assert diff.exclude_only_in_deployed == []
      assert diff.mask_only_in_config == []
      assert diff.mask_only_in_deployed == []
      refute diff.placeholder_mismatch
    end

    test "matches a generated per-table function body with multiple exclusions" do
      source =
        "users"
        |> TriggerSQL.install_function_for_table(
          exclude: ["password_hash", "recovery_code"],
          store_changed_from: true
        )
        |> generated_function_body!()

      refute source =~ "CREATE OR REPLACE FUNCTION"
      refute source =~ "LANGUAGE plpgsql"
      assert source =~ "IF TG_OP = 'DELETE' THEN"

      report =
        RedactionPresenter.build_report(
          %{"users" => [exclude: ["password_hash", "recovery_code"]]},
          [
            %{
              table: "users",
              trigger_name: "threadline_audit_users",
              function_name: "threadline_capture_changes_users",
              function_language: "plpgsql",
              function_source: source
            }
          ]
        )

      assert [
               %{
                 status: :config_matches_deployed,
                 deployed: %{exclude: ["password_hash", "recovery_code"]},
                 diff: diff
               }
             ] = report.tables

      assert diff == %{
               exclude_only_in_config: [],
               exclude_only_in_deployed: [],
               mask_only_in_config: [],
               mask_only_in_deployed: [],
               placeholder_mismatch: false
             }
    end

    test "rejects equal-count generated INSERT and UPDATE exclusion disagreement" do
      body =
        "users"
        |> TriggerSQL.install_function_for_table(
          exclude: ["password_hash", "recovery_code"],
          store_changed_from: true
        )
        |> generated_function_body!()

      insert_marker = "ELSIF TG_OP = 'INSERT' THEN"
      insert_end_marker = "v_changed_fields := NULL;"
      [before_insert, after_insert_marker] = String.split(body, insert_marker, parts: 2)
      [insert_arm, after_insert] = String.split(after_insert_marker, insert_end_marker, parts: 2)

      assert Enum.sort(exclusion_statements(insert_arm)) == ["password_hash", "recovery_code"]
      assert Enum.sort(exclusion_statements(after_insert)) == ["password_hash", "recovery_code"]
      assert length(exclusion_statements(insert_arm)) == 2
      assert length(exclusion_statements(after_insert)) == 2

      recovery_statement = "v_data_after := v_data_after - 'recovery_code';"
      password_statement = "v_data_after := v_data_after - 'password_hash';"
      assert length(String.split(insert_arm, recovery_statement)) == 2
      assert length(String.split(after_insert, password_statement)) == 2

      mutated_insert_arm =
        String.replace(
          insert_arm,
          recovery_statement,
          "v_data_after := v_data_after - 'password_hash';",
          global: false
        )

      mutated_update_arm =
        String.replace(
          after_insert,
          password_statement,
          "v_data_after := v_data_after - 'recovery_code';",
          global: false
        )

      mutated_body =
        before_insert <>
          insert_marker <>
          mutated_insert_arm <>
          insert_end_marker <>
          mutated_update_arm

      {mutated_insert, mutated_update} = generated_exclusion_arms!(mutated_body)
      insert_exclusions = Enum.sort(exclusion_statements(mutated_insert))
      update_exclusions = Enum.sort(exclusion_statements(mutated_update))

      assert insert_exclusions == ["password_hash", "password_hash"]
      assert update_exclusions == ["recovery_code", "recovery_code"]
      refute insert_exclusions == update_exclusions

      assert Enum.frequencies(exclusion_statements(mutated_body)) == %{
               "password_hash" => 2,
               "recovery_code" => 2
             }

      configured = %{"users" => [exclude: ["password_hash", "recovery_code"]]}

      report_for = fn function_source ->
        RedactionPresenter.build_report(
          configured,
          [
            %{
              table: "users",
              trigger_name: "threadline_audit_users",
              function_name: "threadline_capture_changes_users",
              function_language: "plpgsql",
              function_source: function_source
            }
          ]
        )
      end

      baseline = report_for.(body)
      disagreement = report_for.(mutated_body)
      [baseline_row] = baseline.tables
      [disagreement_row] = disagreement.tables

      assert {
               baseline_row.status,
               disagreement_row.status,
               disagreement_row.warning,
               disagreement_row.deployed
             } ==
               {
                 :config_matches_deployed,
                 :could_not_introspect,
                 "Deployed trigger SQL contained ambiguous redaction fragments.",
                 nil
               }
    end

    test "matches generated global and per-table exclusion combinations" do
      cases = [
        %{
          label: "global legacy zero exclusions",
          table: "accounts",
          function_name: "threadline_capture_changes",
          source: TriggerSQL.install_function(),
          configured: [],
          expected_exclude: [],
          expected_mask: []
        },
        %{
          label: "global masked zero exclusions",
          table: "accounts",
          function_name: "threadline_capture_changes",
          source: TriggerSQL.install_function(mask: ["email"]),
          configured: [mask: ["email"]],
          expected_exclude: [],
          expected_mask: ["email"]
        },
        %{
          label: "global one exclusion",
          table: "accounts",
          function_name: "threadline_capture_changes",
          source: TriggerSQL.install_function(exclude: ["password_hash"]),
          configured: [exclude: ["password_hash"]],
          expected_exclude: ["password_hash"],
          expected_mask: []
        },
        %{
          label: "global multiple exclusions",
          table: "accounts",
          function_name: "threadline_capture_changes",
          source: TriggerSQL.install_function(exclude: ["recovery_code", "password_hash"]),
          configured: [exclude: ["recovery_code", "password_hash"]],
          expected_exclude: ["password_hash", "recovery_code"],
          expected_mask: []
        },
        %{
          label: "per-table zero exclusions with prior values",
          table: "users",
          function_name: "threadline_capture_changes_users",
          source: TriggerSQL.install_function_for_table("users", store_changed_from: true),
          configured: [],
          expected_exclude: [],
          expected_mask: []
        },
        %{
          label: "per-table one exclusion with prior values",
          table: "users",
          function_name: "threadline_capture_changes_users",
          source:
            TriggerSQL.install_function_for_table("users",
              exclude: ["password_hash"],
              store_changed_from: true
            ),
          configured: [exclude: ["password_hash"]],
          expected_exclude: ["password_hash"],
          expected_mask: []
        },
        %{
          label: "per-table multiple exclusions with prior values",
          table: "users",
          function_name: "threadline_capture_changes_users",
          source:
            TriggerSQL.install_function_for_table("users",
              exclude: ["recovery_code", "password_hash"],
              store_changed_from: true
            ),
          configured: [exclude: ["recovery_code", "password_hash"]],
          expected_exclude: ["password_hash", "recovery_code"],
          expected_mask: []
        },
        %{
          label: "per-table one exclusion without prior values",
          table: "users",
          function_name: "threadline_capture_changes_users",
          source: TriggerSQL.install_function_for_table("users", exclude: ["password_hash"]),
          configured: [exclude: ["password_hash"]],
          expected_exclude: ["password_hash"],
          expected_mask: []
        },
        %{
          label: "per-table multiple exclusions without prior values",
          table: "users",
          function_name: "threadline_capture_changes_users",
          source:
            TriggerSQL.install_function_for_table("users",
              exclude: ["recovery_code", "password_hash"]
            ),
          configured: [exclude: ["recovery_code", "password_hash"]],
          expected_exclude: ["password_hash", "recovery_code"],
          expected_mask: []
        },
        %{
          label: "per-table zero exclusions and mask without prior values",
          table: "users",
          function_name: "threadline_capture_changes_users",
          source: TriggerSQL.install_function_for_table("users", mask: ["email"]),
          configured: [mask: ["email"]],
          expected_exclude: [],
          expected_mask: ["email"]
        },
        %{
          label: "per-table masked multiple exclusions with prior values",
          table: "users",
          function_name: "threadline_capture_changes_users",
          source:
            TriggerSQL.install_function_for_table("users",
              exclude: ["recovery_code", "password_hash"],
              mask: ["email"],
              store_changed_from: true
            ),
          configured: [exclude: ["recovery_code", "password_hash"], mask: ["email"]],
          expected_exclude: ["password_hash", "recovery_code"],
          expected_mask: ["email"]
        },
        %{
          label: "per-table masked multiple exclusions without prior values",
          table: "users",
          function_name: "threadline_capture_changes_users",
          source:
            TriggerSQL.install_function_for_table("users",
              exclude: ["recovery_code", "password_hash"],
              mask: ["email"]
            ),
          configured: [exclude: ["recovery_code", "password_hash"], mask: ["email"]],
          expected_exclude: ["password_hash", "recovery_code"],
          expected_mask: ["email"]
        }
      ]

      for fixture <- cases do
        source = generated_function_body!(fixture.source)

        report =
          RedactionPresenter.build_report(
            %{fixture.table => fixture.configured},
            [
              %{
                table: fixture.table,
                trigger_name: "threadline_audit_#{fixture.table}",
                function_name: fixture.function_name,
                function_language: "plpgsql",
                function_source: source
              }
            ]
          )

        assert [
                 %{
                   status: :config_matches_deployed,
                   deployed: %{exclude: deployed_exclude, mask: deployed_mask},
                   diff: diff
                 }
               ] = report.tables,
               fixture.label

        assert deployed_exclude == fixture.expected_exclude, fixture.label
        assert deployed_mask == fixture.expected_mask, fixture.label

        assert diff == %{
                 exclude_only_in_config: [],
                 exclude_only_in_deployed: [],
                 mask_only_in_config: [],
                 mask_only_in_deployed: [],
                 placeholder_mismatch: false
               },
               fixture.label
      end
    end

    test "reports generated deployed exclusions as precise policy drift" do
      source =
        "users"
        |> TriggerSQL.install_function_for_table(
          exclude: ["password_hash", "deployed_secret"],
          store_changed_from: true
        )
        |> generated_function_body!()

      report =
        RedactionPresenter.build_report(
          %{"users" => [exclude: ["password_hash", "recovery_code"]]},
          [
            %{
              table: "users",
              trigger_name: "threadline_audit_users",
              function_name: "threadline_capture_changes_users",
              function_language: "plpgsql",
              function_source: source
            }
          ]
        )

      assert [
               %{
                 status: :drift_detected,
                 deployed: %{exclude: ["deployed_secret", "password_hash"]},
                 diff: diff
               }
             ] = report.tables

      assert diff == %{
               exclude_only_in_config: ["recovery_code"],
               exclude_only_in_deployed: ["deployed_secret"],
               mask_only_in_config: [],
               mask_only_in_deployed: [],
               placeholder_mismatch: false
             }
    end

    test "surfaces placeholder mismatch as drift" do
      report =
        RedactionPresenter.build_report(
          %{"users" => [mask: ["email"], mask_placeholder: "[MASK-A]"]},
          [
            %{
              table: "users",
              trigger_name: "threadline_audit_users",
              function_name: "threadline_capture_changes_users",
              function_language: "plpgsql",
              function_source:
                TriggerSQL.install_function_for_table("users",
                  mask: ["email"],
                  mask_placeholder: "[MASK-B]",
                  store_changed_from: true
                )
            }
          ]
        )

      assert [%{status: :drift_detected, diff: diff}] = report.tables
      assert diff.placeholder_mismatch
      assert diff.mask_only_in_config == []
      assert diff.mask_only_in_deployed == []
    end

    test "treats missing configured-table trigger as drift" do
      report = RedactionPresenter.build_report(%{"users" => [mask: ["email"]]}, [])

      assert [%{status: :drift_detected, warning: warning}] = report.tables
      assert warning == "No deployed Threadline trigger found for configured table."
    end

    test "treats a missing trigger as drift when the configured policy is empty" do
      report = RedactionPresenter.build_report(%{"users" => []}, [])

      assert report.summary == %{
               drift_detected: 1,
               could_not_introspect: 0,
               config_matches_deployed: 0
             }

      assert [
               %{
                 status: :drift_detected,
                 configured: %{exclude: [], mask: [], mask_placeholder: "[REDACTED]"},
                 deployed: nil,
                 warning: "No deployed Threadline trigger found for configured table."
               }
             ] = report.tables
    end

    test "treats deployed-only redaction as drift" do
      report =
        RedactionPresenter.build_report(
          %{},
          [
            %{
              table: "users",
              trigger_name: "threadline_audit_users",
              function_name: "threadline_capture_changes_users",
              function_language: "plpgsql",
              function_source:
                TriggerSQL.install_function_for_table("users",
                  exclude: ["password_hash"],
                  store_changed_from: true
                )
            }
          ]
        )

      assert [%{status: :drift_detected, diff: diff}] = report.tables
      assert diff.exclude_only_in_deployed == ["password_hash"]
      assert diff.exclude_only_in_config == []
    end

    test "fails closed for malformed function source" do
      report =
        RedactionPresenter.build_report(
          %{"users" => [mask: ["email"]]},
          [
            %{
              table: "users",
              trigger_name: "threadline_audit_users",
              function_name: "threadline_capture_changes_users",
              function_language: "plpgsql",
              function_source:
                "CREATE FUNCTION weird() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN RETURN NEW; END; $$"
            }
          ]
        )

      assert [%{status: :could_not_introspect, hint: hint}] = report.tables
      assert hint =~ "Rerun `mix threadline.gen.triggers`"
    end

    test "fails closed for unsupported function language" do
      global_source = TriggerSQL.install_function()

      for source <- [global_source, generated_function_body!(global_source)] do
        report =
          RedactionPresenter.build_report(
            %{"users" => []},
            [
              %{
                table: "users",
                trigger_name: "threadline_audit_users",
                function_name: "threadline_capture_changes_users",
                function_language: "sql",
                function_source: source
              }
            ]
          )

        assert [%{status: :could_not_introspect, warning: warning}] = report.tables
        assert warning == "Unsupported trigger function language: sql."
      end
    end

    test "fails closed when the generated outer UPDATE boundary is missing" do
      ddl =
        TriggerSQL.install_function_for_table("users",
          exclude: ["password_hash"],
          mask: ["email"],
          store_changed_from: true
        )

      configured = %{"users" => [exclude: ["password_hash"], mask: ["email"]]}

      for {source_shape, source} <- [
            ddl: ddl,
            body: generated_function_body!(ddl)
          ] do
        outer_update_else = "\n  ELSE\n"

        assert length(String.split(source, outer_update_else)) == 2
        assert source =~ "IF v_row ? 'id' THEN\n"
        assert source =~ "\n      ELSE\n"

        deployed_row = %{
          table: "users",
          trigger_name: "threadline_audit_users",
          function_name: "threadline_capture_changes_users",
          function_language: "plpgsql",
          function_source: source
        }

        baseline = RedactionPresenter.build_report(configured, [deployed_row])
        assert [%{status: :config_matches_deployed}] = baseline.tables

        missing_update_boundary =
          String.replace(
            source,
            outer_update_else,
            "\n  ELSIF TG_OP = 'TRUNCATE' THEN\n",
            global: false
          )

        refute missing_update_boundary =~ outer_update_else
        assert missing_update_boundary =~ "\n      ELSE\n"

        report =
          RedactionPresenter.build_report(configured, [
            %{deployed_row | function_source: missing_update_boundary}
          ])

        assert [
                 %{
                   status: :could_not_introspect,
                   deployed: nil,
                   warning: "Deployed trigger SQL contained ambiguous redaction fragments."
                 }
               ] = report.tables,
               "expected the missing outer UPDATE boundary to fail closed in #{source_shape}"
      end
    end

    test "maps every supported introspection failure to its exact operator warning" do
      full_source =
        TriggerSQL.install_function_for_table("users",
          exclude: ["password_hash"],
          mask: ["email"],
          mask_placeholder: "[MASKED]",
          store_changed_from: true
        )

      mask_fragment =
        "v_data_after := v_data_after || jsonb_build_object('email', to_jsonb('[MASKED]'::text));"

      for {source_shape, source} <- [
            ddl: full_source,
            body: generated_function_body!(full_source)
          ] do
        cases = [
          {:unexpected_function_name, "not_threadline", source,
           "Deployed trigger function name is not a Threadline-generated shape."},
          {:unexpected_function_shape, "threadline_capture_changes_users",
           String.replace(source, "audit_transactions", "other_transactions"),
           "Deployed trigger SQL did not match the expected Threadline trigger shape."},
          {:ambiguous_fragment_repetition, "threadline_capture_changes_users",
           String.replace(
             source,
             "v_data_after := v_data_after - 'password_hash';",
             "v_data_after := v_data_after - 'different_column';",
             global: false
           ), "Deployed trigger SQL contained ambiguous redaction fragments."},
          {:extra_exclusion_outside_operation_arms, "threadline_capture_changes_users",
           source <> "\nv_data_after := v_data_after - 'password_hash';\n",
           "Deployed trigger SQL contained ambiguous redaction fragments."},
          {:missing_generated_insert_arm, "threadline_capture_changes_users",
           String.replace(source, "ELSIF TG_OP = 'INSERT' THEN", "IF TG_OP = 'INSERT' THEN"),
           "Deployed trigger SQL contained ambiguous redaction fragments."},
          {:unexpected_mask_fragment, "threadline_capture_changes_users",
           String.replace(
             source,
             mask_fragment,
             "v_data_after := v_data_after || jsonb_build_object('email');"
           ), "Deployed trigger SQL contained an unsupported mask fragment."},
          {:unexpected_mask_columns_fragment, "threadline_capture_changes_users",
           String.replace(
             source,
             "WHEN u.k = ANY(ARRAY['email']::text[])",
             "WHEN u.k = ANY(ARRAY[email]::text[])"
           ), "Deployed trigger SQL contained an unsupported changed_from mask fragment."},
          {:changed_from_mask_mismatch, "threadline_capture_changes_users",
           String.replace(
             source,
             "THEN to_jsonb('[MASKED]'::text)",
             "THEN to_jsonb('[OTHER]'::text)"
           ), "Deployed trigger SQL contained inconsistent mask behavior across fragments."},
          {:ambiguous_masking, "threadline_capture_changes_users",
           source <>
             "\n#{String.replace(mask_fragment, "'email'", "'display_name'")}\n#{String.replace(mask_fragment, "'email'", "'display_name'")}\n",
           "Deployed trigger SQL contained ambiguous masking fragments."},
          {:ambiguous_mask_placeholder, "threadline_capture_changes_users",
           String.replace(
             source,
             mask_fragment,
             "v_data_after := v_data_after || jsonb_build_object('email', to_jsonb('[MASKED]'::text), 'display_name', to_jsonb('[OTHER]'::text));"
           ), "Deployed trigger SQL contained multiple mask placeholders."},
          {:ambiguous_changed_from_mask, "threadline_capture_changes_users",
           source <>
             "\n-- WHEN u.k = ANY(ARRAY['display_name']::text[]) THEN to_jsonb('[MASKED]'::text)\n",
           "Deployed trigger SQL contained ambiguous changed_from masking."}
        ]

        for {reason, function_name, mutated_source, expected_warning} <- cases do
          report =
            RedactionPresenter.build_report(
              %{"users" => [exclude: ["password_hash"], mask: ["email"]]},
              [
                %{
                  table: "users",
                  trigger_name: "threadline_audit_users",
                  function_name: function_name,
                  function_language: "plpgsql",
                  function_source: mutated_source
                }
              ]
            )

          assert [%{status: :could_not_introspect, warning: ^expected_warning}] = report.tables,
                 "expected exact warning for #{inspect(reason)} in #{source_shape}"
        end
      end
    end

    test "preserves canonical section ordering and alphabetical order within sections" do
      report =
        RedactionPresenter.build_report(
          %{
            "delta" => [mask: ["email"]],
            "bravo" => [mask: ["email"]],
            "alpha" => [],
            "charlie" => []
          },
          [
            %{
              table: "alpha",
              trigger_name: "threadline_audit_alpha",
              function_name: "threadline_capture_changes",
              function_language: "plpgsql",
              function_source: TriggerSQL.install_function()
            },
            %{
              table: "bravo",
              trigger_name: "threadline_audit_bravo",
              function_name: "threadline_capture_changes_bravo",
              function_language: "plpgsql",
              function_source:
                TriggerSQL.install_function_for_table("bravo",
                  mask: ["email"],
                  mask_placeholder: "[DIFFERENT]",
                  store_changed_from: true
                )
            },
            %{
              table: "charlie",
              trigger_name: "threadline_audit_charlie",
              function_name: "threadline_capture_changes_charlie",
              function_language: "plpgsql",
              function_source: "not threadline sql"
            }
          ]
        )

      assert Keyword.keys(report.grouped) == [
               :drift_detected,
               :could_not_introspect,
               :config_matches_deployed
             ]

      assert Enum.map(report.grouped[:drift_detected], & &1.table) == ["bravo", "delta"]
      assert Enum.map(report.grouped[:could_not_introspect], & &1.table) == ["charlie"]
      assert Enum.map(report.grouped[:config_matches_deployed], & &1.table) == ["alpha"]
    end

    test "never surfaces sample values in configured or deployed policy fields" do
      report =
        RedactionPresenter.build_report(
          %{"users" => [exclude: ["password_hash"], mask: ["email"]]},
          [
            %{
              table: "users",
              trigger_name: "threadline_audit_users",
              function_name: "threadline_capture_changes_users",
              function_language: "plpgsql",
              function_source:
                TriggerSQL.install_function_for_table("users",
                  exclude: ["password_hash"],
                  mask: ["email"],
                  store_changed_from: true
                )
            }
          ]
        )

      [row] = report.tables

      inspect(row)
      |> then(fn rendered ->
        refute rendered =~ "alice@example.com"
        refute rendered =~ "secret"
      end)
    end

    test "does not include raw source canaries in a normalized policy report" do
      source =
        TriggerSQL.install_function_for_table("users",
          mask: ["email"],
          store_changed_from: true
        ) <>
          "\n-- raw-trigger-sql-canary-241 SELECT 'sample-value-canary-241';\n-- redacted-value-canary-241\n"

      report =
        RedactionPresenter.build_report(
          %{"users" => [mask: ["email"]]},
          [
            %{
              table: "users",
              trigger_name: "threadline_audit_users",
              function_name: "threadline_capture_changes_users",
              function_language: "plpgsql",
              function_source: source
            }
          ]
        )

      rendered_report = inspect(report)
      refute rendered_report =~ "raw-trigger-sql-canary-241"
      refute rendered_report =~ "sample-value-canary-241"
      refute rendered_report =~ "redacted-value-canary-241"
    end
  end

  describe "build_report/3 selected host schema" do
    test "matches schema-qualified configured tables to deployed rows in selected host schema" do
      report =
        RedactionPresenter.build_report(
          %{
            "public.tickets" => [mask: ["email"]],
            "support.tickets" => [
              exclude: ["password_hash"],
              mask: ["email"],
              mask_placeholder: RedactionPolicy.default_placeholder()
            ]
          },
          [
            %{
              table: "tickets",
              trigger_name: "threadline_audit_support_tickets",
              function_name: "threadline_capture_changes_support_tickets",
              function_language: "plpgsql",
              function_source:
                TriggerSQL.install_function_for_table("support.tickets",
                  exclude: ["password_hash"],
                  mask: ["email"],
                  store_changed_from: true
                )
            }
          ],
          schema: "support"
        )

      assert [
               %{
                 table: "support.tickets",
                 table_schema: "support",
                 table_name: "tickets",
                 status: :config_matches_deployed
               }
             ] = report.tables
    end

    test "keeps bare configured table names as public-schema shorthand" do
      report =
        RedactionPresenter.build_report(
          %{
            "tickets" => [mask: ["email"]],
            "support.tickets" => [mask: ["email"]]
          },
          [],
          schema: "support"
        )

      assert [%{table: "support.tickets", table_schema: "support", table_name: "tickets"}] =
               report.tables
    end
  end

  defp generated_function_body!(ddl) do
    case Regex.run(~r/\$threadline_trigger\$(.*?)\$threadline_trigger\$/s, ddl,
           capture: :all_but_first
         ) do
      [body] -> body
      _ -> flunk("expected generated DDL with matching $threadline_trigger$ delimiters")
    end
  end

  defp generated_exclusion_arms!(body) do
    [_, after_insert_marker] = String.split(body, "ELSIF TG_OP = 'INSERT' THEN", parts: 2)

    [insert_arm, after_insert] =
      String.split(after_insert_marker, "v_changed_fields := NULL;", parts: 2)

    [_, after_update_assignment] = String.split(after_insert, "v_data_after := v_row;", parts: 2)

    [update_arm, _] =
      String.split(after_update_assignment, "SELECT array_agg(n.key ORDER BY n.key)", parts: 2)

    {insert_arm, update_arm}
  end

  defp exclusion_statements(source) do
    Regex.scan(~r/v_data_after := v_data_after - '([^']+)';/, source, capture: :all_but_first)
    |> List.flatten()
  end
end
