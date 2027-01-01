defmodule ThreadlinePhoenixWeb.Storybook.Fixtures do
  @moduledoc false

  alias Threadline.Capture.Naming
  alias Threadline.Health.{KeyDriftFindings, TriggerFindings}
  alias Threadline.Health.Verdict
  alias Threadline.OperatorSurface.StressFixtures
  alias Threadline.OperatorSurface.Coverage.Snapshot

  @coverage_checked_at ~U[2026-05-26 14:30:00Z]
  @replydock_tables ~w(agents org_memberships organizations ticket_attachments ticket_replies tickets)
  @long_table "customer_satisfaction_survey_response_attachment_archive_2019"
  @long_off_table "outbound_carrier_return_label_delivery_attempt_history"
  @unsafe_table "legacy-helpdesk import"
  @long_schema "replydock_support_archive_carrier_return_label_delivery_history"
  @redaction_long_table "customer_satisfaction_survey_response_attachment_archive_2019"

  @theme_modes ~w(dark light system)

  @ugly_cases ~w(
    long_id
    long_string
    non_ascii
    null_fields
    mixed_severity
    permission_denied
    stale
    reconnecting
    pagination_boundary
    timezone_boundary
    disabled
    error
    empty
    zero_count
  )

  @stress_story_allowlist %{
    "empty" => "state.empty",
    "error" => "state.unavailable-down",
    "mixed_severity" => "state.mixed-severity",
    "null_fields" => "state.null-fields",
    "pagination_boundary" => "state.pagination-boundary",
    "permission_denied" => "state.permission-denied",
    "reconnecting" => "state.stale-reconnecting",
    "stale" => "state.stale",
    "timezone_boundary" => "state.timezone-boundary",
    "zero_count" => "state.empty"
  }

  @group_story_allowlist %{"detail_header" => "group.detail-header.current"}

  @samples %{
    "long_id" =>
      "req_4521_carrier_return_label_regenerate_fr_CA_c786935f20e84a2d8cf5bd62be498113",
    "long_string" =>
      "The first return label expired before the customer could print it. " <>
        "Maya Chen reopened ticket #4521 and requested a replacement from the carrier.",
    "non_ascii" => "Le transporteur a confirmé le retour de la commande 東京-42 à 09:45.",
    "null_fields" => %{previous: nil, current: "policy.retention_window_days", rendered: "null"},
    "mixed_severity" => [
      %{label: "Coverage", severity: "success", count: 18},
      %{label: "Audit cleanup", severity: "warning", count: 2},
      %{label: "Redaction", severity: "danger", count: 1}
    ],
    "permission_denied" => %{
      heading: "You do not have access to this audit data",
      capability: "audit:read"
    },
    "stale" => %{as_of: "2026-06-27 01:12:00Z", object_label: "Timeline entries"},
    "reconnecting" => %{status: "reconnecting", disabled: true},
    "pagination_boundary" => %{shown: 50, match_count: 10_001, has_older: true, has_newer: false},
    "timezone_boundary" => %{
      utc: "2026-06-27T01:12:00Z",
      local: "2026-06-26 21:12 America/New_York"
    },
    "disabled" => %{disabled: true, reason: "Refresh is disabled while source is reconnecting"},
    "error" => %{title: "Could not load audit data", logs_label: "application logs"},
    "empty" => %{title: "No audit changes yet", count: 0},
    "zero_count" => %{count: 0, label: "0 matching changes"}
  }

  @doc false
  def theme_modes do
    stress_modes = StressFixtures.theme_modes()
    Enum.filter(@theme_modes, &(&1 in stress_modes))
  end

  @doc false
  def ugly_cases, do: @ugly_cases

  @doc false
  def sample(case_name) when is_binary(case_name), do: Map.fetch!(@samples, case_name)

  @doc false
  def replydock_correlation_refs do
    %{
      ordinary: acme_4521_transaction().correlation,
      long: "req_4521_reply_and_close_bfac351956d64c14bf24d063114c90f8",
      non_ascii: "req_東京_42_再開"
    }
  end

  @doc false
  def acme_4521_transaction do
    %{
      ticket: "ReplyDock ticket #4521",
      audit_action: "ticket_replied_and_closed",
      actor: "maya.chen@replydock.example",
      correlation: "req_4521_reply_and_close",
      changes: [
        %{
          table: "ticket_replies",
          operation: :insert,
          fields: [
            %{
              name: "body",
              before_value: "(absent)",
              after_value: "I've sent a new return label. Give it a few minutes to arrive."
            },
            %{name: "internal_note_body", before_value: "(absent)", after_value: "[REDACTED]"}
          ]
        },
        %{
          table: "tickets",
          operation: :update,
          fields: [%{name: "status", before_value: "open", after_value: "closed"}]
        }
      ]
    }
  end

  @doc """
  One stored row change for each field comparison state, with the columns
  `audit_changes` holds. The story reads each through `Threadline.ChangeDiff`,
  as the transaction page does.
  """
  def field_comparison_changes do
    %{changes: [reply, ticket]} = acme_4521_transaction()
    [status] = ticket.fields

    %{
      insert:
        stored_change("insert", reply.table, Map.new(reply.fields, &{&1.name, &1.after_value})),
      update: stored_update(ticket.table, status.name, status.before_value, status.after_value),
      # A table captured without earlier values stores no `changed_from`.
      not_stored: %{
        stored_update(ticket.table, status.name, status.before_value, status.after_value)
        | changed_from: nil
      },
      redacted: stored_update(reply.table, "internal_note_body", "[REDACTED]", "[REDACTED]"),
      null_value: stored_update(ticket.table, "assigned_to", "maya.chen@replydock.example", nil),
      omitted: %{stored_update(ticket.table, "priority", "normal", "high") | changed_from: %{}},
      absent: %{stored_update(ticket.table, "priority", "normal", "high") | data_after: %{}},
      json:
        stored_update(
          ticket.table,
          "delivery_details",
          %{"carrier" => "PX", "status" => "label_created"},
          %{
            "carrier" => "PX",
            "status" => "in_transit",
            "reference" => "return-label-4521-東京-warehouse-04"
          }
        ),
      long_text:
        stored_update(
          reply.table,
          "customer_support_message_body",
          "Your return label is on its way.",
          sample("long_string")
        )
    }
  end

  defp stored_update(table, column, before, after_value) do
    %{
      stored_change("update", table, %{column => after_value})
      | changed_fields: [column],
        changed_from: %{column => before}
    }
  end

  defp stored_change(op, table, data_after) do
    %Threadline.Capture.AuditChange{
      table_schema: "public",
      table_name: table,
      table_pk: %{"id" => 4521},
      op: op,
      data_after: data_after,
      captured_at: ~U[2026-05-26 14:30:00.000000Z]
    }
  end

  @doc false
  def support_shift_timeline_changes do
    scenarios = [
      {"close", %{type: :user, id: "maya.chen@acme.example.com"},
       [{"ticket_replies", "insert"}, {"tickets", "update"}]},
      {"escalate", %{type: :user, id: "luis.ortega@acme.example.com"},
       [{"ticket_assignments", "insert"}, {"tickets", "update"}, {"ticket_tags", "insert"}]},
      {"purge-staged-attachments", %{type: :job, id: "staged-attachment-retention"},
       List.duplicate({"ticket_attachments", "delete"}, 4)},
      {nil, %{type: :system, id: "ticket-sla-clock"}, [{"ticket_sla_deadlines", "update"}]}
    ]

    for shift <- 0..4,
        {{request, actor, changes}, batch} <- Enum.with_index(scenarios),
        {{table, op}, row} <- Enum.with_index(changes) do
      ticket = 4572 - shift * 4 - batch
      event = 100 + shift * 10 + batch
      captured_at = DateTime.add(~U[2026-05-26 18:47:00Z], -(shift * 37 + batch * 7), :minute)

      {"shift-#{event}-#{row}",
       %{
         transaction_id:
           "82af14ca-42b0-4cee-a983-#{String.pad_leading(to_string(event), 12, "0")}",
         op: op,
         table_schema: "public",
         table_name: table,
         table_pk: %{"id" => if(table == "tickets", do: ticket, else: ticket * 10 + row)},
         captured_at: captured_at,
         transaction: %{
           actor_ref: actor,
           action: request && %{correlation_id: "acme-#{ticket}-#{request}"}
         }
       }}
    end
  end

  def imported_support_timeline_change do
    {"imported-support-reply",
     %{
       transaction_id: "35cd2144-adad-42f0-8c4e-a2a9fc5426c4",
       op: "update",
       table_schema: "public",
       table_name: "customer_support_ticket_reply_translations",
       table_pk: %{"reply_id" => 260_491, "locale" => "ja-JP"},
       captured_at: ~U[2026-05-26 18:52:11Z],
       transaction: %{
         actor_ref: %{
           type: :service_account,
           id: "enterprise-support-translation-sync@integrations.acme.example.com"
         },
         action: %{
           correlation_id:
             "acme-enterprise-support-translation-sync-2026-05-26-apac-import-260491"
         }
       }
     }}
  end

  @doc """
  The filters Timeline opens with: it sends an address with none to one with a
  window of the last 24 hours before it draws anything.
  """
  def default_timeline_filters do
    %{"from" => "2026-05-26T12:00", "to" => "2026-05-27T12:00"}
  end

  @doc "The applied filters that find the support agent's reply on ticket #4521."
  def acme_4521_reply_filters do
    case_fixture = acme_4521_transaction()

    %{
      "from" => "2026-05-26T14:00",
      "to" => "2026-05-26T15:00",
      "table" => "ticket_replies",
      "correlation_id" => case_fixture.correlation,
      "actor_kind" => "user",
      "actor_id" => case_fixture.actor
    }
  end

  @doc "Filters holding the long table, actor and request IDs of the imported reply."
  def long_timeline_filters do
    {_row, change} = imported_support_timeline_change()

    %{
      "table" => change.table_name,
      "actor_kind" => Atom.to_string(change.transaction.actor_ref.type),
      "actor_id" => change.transaction.actor_ref.id,
      "correlation_id" => change.transaction.action.correlation_id
    }
  end

  @doc "The support agent's saved Timeline searches."
  def saved_searches do
    [
      %{id: "ticket-4521-reply", name: "Ticket #4521 reply", filters: acme_4521_reply_filters()},
      %{
        id: "staged-attachment-cleanup",
        name: "Staged attachment cleanup",
        filters: %{
          "table" => "ticket_attachments",
          "actor_kind" => "job",
          "actor_id" => "staged-attachment-retention"
        }
      }
    ]
  end

  @doc "A saved search whose name and filters are too long for a phone line."
  def long_saved_search do
    %{
      id: "translation-import-review",
      name: "enterprise-support-translation-import-review-apac-customer-support-ticket-replies",
      filters: long_timeline_filters()
    }
  end

  @doc "A record lookup whose table name and record ID are too long for a phone line."
  def long_record_lookup do
    %{
      table: "customer_support_ticket_reply_translations",
      record_id: "survey-response-attachment-4521-fr-CA-c786935f20e84a2d8cf5bd62be498113",
      error: nil
    }
  end

  def seeded_acme_4521_close_transaction do
    %{
      ticket: "Acme ticket #4521",
      audit_action: "ticket_replied_and_closed",
      actor: "closer@acme.example.com",
      correlation: "walk-acme-4521-close",
      transaction_id: "ba526824-0f20-40c6-a1e0-996bd9ede650",
      changes: [
        %{
          table: "ticket_replies",
          operation: :insert,
          table_pk: %{"id" => "be1762ea-4371-406c-af82-cbbe4dd27126"},
          fields: [
            %{
              name: "body",
              before_value: "(absent)",
              after_value: "Thanks — we're closing this out."
            },
            %{name: "internal_note_body", before_value: "(absent)", after_value: "[REDACTED]"}
          ]
        },
        %{
          table: "tickets",
          operation: :update,
          fields: [%{name: "status", before_value: "open", after_value: "closed"}]
        }
      ]
    }
  end

  @doc "A carrier scan on ticket #4521: no application action and no known actor."
  def carrier_scan_transaction do
    %{
      audit_action: nil,
      actor: "Unknown",
      correlation: nil,
      transaction_id: "9b1f0c52-6a2d-4c7e-9d3a-1f5e8c40b7a2",
      changes: [
        %{
          table: "tickets",
          operation: :update,
          table_pk: %{"id" => 4521},
          fields: [
            %{name: "delivery_status", before_value: "label_created", after_value: "in_transit"}
          ]
        }
      ]
    }
  end

  @doc """
  The transaction behind `imported_support_timeline_change/0`: a translation
  import that writes a record with a two-part key.
  """
  def imported_support_translation_transaction do
    {_row, change} = imported_support_timeline_change()

    %{
      audit_action: "customer_support_ticket_reply_translations.import_completed",
      actor: change.transaction.actor_ref.id,
      actor_ref: change.transaction.actor_ref,
      correlation: change.transaction.action.correlation_id,
      transaction_id: change.transaction_id,
      captured_at: change.captured_at,
      changes: [
        %{
          table: change.table_name,
          operation: :update,
          table_pk: change.table_pk,
          fields: [
            %{
              name: "body",
              before_value: "返品ラベルを送りました。",
              after_value: "新しい返品ラベルを送りました。数分で届きます。"
            }
          ]
        }
      ]
    }
  end

  @doc """
  What the Row history page hands its drawer, by situation: the changes it
  read, the time it asked for and what `Threadline.as_of/4` returned. The
  reply is the one on `seeded_acme_4521_close_transaction/0`.
  """
  def row_history(:reply) do
    %{changes: [reply, _ticket]} = seeded_acme_4521_close_transaction()
    saved_at = ThreadlinePhoenix.Demo.Manifest.last_tuesday()

    record(reply.table, reply.table_pk["id"], %{
      history: [%{op: "insert", captured_at: saved_at}],
      as_of_dt: saved_at,
      snapshot_result: {:ok, Map.new(reply.fields, &{&1.name, &1.after_value})}
    })
  end

  def row_history(:no_history) do
    asked = ThreadlinePhoenix.Demo.Manifest.last_tuesday()

    record("ticket_replies", "7c1d2f9a-3b84-4c6e-9a51-0d2e4f6a8b13", %{
      as_of: asked,
      as_of_dt: asked,
      snapshot_result: {:error, :before_audit_horizon}
    })
  end

  def row_history(:deleted) do
    removed_at = ThreadlinePhoenix.Demo.Manifest.last_tuesday()

    record("tickets", "4518", %{
      history: [
        %{op: "delete", captured_at: removed_at},
        %{op: "insert", captured_at: DateTime.add(removed_at, -2, :day)}
      ],
      as_of: removed_at,
      as_of_dt: removed_at,
      snapshot_result: {:error, :deleted_record}
    })
  end

  def row_history(:not_yet_created) do
    reply = row_history(:reply)
    asked = DateTime.add(reply.as_of_dt, -1, :hour)

    %{reply | as_of: asked, as_of_dt: asked, snapshot_result: {:error, :before_audit_horizon}}
  end

  def row_history(:invalid_time) do
    %{row_history(:reply) | snapshot_invalid?: true, as_of_dt: nil, snapshot_result: nil}
  end

  def row_history(:unavailable),
    do: unread("Row history is unavailable. Retry row history or return to Timeline.")

  def row_history(:unavailable_under_transaction),
    do: unread("Row history is unavailable. Retry row history or return to the transaction.")

  def row_history(:table_not_set_up) do
    record("ticket_attachments", "0b6a4d2c-8e15-4f7a-b3c9-1d5e7f902a46", %{
      error:
        "Row history isn’t set up for ticket_attachments. Ask your developers to add it to the operator surface’s schemas option."
    })
  end

  def row_history(:key_unreadable) do
    record("ticket_tags", "4521", %{
      error:
        "Row history could not be loaded for this key: expected keys [:ticket_id, :tag_id] for ThreadlinePhoenix.HelpDesk.TicketTag, got a single value; pass a map or keyword list with every key field"
    })
  end

  # A long table name with a single-column key: a record of a two-part key
  # table cannot be opened by one value.
  def row_history(:long_id) do
    {_row, change} = imported_support_timeline_change()

    record(
      "customer_support_ticket_import_batches",
      "enterprise-apac-import-2026-05-26-ja-JP-reply-260491",
      %{
        history: [%{op: "insert", captured_at: change.captured_at}],
        as_of_dt: change.captured_at,
        snapshot_result: {:ok, %{"locale" => "ja-JP", "status" => "completed"}}
      }
    )
  end

  # A support agent's scope can hide every change, so the two reads below say
  # nothing about what exists.
  def row_history(:nothing_in_scope), do: row_history(:no_history)

  def row_history(:nothing_in_scope_yet), do: row_history(:not_yet_created)

  defp record(table, record_id, read) do
    Map.merge(
      %{
        table: table,
        record_id: record_id,
        history: [],
        as_of: nil,
        as_of_dt: nil,
        snapshot_invalid?: false,
        snapshot_result: nil,
        error: nil,
        retryable: false
      },
      read
    )
  end

  defp unread(message) do
    reply = row_history(:reply)
    record(reply.table, reply.record_id, %{error: message, retryable: true})
  end

  @doc """
  What the Actor activity page holds, by situation. The page's own function
  builds each row summary from the changes in that transaction.
  """
  def actor_activity(:closer) do
    close = seeded_acme_4521_close_transaction()
    closed_at = ThreadlinePhoenix.Demo.Manifest.last_tuesday()

    activity({:user, close.actor}, 168, [
      {close.transaction_id, closed_at, summary_changes(close.changes)},
      {"2a7c4b1e-9f35-4d28-8b6a-5c1e0d9f3a42", DateTime.add(closed_at, -2, :hour),
       [%{op: "insert", table_name: "ticket_replies", field_changes: []}]},
      {"d4e8a1c3-6b72-4f09-9e15-7a3c2b8d5f60", DateTime.add(closed_at, -1, :day),
       [
         %{
           op: "update",
           table_name: "ticket_assignments",
           field_changes: ["agent_id", "assigned_at"]
         }
       ]}
    ])
  end

  def actor_activity(:busy_job) do
    latest = ThreadlinePhoenix.Demo.Manifest.last_tuesday()
    change = %{op: "update", table_name: "ticket_sla_deadlines", field_changes: ["breaches_at"]}

    transactions =
      for number <- 1..50 do
        suffix = number |> Integer.to_string() |> String.pad_leading(12, "0")

        {"5f0c2e9a-1b47-4c3d-8a21-#{suffix}", DateTime.add(latest, -7 * number, :minute),
         [change]}
      end

    %{activity({:job, "ticket-sla-clock"}, 24, transactions) | more?: true}
  end

  def actor_activity(:never_active),
    do: activity({:user, "new.hire@acme.example.com"}, 24, [])

  def actor_activity(:quiet_day), do: quiet(24, -2)

  def actor_activity(:quiet_month), do: quiet(720, -40)

  def actor_activity(:invalid_reference),
    do: %{actor_activity(:never_active) | not_found: true, actor_ref: nil}

  def actor_activity(:unavailable),
    do: %{actor_activity(:never_active) | unavailable: true}

  def actor_activity(:long_id) do
    import_transaction = imported_support_translation_transaction()

    activity(
      {:service_account, "enterprise-support-translation-sync@integrations.acme.example.com"},
      168,
      [
        {import_transaction.transaction_id, import_transaction.captured_at,
         summary_changes(import_transaction.changes)}
      ]
    )
  end

  # A scoped mount reads no changes for its rows, so each says they are
  # unavailable.
  def actor_activity(:support_view),
    do: %{actor_activity(:closer) | summaries: %{}, scoped: true}

  defp quiet(window_hours, days_since) do
    close = seeded_acme_4521_close_transaction()
    seen_at = ThreadlinePhoenix.Demo.Manifest.last_tuesday()

    %{
      activity({:user, close.actor}, window_hours, [])
      | has_ever_acted: true,
        last_activity: DateTime.add(seen_at, days_since, :day)
    }
  end

  defp activity({type, id}, window_hours, transactions) do
    {:ok, actor_ref} = Threadline.Semantics.ActorRef.new(type, id)

    %{
      not_found: false,
      unavailable: false,
      actor_ref: actor_ref,
      window_hours: window_hours,
      transactions: Enum.map(transactions, fn {id, at, _} -> %{id: id, occurred_at: at} end),
      summaries:
        Map.new(transactions, fn {id, _, changes} ->
          {id, Threadline.OperatorSurface.Presentation.actor_transaction_summary(changes)}
        end),
      has_ever_acted: transactions != [],
      last_activity: nil,
      more?: false,
      scoped: false
    }
  end

  # A transaction's changes in the order the page reads them, holding what its
  # summary counts. Capture records no changed fields for an insert.
  defp summary_changes(changes) do
    changes
    |> Enum.sort_by(& &1.table, :desc)
    |> Enum.map(fn %{table: table, operation: operation, fields: fields} ->
      %{
        op: Atom.to_string(operation),
        table_name: table,
        field_changes: if(operation == :insert, do: [], else: Enum.map(fields, & &1.name))
      }
    end)
  end

  @doc false
  def group_story_ids, do: @group_story_allowlist |> Map.values() |> Enum.sort()

  @doc false
  def group_sample(key) when is_binary(key) do
    story_id = Map.fetch!(@group_story_allowlist, key)
    {:ok, story} = StressFixtures.by_id(story_id)
    {:ok, assigns} = StressFixtures.assigns_for(story_id)

    %{
      story_id: story_id,
      fixture_key: story.fixture_key,
      title: Map.get(assigns, :title, story.scenario),
      body: Map.get(assigns, :body, story.data.summary),
      cases: story.cases,
      surface: story.metadata[:surface]
    }
  end

  @doc false
  def component_assigns("primitives") do
    %{
      button: %{disabled_label: "Refresh export history"},
      icon_button: %{label: "Copy Audit Change reference"},
      link: %{href: "/audit", label: "Return to Timeline"},
      badge: %{variants: ~w(info warning danger success neutral)},
      alert: %{body: sample("long_string")},
      ref: %{value: sample("long_id")},
      pager: sample("pagination_boundary"),
      stat_tile: %{label: "Audit Changes", value: "10,000+"},
      stress: stress_assigns("mixed_severity")
    }
  end

  def component_assigns("forms") do
    %{
      field: %{name: "audit_action", label: "Audit Action", value: "ticket.reopened"},
      help: "Use the exact Audit Action name when filtering.",
      error: "Choose a valid retention policy before confirming.",
      checkbox: %{name: "include_redacted", label: "Include redacted values", checked: false},
      radio: %{name: "export_format", options: ["CSV", "NDJSON"]},
      switch: %{name: "show_stale", label: "Show stale Timeline entries", checked: true},
      select: %{name: "severity", options: ["info", "warning", "danger"]},
      textarea: %{name: "reason", value: sample("non_ascii")},
      combobox: %{name: "actor", value: "maya.chen@replydock.example"},
      disabled: sample("disabled"),
      stress: stress_assigns("error")
    }
  end

  def component_assigns("states") do
    %{
      empty: sample("empty"),
      no_data: %{reason: :no_data},
      permission: sample("permission_denied"),
      loading: %{reason: :loading},
      stale: sample("stale"),
      source_down: %{reason: :source_down, logs_label: "application logs"},
      redacted: %{reason: :redacted},
      pruned: %{reason: :pruned, as_of: "2026-06-01"},
      error: sample("error"),
      null_fields: sample("null_fields"),
      pagination_boundary: sample("pagination_boundary"),
      timezone_boundary: sample("timezone_boundary"),
      zero_count: sample("zero_count"),
      stress: stress_assigns("permission_denied")
    }
  end

  def component_assigns(:primitives), do: component_assigns("primitives")
  def component_assigns(:forms), do: component_assigns("forms")
  def component_assigns(:states), do: component_assigns("states")

  @doc false
  def operation_cases,
    do: [:ordinary, :empty, :loading, :error, :denied, :partial, :zero, :many, :long_text]

  @doc false
  def operations_coverage_readiness do
    %{
      schema: "public",
      fixture_id: "fixture.coverage-readiness-ordinary",
      represented_state: "tracked-ready",
      audience: "coverage-capable admin",
      purpose: "selected-schema readiness",
      snapshot:
        coverage_snapshot(
          covered(~w(tickets ticket_replies organizations)) ++
            [{:expected_uncovered, "schema_migrations"}]
        )
    }
  end

  @doc false
  # A `public` snapshot in which `table` has a disabled capture trigger.
  def operations_coverage_disabled_trigger(coverage, table),
    do: coverage_snapshot(coverage, findings: [switched_off(table)])

  @doc false
  # One Coverage screen: the schema's inspection result and what the page shows
  # around it. Every result is built the way the page builds its own, from
  # ReplyDock tables.
  def coverage_screen(:all_recorded) do
    coverage =
      covered(@replydock_tables ++ ~w(ticket_events ticket_events_2026_11 ticket_events_2026_12))

    snapshot =
      coverage_snapshot(coverage,
        ancestors: ticket_event_partitions(),
        facts: %{"ticket_events" => %{partitioned?: true}}
      )

    scene(:all_recorded, snapshot)
  end

  def coverage_screen(:with_warning) do
    warning =
      KeyDriftFindings.legacy_warning(
        trigger_row("organizations"),
        MapSet.new(["id"]),
        MapSet.new(["id"])
      )

    snapshot = coverage_snapshot(replydock(), findings: [warning])

    scene(:with_warning, snapshot, open_fixes: ["organizations"])
  end

  def coverage_screen(:not_recorded) do
    coverage = replydock(uncovered: ["ticket_attachments"])

    scene(:not_recorded, coverage_snapshot(coverage), open_fixes: ["ticket_attachments"])
  end

  def coverage_screen(:no_primary_key) do
    coverage = replydock() ++ [{:uncovered, "ticket_tags"}]
    snapshot = coverage_snapshot(coverage, facts: %{"ticket_tags" => %{identifiable?: false}})

    scene(:no_primary_key, snapshot, open_fixes: ["ticket_tags"])
  end

  def coverage_screen(:partitioned_not_recorded) do
    coverage =
      replydock() ++
        [
          {:uncovered, "ticket_events"},
          {:covered, "ticket_events_2026_11"},
          {:uncovered, "ticket_events_2026_12"}
        ]

    own = trigger_row("ticket_events_2026_11")

    snapshot =
      coverage_snapshot(coverage,
        facts: %{"ticket_events" => %{partitioned?: true}},
        ancestors: ticket_event_partitions(),
        declared_below: %{{"public", "ticket_events"} => [own]},
        declared: %{{"public", "ticket_events_2026_11"} => [own.trigger]}
      )

    scene(:partitioned_not_recorded, snapshot, open_fixes: ["ticket_events"])
  end

  def coverage_screen(:partition_needs_fix) do
    coverage =
      replydock() ++
        covered(~w(ticket_events ticket_events_2026_11 ticket_events_2026_12))

    # The partition carries its parent's trigger, switched off here only.
    off = switched_off("ticket_events_2026_12", trigger_name("ticket_events"))

    snapshot =
      coverage_snapshot(coverage,
        findings: [off],
        from_partitions: %{{"public", "ticket_events"} => [off]},
        ancestors: ticket_event_partitions(),
        facts: %{"ticket_events" => %{partitioned?: true}}
      )

    scene(:partition_needs_fix, snapshot)
  end

  def coverage_screen(:capture_off),
    do: scene(:capture_off, coverage_after_reply_import(:switched_off))

  def coverage_screen(:recorded_twice) do
    findings =
      TriggerFindings.duplicate_finding("public", "tickets", [
        trigger_row("tickets"),
        %{trigger: "tickets_audit_capture"}
      ])

    scene(:recorded_twice, coverage_snapshot(replydock(), findings: findings))
  end

  def coverage_screen(:key_changed) do
    finding =
      KeyDriftFindings.pk_drift(
        trigger_row("org_memberships"),
        MapSet.new(["id"]),
        MapSet.new(["agent_id", "organization_id"]),
        :key_mismatch,
        %{}
      )

    scene(:key_changed, coverage_snapshot(replydock(), findings: [finding]))
  end

  def coverage_screen(:shared_capture) do
    findings =
      TriggerFindings.shared_finding_group(%{
        function_schema: "public",
        function: Naming.function_name(%{schema: "public", table: "tickets"}),
        tables: [{"public", "tickets"}, {"public", "tickets_archive"}]
      })

    coverage = replydock() ++ [{:covered, "tickets_archive"}]

    # Both record before-values, so the row also asks for the same columns.
    facts = %{"tickets" => %{before_values?: true}, "tickets_archive" => %{before_values?: true}}

    scene(:shared_capture, coverage_snapshot(coverage, findings: findings, facts: facts))
  end

  def coverage_screen(:fix_by_hand) do
    # One table has a second trigger with its own function; another has a
    # switched-off trigger that someone edited; a third has a trigger changed to
    # record inserts only. None gets anything to copy.
    findings =
      TriggerFindings.duplicate_finding("public", "tickets", [
        trigger_row("tickets"),
        %{trigger: "tickets_audit_capture"}
      ]) ++ [switched_off("organizations"), inserts_only("agents")]

    facts = %{
      "tickets" => %{
        by_hand: {:function, {"public", "tickets"}, "tickets_audit_capture"}
      },
      "organizations" => %{
        by_hand: {:altered, {"public", "organizations"}, trigger_name("organizations")}
      },
      "agents" => %{by_hand: {:altered, {"public", "agents"}, trigger_name("agents")}}
    }

    scene(:fix_by_hand, coverage_snapshot(replydock(), findings: findings, facts: facts))
  end

  def coverage_screen(:long_names) do
    coverage = [
      {:uncovered, @long_table},
      {:covered, @long_off_table},
      {:uncovered, @unsafe_table},
      {:covered, "tickets"}
    ]

    snapshot = coverage_snapshot(coverage, findings: [switched_off(@long_off_table)])

    scene(:long_names, snapshot, open_fixes: [@long_table, @unsafe_table])
  end

  def coverage_screen(:couldnt_check) do
    snapshot = Snapshot.failed(nil, "public", "The database connection closed.")

    scene(:couldnt_check, snapshot)
  end

  def coverage_screen(:earlier_results) do
    earlier = coverage_snapshot(replydock(uncovered: ["ticket_attachments"]))
    snapshot = Snapshot.failed(earlier, "public", "The database connection closed.")

    scene(:earlier_results, snapshot)
  end

  def coverage_screen(:no_tables) do
    snapshot = coverage_snapshot([], schema: "support_archive")

    scene(:no_tables, snapshot,
      schema: "support_archive",
      available_schemas: ["public", "support_archive"]
    )
  end

  # A later check of the schema with no tables could not run.
  def coverage_screen(:no_tables_then_failed),
    do: failed_later(coverage_screen(:no_tables), :no_tables_then_failed)

  # A schema name as long as PostgreSQL allows.
  def coverage_screen(:long_schema) do
    snapshot = coverage_snapshot(covered(~w(tickets ticket_replies)), schema: @long_schema)

    scene(:long_schema, snapshot,
      schema: @long_schema,
      available_schemas: ["public", @long_schema]
    )
  end

  def coverage_screen(:long_schema_earlier_results),
    do: failed_later(coverage_screen(:long_schema), :long_schema_earlier_results)

  def coverage_screen(:schema_not_found) do
    scene(:schema_not_found, Snapshot.empty(nil),
      schema: "support_2019",
      header_schema: nil,
      form_error: "Schema support_2019 was not found."
    )
  end

  def coverage_screen(:not_enabled),
    do: scene(:not_enabled, Snapshot.empty(nil), header_schema: nil)

  @doc false
  # The walkthrough's two results over the same tables: ticket reply capture was
  # left switched off after a reply import, then turned back on.
  def coverage_fix_flow do
    %{
      before: scene(:capture_off, coverage_after_reply_import(:switched_off)),
      after: scene(:capture_back_on, coverage_after_reply_import(:switched_on))
    }
  end

  # The same schema after a check that could not run.
  defp failed_later(%{snapshot: earlier, schema: schema} = checked, name) do
    %{
      checked
      | scene: name,
        snapshot: Snapshot.failed(earlier, schema, "The database connection closed.")
    }
  end

  defp coverage_after_reply_import(:switched_off),
    do: coverage_snapshot(replydock(), findings: [switched_off("ticket_replies")])

  defp coverage_after_reply_import(:switched_on), do: coverage_snapshot(replydock())

  # One inspection result, built from the same steps as the page's own.
  defp coverage_snapshot(coverage, opts \\ []) do
    ancestors = Keyword.get(opts, :ancestors, %{})

    opts
    |> Keyword.get(:schema, "public")
    |> Verdict.build(
      coverage,
      Keyword.get(opts, :findings, []),
      ancestors,
      Keyword.get(opts, :from_partitions, %{})
    )
    |> Verdict.place(
      Keyword.get(opts, :facts, %{}),
      ancestors,
      Keyword.get(opts, :declared_below, %{}),
      Keyword.get(opts, :declared, %{})
    )
    |> Snapshot.from_verdict(last_checked_at: @coverage_checked_at)
  end

  defp scene(name, snapshot, opts \\ []) do
    schema = Keyword.get(opts, :schema, "public")

    %{
      scene: name,
      schema: schema,
      header_schema: Keyword.get(opts, :header_schema, schema),
      snapshot: snapshot,
      form_error: Keyword.get(opts, :form_error),
      available_schemas: Keyword.get(opts, :available_schemas, ["public", "support"]),
      open_fixes: MapSet.new(Keyword.get(opts, :open_fixes, [])),
      base_path: "/audit"
    }
  end

  defp covered(tables), do: Enum.map(tables, &{:covered, &1})

  # ReplyDock's `public` schema: every table recorded unless named, plus Ecto's
  # own table.
  defp replydock(opts \\ []) do
    uncovered = Keyword.get(opts, :uncovered, [])

    Enum.map(@replydock_tables, fn table ->
      {if(table in uncovered, do: :uncovered, else: :covered), table}
    end) ++ [{:expected_uncovered, "schema_migrations"}]
  end

  defp ticket_event_partitions do
    Map.new(~w(ticket_events_2026_11 ticket_events_2026_12), fn partition ->
      {partition, [{"public", "ticket_events"}]}
    end)
  end

  # A trigger under any other name reads as one added by hand.
  defp trigger_name(table), do: TriggerFindings.canonical_trigger_name("public", table)

  defp trigger_row(table), do: %{schema: "public", table: table, trigger: trigger_name(table)}

  defp inserts_only(table) do
    table
    |> trigger_row()
    |> Map.merge(%{operations: ["insert"], per_row?: true, column_list?: false, condition?: false})
    |> TriggerFindings.incomplete_finding()
  end

  defp switched_off(table, trigger \\ nil) do
    TriggerFindings.disabled_finding(%{
      schema: "public",
      table: table,
      trigger: trigger || trigger_name(table),
      enabled: "D"
    })
  end

  @doc false
  def redaction_inspection(:ordinary) do
    configured_tables = %{
      "delivery_attempts" => %{
        exclude: ["debug_payload"],
        mask: ["recipient_email"],
        mask_placeholder: "[REDACTED]"
      },
      "delivery_stops" => %{
        exclude: ["internal_note"],
        mask: ["recipient_email"],
        mask_placeholder: "[REDACTED]"
      }
    }

    deployed_rows =
      configured_tables
      |> Enum.sort_by(&elem(&1, 0))
      |> Enum.map(fn {table, policy} ->
        %{
          table: table,
          trigger_name: "threadline_audit_#{table}",
          function_name: "threadline_capture_changes_#{table}",
          function_language: "plpgsql",
          function_source:
            Threadline.Capture.TriggerSQL.install_function_for_table(table,
              exclude: policy.exclude,
              mask: policy.mask,
              mask_placeholder: policy.mask_placeholder
            )
        }
      end)

    report =
      Threadline.Policy.RedactionPresenter.build_report(configured_tables, deployed_rows)
      |> Map.put(:unconfigured_deployed_count, 0)

    %{
      report: report,
      schema: "public",
      available_schemas: ["public"],
      form_error: nil,
      inspected_at: ThreadlinePhoenix.Demo.Manifest.epoch(),
      base_path: "/audit",
      coverage_enabled: true,
      evidence_enabled: true
    }
  end

  # The match above, beside deployed tables the app has no policy for. The page
  # counts them and lists none of them.
  def redaction_inspection(:tables_not_configured) do
    inspection = redaction_inspection(:ordinary)
    put_in(inspection.report.unconfigured_deployed_count, 2)
  end

  # A configured table the database doesn't have. `RedactionPresenter.build/1`
  # learns that from the catalog and says so in the row's hint, which the pure
  # report cannot know, so the hint is set here. The mounted page's test asserts
  # the same sentence.
  def redaction_inspection(:absent_table) do
    removed = "delivery_stops_2019"

    configured_tables = %{
      "delivery_attempts" => redaction_fixture_policy("delivery_attempts"),
      removed => redaction_fixture_policy("delivery_stops")
    }

    deployed = [
      redaction_fixture_deployed_row(
        "delivery_attempts",
        configured_tables["delivery_attempts"]
      )
    ]

    report = Threadline.Policy.RedactionPresenter.build_report(configured_tables, deployed)

    explain = fn
      %{table_name: ^removed} = row ->
        %{
          row
          | hint:
              "Configured redaction does not match deployed trigger SQL. " <>
                "This table isn’t in the database. Remove it from the redaction settings, " <>
                "or correct its name."
        }

      row ->
        row
    end

    report =
      Map.merge(report, %{
        tables: Enum.map(report.tables, explain),
        grouped:
          Enum.map(report.grouped, fn {status, rows} -> {status, Enum.map(rows, explain)} end),
        unconfigured_deployed_count: 0
      })

    %{redaction_inspection(:no_policy) | report: report}
  end

  @doc false
  def redaction_inspection(scene)
      when scene in [:drift, :partial, :no_policy, :unavailable, :invalid_schema, :long_names] do
    configured_tables =
      case scene do
        :drift ->
          %{"delivery_stops" => redaction_fixture_policy("delivery_stops")}

        :partial ->
          %{
            "delivery_attempts" => redaction_fixture_policy("delivery_attempts"),
            "delivery_stops" => redaction_fixture_policy("delivery_stops")
          }

        :long_names ->
          %{@redaction_long_table => redaction_fixture_policy(@redaction_long_table)}

        _ ->
          %{}
      end

    deployed_rows =
      case scene do
        :partial ->
          [
            redaction_fixture_deployed_row(
              "delivery_attempts",
              configured_tables["delivery_attempts"]
            ),
            %{
              table: "delivery_stops",
              trigger_name: "threadline_audit_delivery_stops",
              function_name: "threadline_capture_changes_delivery_stops",
              function_language: "sql",
              function_source: "private function source sentinel"
            }
          ]

        :long_names ->
          [
            redaction_fixture_deployed_row(
              @redaction_long_table,
              configured_tables[@redaction_long_table]
            )
          ]

        _ ->
          []
      end

    report =
      if scene in [:unavailable, :invalid_schema] do
        nil
      else
        Threadline.Policy.RedactionPresenter.build_report(configured_tables, deployed_rows)
        |> Map.put(:unconfigured_deployed_count, 0)
      end

    schema =
      case scene do
        :unavailable -> "support"
        :invalid_schema -> "missing"
        _ -> "public"
      end

    %{
      report: report,
      schema: schema,
      available_schemas: ["public", "support"],
      form_error: if(scene == :invalid_schema, do: "Choose a schema from the list.", else: nil),
      inspected_at: if(report, do: ThreadlinePhoenix.Demo.Manifest.epoch(), else: nil),
      base_path: "/audit",
      coverage_enabled: true,
      evidence_enabled: true
    }
  end

  defp redaction_fixture_policy(@redaction_long_table) do
    %{
      exclude: ["internal_escalation_notes_visible_only_to_support_supervisors"],
      mask: ["respondent_personal_email_address_at_time_of_survey_submission"],
      mask_placeholder: "[REDACTED]"
    }
  end

  defp redaction_fixture_policy("delivery_attempts") do
    %{exclude: ["debug_payload"], mask: ["recipient_email"], mask_placeholder: "[REDACTED]"}
  end

  defp redaction_fixture_policy("delivery_stops") do
    %{exclude: ["internal_note"], mask: ["recipient_email"], mask_placeholder: "[REDACTED]"}
  end

  defp redaction_fixture_deployed_row(table, policy) do
    %{
      table: table,
      trigger_name: "threadline_audit_#{table}",
      function_name: "threadline_capture_changes_#{table}",
      function_language: "plpgsql",
      function_source:
        Threadline.Capture.TriggerSQL.install_function_for_table(table,
          exclude: policy.exclude,
          mask: policy.mask,
          mask_placeholder: policy.mask_placeholder
        )
    }
  end

  @doc false
  def operations_exports(scene)
      when scene in [
             :ordinary,
             :empty,
             :loading,
             :error,
             :denied,
             :partial,
             :zero,
             :many,
             :long_text
           ] do
    jobs =
      case scene do
        :ordinary ->
          [operation_export(scene, "completed")]

        :partial ->
          [Map.put(operation_export(scene, "completed"), :file_path, nil)]

        :many ->
          Enum.map(
            ["completed", "pending", "running", "failed"],
            &operation_export(scene, &1)
          )

        :long_text ->
          [
            operation_export(scene, "failed")
            |> Map.put(:id, sample("long_id"))
            |> Map.put(:query_params, %{"correlation_id" => sample("long_string")})
          ]

        _ ->
          []
      end

    export_scene(scene, jobs)
  end

  @doc """
  The `:ordinary` export after its file expired. The export writer gives a
  finished export seven days by default.
  """
  def operations_exports_with_expired_file do
    scene = operations_exports(:ordinary)
    [%{jobs: [job]}] = scene.job_groups

    # Finished eight days ago, so the seven days ran out yesterday.
    ago = fn at -> DateTime.add(at, -8, :day) end

    expired = %{
      job
      | inserted_at: ago.(job.inserted_at),
        started_at: ago.(job.started_at),
        completed_at: ago.(job.completed_at),
        updated_at: ago.(job.updated_at),
        expires_at: ago.(job.expires_at)
    }

    title = Threadline.OperatorSurface.Presentation.export_readiness_title(expired)

    %{scene | job_groups: [%{title: title, jobs: [expired]}]}
  end

  @doc "The history right after a Timeline export was queued: the new one waits."
  def operations_exports_after_queueing do
    export_scene(:after_queueing, [
      operation_export(:after_queueing, "pending"),
      operation_export(:ordinary, "completed")
    ])
  end

  @doc """
  The history after the queue refused a Timeline export. The mounted page records
  the refusal on the job, which never started.
  """
  def operations_exports_with_refused_queue do
    asked = operation_export(:refused_queue, "pending")

    refused = %{
      asked
      | status: "failed",
        error_message:
          "Export could not be queued. Check the export status, then try again from Timeline.",
        expires_at: export_expiry(asked.inserted_at)
    }

    export_scene(:refused_queue, [refused, operation_export(:ordinary, "completed")])
  end

  @doc """
  The assigns `ExportStatusLive.render/1` hands `ExportStatusLive.page/1` for one
  scene. `from:` is the screen the operator carried filters from (`_invalid` when
  they can't be applied), `detail:` the status of the one export opened; any
  other option replaces that assign.
  """
  def operations_export_page(scene, opts \\ [])

  def operations_export_page(scene, opts) when is_atom(scene),
    do: scene |> operations_exports() |> operations_export_page(opts)

  def operations_export_page(%{scene: scene, job_groups: groups}, opts) do
    jobs =
      groups
      |> Enum.flat_map(& &1.jobs)
      |> Enum.sort_by(& &1.inserted_at, {:desc, DateTime})

    page = %{
      base_path: "/audit",
      exports_enabled: scene != :denied,
      selected_job_id: nil,
      jobs_state: if(scene in [:loading, :error], do: scene, else: :loaded),
      jobs_error: if(scene == :error, do: :read_failed),
      jobs: jobs,
      job_groups: groups,
      has_jobs: jobs != [],
      flash: %{},
      timeline_export_context: nil,
      evidence_export_context: nil,
      threadline_scope: nil,
      threadline_export_scope: nil,
      threadline_actor_ref: export_actor(),
      export_denied_descriptor: Threadline.OperatorSurface.Unsupported.export_denied_descriptor()
    }

    Enum.reduce(opts, page, fn
      {:from, from}, page ->
        Map.merge(page, export_carried_from(from))

      {:detail, status}, page ->
        job = Enum.find(page.jobs, &(&1.status == status))
        %{page | selected_job_id: job.id, jobs: [job]}

      {key, value}, page ->
        Map.replace!(page, key, value)
    end)
  end

  defp export_carried_from(:timeline) do
    query_params = %{"table" => "ticket_replies"}

    %{
      timeline_export_context: %{
        status: :valid,
        query_params: query_params,
        pairs: Threadline.OperatorSurface.Presentation.query_pairs(query_params)
      }
    }
  end

  defp export_carried_from(:timeline_invalid) do
    {:error, message} = Threadline.Query.FilterParams.parse(%{"from" => "not-a-date"})

    %{timeline_export_context: %{status: :invalid, error: message}}
  end

  defp export_carried_from(:results) do
    %{
      evidence_export_context: %{
        status: :valid,
        pairs: [{"subject", "retention_run"}, {"mode", "latest"}],
        evidence_path: "/audit/evidence?subject=retention_run"
      }
    }
  end

  # A link from Results naming a subject that doesn't exist. The words are the
  # mounted page's, and its test asserts them.
  defp export_carried_from(:results_invalid) do
    %{
      evidence_export_context: %{
        status: :invalid,
        error: ~s(Unsupported results subject: "not_supported")
      }
    }
  end

  defp export_scene(scene, jobs) do
    groups =
      jobs
      |> Enum.group_by(&Threadline.OperatorSurface.Presentation.export_readiness/1)
      |> Enum.sort_by(fn {_key, jobs} ->
        Threadline.OperatorSurface.Presentation.export_readiness_rank(hd(jobs))
      end)
      |> Enum.map(fn {_key, jobs} ->
        %{
          title: Threadline.OperatorSurface.Presentation.export_readiness_title(hd(jobs)),
          jobs: jobs
        }
      end)

    %{
      scene: scene,
      jobs_count: length(jobs),
      default_limit: 40,
      job_groups: groups,
      base_path: "/audit"
    }
  end

  defp export_actor do
    %Threadline.Semantics.ActorRef{
      type: :user,
      id: ThreadlinePhoenix.Demo.Manifest.user_id(:admin)
    }
  end

  # Exports are dated from today, at a fixed time, so a ready one is never shown
  # expired and its "Expires" is always ahead.
  defp export_day, do: DateTime.new!(Date.utc_today(), ~T[01:00:00.000000], "Etc/UTC")

  # `mark_completed` and `mark_failed` keep a finished export for seven days.
  defp export_expiry(finished_at), do: DateTime.add(finished_at, 7, :day)

  defp operation_export(scene, status) do
    alias ThreadlinePhoenix.Demo.Manifest
    today = export_day()

    id =
      if scene == :ordinary,
        do: operation_id("export/completed-downloadable"),
        else: operation_id("static/export/#{scene}/#{status}")

    query_params =
      case {scene, status} do
        {:many, "pending"} -> %{"table" => "ticket_assignments"}
        {:many, "running"} -> %{"table" => "ticket_replies"}
        {:after_queueing, "pending"} -> %{"table" => "ticket_replies"}
        {:refused_queue, "pending"} -> %{"table" => "ticket_replies"}
        _ -> %{"correlation_id" => Manifest.correlation_id(:acme_4521_close)}
      end

    requested_minutes =
      case status do
        "completed" -> -21
        "failed" -> -46
        "pending" -> -4
        "running" -> -12
      end

    requested_at = DateTime.add(today, requested_minutes, :minute)

    started_at =
      if status in ["completed", "failed", "running"], do: DateTime.add(requested_at, 1, :minute)

    completed_at = if status == "completed", do: DateTime.add(started_at, 2, :minute)
    failed_at = if status == "failed", do: DateTime.add(started_at, 2, :minute)
    finished_at = completed_at || failed_at

    %Threadline.Governance.ExportJob{
      id: id,
      status: status,
      query_params: query_params,
      actor_ref: export_actor(),
      file_path:
        if(status == "completed", do: "static-example-not-a-created-file.csv", else: nil),
      error_message: if(status == "failed", do: inspect({:storage_error, :enospc}), else: nil),
      started_at: started_at,
      completed_at: completed_at,
      expires_at: finished_at && export_expiry(finished_at),
      inserted_at: requested_at,
      updated_at: finished_at || started_at || requested_at
    }
  end

  @doc false
  def operations_retention(scene)
      when scene in [
             :ordinary,
             :empty,
             :loading,
             :error,
             :denied,
             :partial,
             :zero,
             :many,
             :long_text
           ] do
    epoch = ThreadlinePhoenix.Demo.Manifest.epoch()

    ordinary =
      retention_run(operation_id("retention_run/completed-small"), "completed", epoch, %{
        deleted_count: 14,
        duration_ms: 320
      })

    runs =
      case scene do
        :ordinary ->
          [ordinary]

        :partial ->
          [
            %{
              ordinary
              | id: operation_id("static/retention/partial"),
                status: "queued",
                deleted_count: 0,
                duration_ms: nil,
                started_at: nil,
                completed_at: nil,
                cutoff_at: nil
            }
          ]

        :many ->
          # Newest first: the latest scheduled run failed after deleting some rows,
          # an administrator ran one by hand, and an earlier run found nothing to delete.
          [
            retention_run(operation_id("static/retention/failed"), "failed", epoch, %{
              deleted_count: 4_200,
              duration_ms: 38_000,
              error_message: "prune_error"
            }),
            retention_run(
              operation_id("retention_run/completed-hourly"),
              "completed",
              DateTime.add(epoch, -1, :hour),
              %{deleted_count: 312, duration_ms: 4_210}
            ),
            retention_run(
              operation_id("retention_run/completed-large"),
              "completed",
              DateTime.add(epoch, -78, :minute),
              %{
                deleted_count: 18_342,
                duration_ms: 9_120,
                origin: "manual",
                actor_ref: %Threadline.Semantics.ActorRef{type: :user, id: "ines.moreau"}
              }
            ),
            retention_run(
              operation_id("retention_run/completed-empty"),
              "completed",
              DateTime.add(epoch, -2, :hour),
              %{deleted_count: 0, duration_ms: 410}
            )
          ]

        # The longest the row can be: started by hand by a service account with
        # a long id, with the largest count the column holds.
        :long_text ->
          [
            %{
              ordinary
              | id: operation_id("static/retention/long"),
                deleted_count: 2_147_483_647,
                origin: "manual",
                actor_ref: %Threadline.Semantics.ActorRef{
                  type: :service_account,
                  id: sample("long_id")
                }
            }
          ]

        _ ->
          []
      end

    retention_scene(scene, runs)
  end

  # The demo schedule runs hourly on the hour; `Manifest.epoch/0` is the newest
  # scheduled run.
  defp retention_run(id, status, started_at, attrs) do
    struct!(
      Threadline.Governance.RetentionRun,
      Map.merge(
        %{
          id: id,
          status: status,
          origin: "scheduled",
          started_at: started_at,
          completed_at:
            started_at && DateTime.add(started_at, attrs[:duration_ms] || 0, :millisecond),
          cutoff_at: started_at && DateTime.add(started_at, -30, :day),
          inserted_at: started_at,
          updated_at: started_at
        },
        attrs
      )
    )
  end

  # An Audit cleanup scene for a history, newest run first.
  defp retention_scene(scene, runs) do
    epoch = ThreadlinePhoenix.Demo.Manifest.epoch()
    finished_runs = Enum.filter(runs, &(&1.status in ["completed", "failed"]))
    latest_completed = Enum.find(runs, &(&1.status == "completed"))

    recorded_counts =
      Enum.flat_map(finished_runs, fn run ->
        if is_nil(run.deleted_count), do: [], else: [run.deleted_count]
      end)

    first_failed = Enum.find(runs, &(&1.status == "failed"))
    prefix = "operation-retention-#{scene}"

    preview_state =
      case scene do
        :loading -> :loading
        state when state in [:error, :denied] -> :error
        state when state in [:ordinary, :partial, :zero, :long_text] -> :ready
        _ -> :idle
      end

    preview =
      if preview_state == :ready do
        %{
          result: %{
            deleted_changes: if(scene == :zero, do: 0, else: 14),
            deleted_transactions: if(scene == :zero, do: 0, else: 1)
          },
          policy: %Threadline.Retention.Policy{
            enabled: true,
            delete_empty_transactions: scene != :partial,
            window_seconds: 30 * 86_400
          },
          generated_at: epoch
        }
      end

    %{
      scene: scene,
      runs: Enum.map(runs, &{"#{prefix}-#{&1.id}", &1}),
      runs_count: length(runs),
      default_limit: 40,
      retention_summary: %{
        latest_status:
          if(runs == [],
            do: "None",
            else: Threadline.OperatorSurface.Presentation.status_label(hd(runs).status)
          ),
        latest_completed:
          if(is_nil(latest_completed),
            do: "No completed cleanup yet",
            else:
              Threadline.OperatorSurface.Presentation.human_time(latest_completed.completed_at)
          ),
        total_deleted: if(recorded_counts == [], do: nil, else: Enum.sum(recorded_counts)),
        missing_deletion_counts: length(finished_runs) - length(recorded_counts),
        failure_count: Enum.count(runs, &(&1.status == "failed")),
        first_failed_dom_id: first_failed && "#{prefix}-#{first_failed.id}"
      },
      retention_actions: %{evidence_path: nil},
      window_label: "30 days",
      cleanup_mode: :scheduled,
      interval_label: "hour",
      next_run_label:
        Threadline.OperatorSurface.Presentation.human_time(DateTime.add(epoch, 1, :hour)),
      latest_failure_id:
        case runs do
          [%{status: "failed", id: id} | _] -> id
          _ -> nil
        end,
      saved_results: nil,
      streamed: false,
      table_id: prefix,
      preview_state: preview_state,
      preview: preview
    }
  end

  @doc """
  The `:many` cleanup history after the failed run is retried: the failed row
  stays, and the manual retry is added above it with the changes that were left.
  """
  def operations_retention_after_retry do
    scene = operations_retention(:many)
    [{_dom_id, failed_run} | _] = scene.runs
    retried_at = DateTime.add(failed_run.started_at, 60, :second)

    retried_run =
      struct!(Threadline.Governance.RetentionRun, %{
        id: operation_id("retention_run/retried"),
        status: "completed",
        origin: "manual",
        started_at: retried_at,
        completed_at: DateTime.add(retried_at, 1_200, :millisecond),
        cutoff_at: DateTime.add(retried_at, -30, :day),
        inserted_at: retried_at,
        updated_at: DateTime.add(retried_at, 1_200, :millisecond),
        deleted_count: 14,
        duration_ms: 1_200,
        actor_ref: %Threadline.Semantics.ActorRef{type: :user, id: "ines.moreau"}
      })

    runs = [{"#{scene.table_id}-#{retried_run.id}", retried_run} | scene.runs]

    finished_runs = Enum.filter(runs, &(elem(&1, 1).status in ["completed", "failed"]))

    recorded_counts =
      for {_id, run} <- finished_runs, not is_nil(run.deleted_count), do: run.deleted_count

    scene
    |> Map.put(:runs, runs)
    |> Map.put(:runs_count, length(runs))
    |> Map.put(:latest_failure_id, nil)
    |> Map.update!(:retention_summary, fn summary ->
      %{
        summary
        | latest_status: Threadline.OperatorSurface.Presentation.status_label("completed"),
          latest_completed:
            Threadline.OperatorSurface.Presentation.human_time(retried_run.completed_at),
          total_deleted: Enum.sum(recorded_counts),
          missing_deletion_counts: length(finished_runs) - length(recorded_counts),
          failure_count: Enum.count(runs, &(elem(&1, 1).status == "failed"))
      }
    end)
  end

  @doc """
  The `:many` history with a newly started cleanup queued above the existing runs.
  """
  def operations_retention_with_queued_cleanup do
    scene = operations_retention(:many)
    queued_at = ThreadlinePhoenix.Demo.Manifest.epoch()

    queued_run =
      struct!(Threadline.Governance.RetentionRun, %{
        id: operation_id("retention_run/queued"),
        status: "queued",
        origin: "manual",
        started_at: nil,
        completed_at: nil,
        cutoff_at: nil,
        inserted_at: queued_at,
        updated_at: queued_at,
        deleted_count: 0,
        duration_ms: nil
      })

    runs = [{"#{scene.table_id}-#{queued_run.id}", queued_run} | scene.runs]

    scene
    |> Map.put(:runs, runs)
    |> Map.put(:runs_count, length(runs))
    |> Map.put(:latest_failure_id, nil)
    |> Map.update!(:retention_summary, fn summary ->
      %{
        summary
        | latest_status: Threadline.OperatorSurface.Presentation.status_label("queued")
      }
    end)
  end

  @doc """
  An Audit cleanup scene for how cleanup is set up: `:scheduled`, `:stopped`
  (turned on but the cleanup job is not running) or `:off` (retention is turned off).
  """
  def operations_retention_with_cleanup_mode(scene, mode)
      when mode in [:scheduled, :stopped, :off] do
    scene
    |> operations_retention()
    |> Map.merge(%{
      cleanup_mode: mode,
      interval_label: if(mode == :scheduled, do: "hour"),
      next_run_label:
        if(mode == :scheduled,
          do:
            Threadline.OperatorSurface.Presentation.human_time(
              DateTime.add(ThreadlinePhoenix.Demo.Manifest.epoch(), 1, :hour)
            )
        )
    })
  end

  @doc """
  An Audit cleanup scene for a host that has Results enabled. `state` is the
  Cleanup results section state: `:loaded`, `:empty` or `:error`. Pass `more?: true`
  when the host has saved more results than the page shows.
  """
  def operations_retention_with_saved_results(scene, state \\ :loaded, opts \\ [])
      when state in [:loaded, :empty, :error] do
    rows =
      if state == :loaded,
        do: ThreadlinePhoenixWeb.Storybook.EvidenceFixtures.saved_cleanup_results(),
        else: []

    history =
      if state == :loaded,
        do: weekly_cleanups(scene, rows),
        else: operations_retention(scene)

    history
    |> put_in([:retention_actions, :evidence_path], "/audit/evidence?subject=retention_run")
    |> Map.put(:saved_results, %{
      state: state,
      rows: rows,
      more?: Keyword.get(opts, :more?, false)
    })
  end

  # Your app saves a result as a cleanup ends, and the page asks the operator to
  # match the two by time. So the log shown with saved results holds a completed
  # cleanup around each of their times; these cleanups run weekly.
  defp weekly_cleanups(scene, results) do
    runs =
      for result <- results do
        day = result.recorded_at |> DateTime.to_date() |> Date.to_iso8601()

        retention_run(
          operation_id("retention_run/saved/#{day}"),
          "completed",
          DateTime.add(result.recorded_at, -300, :millisecond),
          %{deleted_count: 14, duration_ms: 320}
        )
      end

    next = DateTime.add(hd(runs).started_at, 7, :day)

    %{
      retention_scene(scene, runs)
      | interval_label: "week",
        next_run_label: Threadline.OperatorSurface.Presentation.human_time(next)
    }
  end

  @doc """
  A cleanup history whose newest run was started by hand and is still deleting.
  """
  def operations_retention_with_running_cleanup do
    epoch = ThreadlinePhoenix.Demo.Manifest.epoch()

    running =
      retention_run(operation_id("retention_run/running"), "running", epoch, %{
        deleted_count: 2_500,
        duration_ms: nil,
        completed_at: nil,
        origin: "manual",
        actor_ref: %Threadline.Semantics.ActorRef{type: :user, id: "ines.moreau"}
      })

    retention_scene(:running, [running, completed_before(epoch)])
  end

  @doc """
  A cleanup history whose newest run failed with `code`, as its writer records it:
  `invalid_policy` and `disabled` are refused before they start, and `Abandoned`
  is a run the app stopped during, closed by the next start. `operations_retention(:many)`
  holds the fourth, `prune_error`.
  """
  def operations_retention_with_failure(code)
      when code in ~w(invalid_policy disabled Abandoned) do
    epoch = ThreadlinePhoenix.Demo.Manifest.epoch()
    {scene, failed} = failed_run(code, epoch)

    retention_scene(scene, [failed, completed_before(failed.inserted_at)])
  end

  @doc """
  As many hourly cleanups as the history lists, so the page says it shows the
  latest ones.
  """
  def operations_retention_at_the_limit do
    epoch = ThreadlinePhoenix.Demo.Manifest.epoch()

    runs =
      for hour <- 0..39 do
        retention_run(
          operation_id("static/retention/limit/#{hour}"),
          "completed",
          DateTime.add(epoch, -hour, :hour),
          %{deleted_count: rem(hour * 137 + 14, 900), duration_ms: 300 + rem(hour * 53, 700)}
        )
      end

    retention_scene(:at_the_limit, runs)
  end

  @doc """
  The Start a cleanup estimate when far more audit changes are eligible.
  """
  def operations_retention_with_large_estimate do
    :ordinary
    |> operations_retention()
    |> put_in([:preview, :result, :deleted_changes], 12_480_315)
  end

  @doc """
  The history after a confirmation while a cleanup was already running: no new
  one was started, and the page says so above the log.
  """
  def operations_retention_after_already_running do
    Map.put(operations_retention_with_running_cleanup(), :flash, %{
      info: "A cleanup is already running, so no new one was started."
    })
  end

  @doc """
  Start a cleanup after the server refused the start: the estimate is cleared and
  the page says why.
  """
  def operations_retention_with_refused_start do
    :ordinary
    |> operations_retention()
    |> Map.merge(%{
      preview_state: :idle,
      preview: nil,
      flash: %{error: "The cleanup didn’t start because your request couldn’t be recorded."}
    })
  end

  @doc """
  Start a cleanup when the server can't tell whether the request was accepted.
  It may still run, so the page does not say it didn't start.
  """
  def operations_retention_with_unconfirmed_start do
    Map.put(operations_retention_with_refused_start(), :flash, %{
      error:
        "The cleanup request couldn’t be confirmed. It may still be queued. " <>
          "Refresh the history before you start another."
    })
  end

  @doc """
  Start a cleanup while another is queued or running: the estimate shows, and the
  start is held until that one finishes.
  """
  def operations_retention_while_a_cleanup_is_active do
    :ordinary
    |> operations_retention()
    |> Map.put(:cleanup_active, true)
  end

  @doc """
  Start a cleanup with the confirmation open over the estimate. With
  `:name_did_not_match`, the server has refused the typed name.
  """
  def operations_retention_confirming(refusal \\ nil)
      when refusal in [nil, :name_did_not_match] do
    error =
      if refusal, do: "The policy name did not match. Check the exact name and try again."

    :ordinary
    |> operations_retention()
    |> Map.put(:confirm, %{policy_name: "default", error: error})
  end

  defp failed_run("invalid_policy", epoch),
    do: {:invalid_policy, refused_run("invalid_policy", epoch, %{origin: "scheduled"})}

  defp failed_run("disabled", epoch) do
    by_hand = %{
      origin: "manual",
      actor_ref: %Threadline.Semantics.ActorRef{type: :user, id: "ines.moreau"}
    }

    {:disabled, refused_run("disabled", epoch, by_hand)}
  end

  # The sweep closes a run a day or more after it stopped, and records no duration.
  defp failed_run("Abandoned", epoch) do
    run =
      retention_run(
        operation_id("static/retention/abandoned"),
        "failed",
        DateTime.add(epoch, -25, :hour),
        %{
          deleted_count: 1_500,
          duration_ms: nil,
          error_message: "Abandoned",
          completed_at: epoch
        }
      )

    {:abandoned, run}
  end

  # A queued run that never started: no start, no cutoff, nothing deleted.
  defp refused_run(code, queued_at, attrs) do
    retention_run(
      operation_id("static/retention/#{code}"),
      "failed",
      nil,
      Map.merge(
        %{
          error_message: code,
          deleted_count: 0,
          duration_ms: 0,
          completed_at: queued_at,
          inserted_at: queued_at,
          updated_at: queued_at
        },
        attrs
      )
    )
  end

  # The scheduled cleanup an hour before `at`.
  defp completed_before(at) do
    retention_run(
      operation_id("retention_run/completed-hourly"),
      "completed",
      DateTime.add(at, -1, :hour),
      %{deleted_count: 312, duration_ms: 4_210}
    )
  end

  defp operation_id(key) do
    alias ThreadlinePhoenix.Demo.Manifest.UUID
    namespace = UUID.v5_binary(UUID.dns_namespace(), "threadline.demo")
    UUID.format(UUID.v5_binary(namespace, key))
  end

  defp stress_assigns(case_name) do
    case_name
    |> stress_story_id!()
    |> StressFixtures.assigns_for()
    |> case do
      {:ok, assigns} -> assigns
      {:error, _reason} -> %{}
    end
  end

  defp stress_story_id!(case_name), do: Map.fetch!(@stress_story_allowlist, case_name)
end
