if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.RenderedOutputContractTest.Auth do
    def authorize(_), do: true
    def coverage_authorize(_), do: true
  end

  defmodule Threadline.OperatorSurface.RenderedOutputContractTest.FakeUser do
    use Ecto.Schema

    @primary_key {:id, :string, autogenerate: false}
    schema "users" do
      field(:name, :string)
    end
  end

  defmodule Threadline.OperatorSurface.RenderedOutputContractTest.FakeTicketReply do
    use Ecto.Schema

    @primary_key {:id, :string, autogenerate: false}
    schema "ticket_replies" do
      field(:body, :string)
    end
  end

  defmodule Threadline.OperatorSurface.RenderedOutputContractTest.Router do
    use Threadline.OperatorSurfaceTest.Router

    alias Threadline.OperatorSurface.RenderedOutputContractTest.Auth

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit",
        adopter_acknowledges_unauthenticated: true,
        repo: Threadline.Test.Repo,
        schemas: %{
          "ticket_replies" =>
            Threadline.OperatorSurface.RenderedOutputContractTest.FakeTicketReply,
          "users" => Threadline.OperatorSurface.RenderedOutputContractTest.FakeUser
        },
        coverage_authorize_fn: &Auth.coverage_authorize/1,
        policy_authorize_fn: &Auth.authorize/1,
        evidence_authorize_fn: &Auth.authorize/1,
        export_authorize_fn: &Auth.authorize/1
      )
    end
  end

  defmodule Threadline.OperatorSurface.RenderedOutputContractTest.Endpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.RenderedOutputContractTest.Router
  end

  defmodule Threadline.OperatorSurface.RenderedOutputContractTest do
    @moduledoc false
    use Threadline.DataCase, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.RenderedOutputContractTest.Endpoint

    alias Threadline.OperatorSurface.StressFixtures
    alias Threadline.OperatorSurface.Style

    @planning_attributes ~w(data-earned-flow data-persona data-jtbd)
    @reference_corpus_root "test/fixtures/operator_surface"
    @reference_manifest_entry_count 1
    @exception_fields [:after, :before, :delta, :expiry, :node_id, :rationale]
    @max_exception_entries 3
    @planning_vocabulary [
      {:phase, ~r/(?<![A-Za-z0-9])phase(?:[\s_-]+)?\d+(?![A-Za-z0-9])/i},
      {:milestone, ~r/(?<![A-Za-z0-9])milestone(?:[\s_-]+)?v?\d+(?:\.\d+)*(?![A-Za-z0-9])/i},
      {:decision, ~r/(?<![A-Za-z0-9])(?:decision[\s_-]*|D-)\d+(?![A-Za-z0-9])/i},
      {:requirement, ~r/(?<![A-Za-z0-9])(?:requirement[\s_-]*|REQ-)\d+(?![A-Za-z0-9])/i},
      {:owner_phase, ~r/(?<![A-Za-z0-9])owner[\s_-]*phase(?![A-Za-z0-9])/i},
      {:data, ~r/(?<![A-Za-z0-9])DATA[\s_-]*\d+(?![A-Za-z0-9])/i},
      {:earned_flow, ~r/(?<![A-Za-z0-9])EF\d+(?![A-Za-z0-9])/i},
      {:persona, ~r/(?<![A-Za-z0-9])P\d+(?![A-Za-z0-9])/i},
      {:job, ~r/(?<![A-Za-z0-9])J\d+(?![A-Za-z0-9])/i}
    ]

    # Historical Phase 238 receipts remain frozen while the active representative
    # nodes below move the record lookup into Timeline.
    @pre_edit_receipts %{
      "start.record_lookup" => %{
        elements: 20,
        sha256: "f2434dc7348b02c0d74ea212cc6f8fd074b724d9b31f64ca5ce98235a10c3b87"
      },
      "start.correlation_lookup" => %{
        elements: 12,
        sha256: "a8ec0f2609ec9ec3493564f90e772008ab6e9284a2230635920cc2a1682cdb1b"
      },
      "exports.timeline_context" => %{
        elements: 45,
        sha256: "568e22a7119d9e5753bddabf42e4d92f9212f7241d4821aae9c52f8e9d84448a"
      },
      "exports.evidence_context" => %{
        elements: 42,
        sha256: "7a62c0f043c5c02b160d2fd45d3facc40f06ef2e94bb3834c2de62020b29c764"
      },
      "evidence.carry_to_exports" => %{
        elements: 1,
        sha256: "16250bb948aa1f2dcb3d36d78418c9b151fcf49fa5cb438c710588f2f8859810"
      },
      "row_history.shell" => %{
        elements: 114,
        sha256: "4994a628aaeb94eeb33ba105015bdfa05a36994316787f40a6d7f27dc838ebbf"
      },
      "timeline.carry_to_exports" => %{
        elements: 4,
        sha256: "eb676f68c6ff8f1073d2974ca829b9997a4695ad5734cc8ac2027dd676833c2a"
      }
    }
    @phase_240_receipts %{
      "start.record_lookup" => %{
        elements: 20,
        sha256: "c2df4557e8cd230da5fbd64275b9753c339527ad681dd81810701d2d4e6287ce"
      },
      "start.correlation_lookup" => %{
        elements: 12,
        sha256: "eb8c3a7ea07c63c3b386244c4f356d1820bbdd15eea970d678a2c5dbe8a4f9b8"
      },
      "exports.timeline_context" => %{
        elements: 49,
        sha256: "e172d6b5460e42f716101671b48cbfbb197a683bc7d07b52ddc5d1a9f7bda313"
      },
      "exports.evidence_context" => %{
        elements: 45,
        sha256: "896fb7295a14dcdb6a12f04ad9ea2def3e5005cc3d0bac94e2b6ced3900f7252"
      },
      "evidence.carry_to_exports" => %{
        elements: 1,
        sha256: "16250bb948aa1f2dcb3d36d78418c9b151fcf49fa5cb438c710588f2f8859810"
      },
      "row_history.shell" => %{
        elements: 118,
        sha256: "baf2ca11fb3c1a3d0a91a9238bad66472bf7453b30f4a8f50b44c864fb80bac0"
      },
      "timeline.carry_to_exports" => %{
        elements: 4,
        sha256: "eb676f68c6ff8f1073d2974ca829b9997a4695ad5734cc8ac2027dd676833c2a"
      }
    }
    # Plans 250-02/04 deliberately replace the shell logo and theme controls.
    # A causal comparison with only the prior header/logo restored passed all
    # seven historical receipts. Keep those receipts intact and change only the
    # current shell pin; the other six current structures retain their pins.
    # Plan250-08 adds the shared full-ID/copy reference inside the drawer (+7 elements).
    @phase_250_receipts Map.put(@phase_240_receipts, "row_history.shell", %{
                          elements: 123,
                          sha256:
                            "b3ee7b27e9d0080546576bd4f1f57832812e94f7a64fabbced784ae7bc5cfaa5"
                        })

    # Plan251-01 removes redundant deferred container focus handlers. The prior
    # 24-test contract invocation passed before this two-selector change; only
    # the shell digest changed, with the same element count and six other pins.
    @phase_251_receipts Map.put(@phase_250_receipts, "row_history.shell", %{
                          elements: 123,
                          sha256:
                            "a61337366a1af79e0c9ca89d4b333aa98dea428ce66e47521094ccc8802beb82"
                        })

    # Selected-schema badge copy/attributes intentionally change only the shared
    # shell. The failed pre-update comparison retained all six other receipts.
    @phase_251_coverage_receipts Map.put(@phase_251_receipts, "row_history.shell", %{
                                   elements: 123,
                                   sha256:
                                     "751e613b8b7c5717a339c3ca1bc734983cbed71502db8efff0352316b0302c3a"
                                 })

    # The current operator entry point is Timeline. Keep the earlier Home
    # lookup receipts as historical evidence, and pin the replacement controls
    # in their current Timeline location.
    # The v1.57 design review consolidated the Results states, reworked the Audit
    # cleanup controls and the shared toolbar, and rebuilt the row-history drawer.
    # Keep the historical maps above intact and pin the reviewed current structures.
    # The header coverage chip then split into a schema span and a result span, so
    # only the shell pin moved, by two elements. The Results wording then moved the
    # Exports context pin: its filter list is labelled "Results filters".
    @current_candidate_receipts %{
      "evidence.carry_to_exports" => %{
        elements: 1,
        sha256: "16250bb948aa1f2dcb3d36d78418c9b151fcf49fa5cb438c710588f2f8859810"
      },
      "exports.evidence_context" => %{
        elements: 30,
        sha256: "01e92ffa774a80e0e8578199a116c2a942b39e1095c92d95e252fbab21c0dcfc"
      },
      "exports.timeline_context" => %{
        elements: 29,
        sha256: "fa2c330cbfad18ee9b8e261422223f4c1f361dd80b22a791b55d6add16218592"
      },
      "row_history.shell" => %{
        elements: 216,
        sha256: "8f7844e7795fa5aa8bf1e3c80594abd17ff17502d1ff7ee3ecea2e75d2a3013e"
      },
      "timeline.carry_to_exports" => %{
        elements: 4,
        sha256: "eb676f68c6ff8f1073d2974ca829b9997a4695ad5734cc8ac2027dd676833c2a"
      },
      "timeline.filters" => %{
        elements: 143,
        sha256: "a0683bcc6d6952157a6c0ab918496e6e8d638c4c34127eabd045bb43457287f9"
      },
      "timeline.record_lookup" => %{
        elements: 14,
        sha256: "e54e0aa2d3e2c3e752259feebc6c01f7fc6aa919c31027e3a3c4f530955fa392"
      }
    }

    @representative_node_ids @current_candidate_receipts |> Map.keys() |> Enum.sort()

    setup_all do
      original_export_interval = Application.get_env(:threadline, :export_status_poll_ms)
      original_timeline_interval = Application.get_env(:threadline, :timeline_poll_ms)
      Application.put_env(:threadline, :export_status_poll_ms, 60_000)
      Application.put_env(:threadline, :timeline_poll_ms, 60_000)

      on_exit(fn ->
        restore_env(:export_status_poll_ms, original_export_interval)
        restore_env(:timeline_poll_ms, original_timeline_interval)
        Application.delete_env(:threadline, @endpoint)
      end)

      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      {:ok, conn: Phoenix.ConnTest.build_conn()}
    end

    test "tracked render-capable source inventory stays explicit and non-empty" do
      sources = owned_static_sources()

      assert sources == Enum.sort(sources)
      assert sources != []
      assert Enum.all?(sources, &String.valid?(File.read!(&1)))
      assert "lib/threadline/operator_surface/live/start_live.ex" in sources
      assert "lib/threadline/operator_surface/live/stress_live.ex" in sources
      assert "lib/threadline/operator_surface/stress_fixtures.ex" in sources
      assert "lib/threadline/operator_surface/style.ex" in sources
      assert "lib/threadline/operator_surface/style/01_tokens.css" in sources

      offenders =
        Enum.flat_map(sources, fn path ->
          scan_planning_attributes(path, File.read!(path))
        end)

      assert offenders == []
    end

    test "planning vocabulary matchers report actionable lines and honor token boundaries" do
      controls = """
      Phase 201
      milestone-v1.40
      D-08 and decision 9
      REQ-12 and requirement_13
      owner-phase DATA-02 EF3 P1 J6
      """

      offenders = scan_planning_vocabulary("positive-control", controls)

      assert MapSet.new(Enum.map(offenders, & &1.kind)) ==
               MapSet.new(Enum.map(@planning_vocabulary, &elem(&1, 0)))

      assert Enum.all?(offenders, fn offender ->
               offender.file == "positive-control" and offender.line > 0 and
                 is_binary(offender.match) and offender.match != ""
             end)

      assert scan_planning_vocabulary(
               "boundary-control",
               "xPhase 201 Phase 201x xEF3 EF3x AP1 P1x AJ6 J6x DATA-02x"
             ) == []
    end

    test "planning-attribute matcher is actionable without declaring the current output clean" do
      html = """
      <section data-earned-flow="EF3" data-persona='P3' data-jtbd="J6"></section>
      """

      assert Enum.map(scan_planning_attributes("positive-control", html), & &1.kind) ==
               Enum.map(@planning_attributes, &String.to_atom(String.replace(&1, "-", "_")))

      assert Enum.all?(scan_planning_attributes("positive-control", html), fn offender ->
               offender.file == "positive-control" and offender.line == 1 and
                 String.starts_with?(offender.match, "data-")
             end)

      assert scan_planning_attributes("clean-control", "<section data-state=\"ready\"></section>") ==
               []
    end

    test "exact seven-node representative inventory rejects incomplete sets and planning attributes",
         %{conn: conn} do
      inventory = representative_render_inventory(conn)

      assert map_size(inventory) == 7
      assert Map.keys(inventory) |> Enum.sort() == @representative_node_ids

      assert {:error, {:unexpected_inventory, []}} = validate_render_inventory(%{})

      incomplete = Map.delete(inventory, "timeline.carry_to_exports")

      assert {:error, {:unexpected_inventory, incomplete_ids}} =
               validate_render_inventory(incomplete)

      assert incomplete_ids ==
               Enum.reject(@representative_node_ids, &(&1 == "timeline.carry_to_exports"))

      clean_control_inventory =
        Map.new(@representative_node_ids, &{&1, "<section data-state=\"ready\"></section>"})

      for attribute <- @planning_attributes do
        seeded =
          Map.put(
            clean_control_inventory,
            "timeline.carry_to_exports",
            ~s(<a #{attribute}="seed" href="/audit/exports">Carry to Exports</a>)
          )

        expected_kind = String.to_atom(String.replace(attribute, "-", "_"))

        assert {:error,
                {:planning_attributes,
                 [%{file: "timeline.carry_to_exports", kind: ^expected_kind}]}} =
                 validate_render_inventory(seeded)
      end

      assert :ok = validate_render_inventory(inventory)
    end

    test "visible Threadline copy and Style.css comments contain no planning vocabulary", %{
      conn: conn
    } do
      inventory = representative_render_inventory(conn)

      visible_offenders =
        Enum.flat_map(inventory, fn {node_id, html} ->
          html
          |> LazyHTML.from_fragment()
          |> LazyHTML.to_tree()
          |> visible_text()
          |> scan_planning_vocabulary(node_id)
        end)

      fixture_offenders =
        StressFixtures.all()
        |> Enum.flat_map(&Map.values/1)
        |> Enum.filter(&is_binary/1)
        |> Enum.join("\n")
        |> then(&scan_planning_vocabulary("Threadline.OperatorSurface.StressFixtures", &1))

      css = render_component(&Style.css/1, [])

      assert visible_offenders == []
      assert fixture_offenders == []
      assert scan_css_provenance(css) == []
      assert [%{file: "Style.css/1", kind: :phase}] = scan_css_provenance("/* Phase 202 */")

      # Host-supplied values are deliberately outside the static-copy corpus.
      assert [%{kind: :phase}] =
               scan_planning_vocabulary("host-data-control", "Customer note for Phase 201")
    end

    test "previous Home receipts remain historical while the active inventory uses Timeline" do
      assert @pre_edit_receipts["start.record_lookup"] == %{
               elements: 20,
               sha256: "f2434dc7348b02c0d74ea212cc6f8fd074b724d9b31f64ca5ce98235a10c3b87"
             }

      assert @pre_edit_receipts["start.correlation_lookup"] == %{
               elements: 12,
               sha256: "a8ec0f2609ec9ec3493564f90e772008ab6e9284a2230635920cc2a1682cdb1b"
             }

      for historical_node <- ["start.record_lookup", "start.correlation_lookup"] do
        assert Map.has_key?(@phase_240_receipts, historical_node)
        refute Map.has_key?(@current_candidate_receipts, historical_node)
      end

      # The shell pin moved through three reviewed phases before the current one.
      assert @phase_250_receipts["row_history.shell"].elements == 123
      assert @phase_251_receipts["row_history.shell"].elements == 123
      assert @phase_251_coverage_receipts["row_history.shell"].elements == 123
    end

    test "seven current structures match the reviewed Timeline landing receipts", %{conn: conn} do
      receipts =
        conn
        |> representative_render_inventory()
        |> Map.new(fn {node_id, html} -> {node_id, structure_receipt(node_id, html)} end)

      assert Map.keys(receipts) |> Enum.sort() ==
               Map.keys(@current_candidate_receipts) |> Enum.sort()

      assert Enum.all?(receipts, fn {_id, receipt} -> receipt.elements > 0 end)

      assert receipts == @current_candidate_receipts
    end

    test "canonical structure ignores copy and provenance but detects meaningful mutations" do
      baseline = """
      <a id="carry" class="tl-button primary" href="/audit/exports" role="button"
         aria-label="Carry" phx-click="carry"><span>Carry to Exports</span></a>
      """

      equivalent = """
      <a data-earned-flow="EF3" id="carry" class="primary tl-button"
         href="/audit/exports" role="button" aria-label="Carry" phx-click="carry">
        <span>Different copy</span>
      </a>
      """

      assert canonical_structure(baseline) == canonical_structure(equivalent)

      for mutation <- [
            String.replace(baseline, "<a ", "<button ") |> String.replace("</a>", "</button>"),
            String.replace(
              baseline,
              "<span>Carry to Exports</span>",
              "<div><span>Carry to Exports</span></div>"
            ),
            String.replace(baseline, "primary", "secondary"),
            String.replace(baseline, "id=\"carry\"", "id=\"deliver\""),
            String.replace(baseline, "/audit/exports", "/audit/timeline"),
            String.replace(baseline, "role=\"button\"", "role=\"link\""),
            String.replace(baseline, "aria-label=\"Carry\"", "aria-label=\"Deliver\""),
            String.replace(baseline, "phx-click=\"carry\"", "phx-click=\"deliver\"")
          ] do
        refute canonical_structure(baseline) == canonical_structure(mutation)
      end
    end

    test "release exception registry is empty by default and rejects unstable evidence" do
      assert :ok = validate_exception_registry([])

      valid = %{
        node_id: "timeline.record_lookup",
        before: 20,
        after: 21,
        delta: 1,
        rationale: "Measured exception approved for a bounded transition",
        expiry: "2026-10-01"
      }

      assert :ok = validate_exception_registry([valid])

      assert {:error, {:unknown_node_id, "Carry to Exports"}} =
               validate_exception_registry([%{valid | node_id: "Carry to Exports"}])

      assert {:error, {:delta_mismatch, "timeline.record_lookup"}} =
               validate_exception_registry([%{valid | delta: 2}])

      assert {:error, {:invalid_measurement, "timeline.record_lookup"}} =
               validate_exception_registry([%{valid | before: "20"}])

      assert {:error, {:invalid_rationale, "timeline.record_lookup"}} =
               validate_exception_registry([%{valid | rationale: ""}])

      assert {:error, {:invalid_expiry, "timeline.record_lookup"}} =
               validate_exception_registry([%{valid | expiry: "eventually"}])

      assert {:error, {:too_many_entries, 4}} =
               validate_exception_registry(List.duplicate(valid, 4))
    end

    test "immutable reference manifest matches one tracked path and byte hash at a time" do
      manifest = reference_manifest!()
      tracked = tracked_reference_manifest!()

      assert length(manifest) == @reference_manifest_entry_count
      assert :ok = validate_reference_manifest(manifest, tracked)

      assert {:error, :empty_manifest} = validate_reference_manifest([], [])

      assert {:error, {:duplicate_manifest_path, duplicate_path}} =
               validate_reference_manifest([hd(manifest), hd(manifest)], tracked)

      assert duplicate_path == hd(manifest).path

      # A one-entry manifest cannot drop a row and stay non-empty, so the path-set
      # control appends a row the git index does not track.
      untracked_row = %{path: "zz-untracked-reference.json", sha256: String.duplicate("f", 64)}

      assert {:error, {:path_set_mismatch, _details}} =
               validate_reference_manifest(manifest ++ [untracked_row], tracked)

      [first | rest] = manifest
      changed = [%{first | sha256: String.duplicate("0", 64)} | rest]

      assert {:error, {:byte_hash_mismatch, %{path: changed_path}}} =
               validate_reference_manifest(changed, tracked)

      assert changed_path == first.path
    end

    defp owned_static_sources do
      {output, 0} =
        System.cmd("git", [
          "ls-files",
          "--",
          "lib/threadline/operator_surface/live/*.ex",
          "lib/threadline/operator_surface/stress_fixtures.ex",
          "lib/threadline/operator_surface/style.ex",
          "lib/threadline/operator_surface/style/*.css"
        ])

      output
      |> String.split("\n", trim: true)
      |> Enum.filter(&String.ends_with?(&1, [".ex", ".css"]))
      |> Enum.sort()
    end

    defp validate_exception_registry(entries) when is_list(entries) do
      cond do
        length(entries) > @max_exception_entries ->
          {:error, {:too_many_entries, length(entries)}}

        duplicate_node_id = duplicate_exception_node_id(entries) ->
          {:error, {:duplicate_node_id, duplicate_node_id}}

        true ->
          Enum.reduce_while(entries, :ok, &validate_exception_step/2)
      end
    end

    defp validate_exception_registry(_entries), do: {:error, :invalid_registry}

    defp validate_exception_step(entry, :ok) do
      case validate_exception(entry) do
        :ok -> {:cont, :ok}
        {:error, _reason} = error -> {:halt, error}
      end
    end

    defp validate_exception(entry) when is_map(entry) do
      node_id = Map.get(entry, :node_id)

      cond do
        Map.keys(entry) |> Enum.sort() != @exception_fields ->
          {:error, {:invalid_fields, node_id}}

        node_id not in @representative_node_ids ->
          {:error, {:unknown_node_id, node_id}}

        not Enum.all?([entry.before, entry.after, entry.delta], &is_number/1) ->
          {:error, {:invalid_measurement, node_id}}

        entry.after - entry.before != entry.delta ->
          {:error, {:delta_mismatch, node_id}}

        not (is_binary(entry.rationale) and String.trim(entry.rationale) != "") ->
          {:error, {:invalid_rationale, node_id}}

        not valid_iso_date?(entry.expiry) ->
          {:error, {:invalid_expiry, node_id}}

        true ->
          :ok
      end
    end

    defp validate_exception(_entry), do: {:error, {:invalid_fields, nil}}

    defp duplicate_exception_node_id(entries) do
      entries
      |> Enum.map(fn
        %{node_id: node_id} -> node_id
        _entry -> nil
      end)
      |> Enum.reject(&is_nil/1)
      |> Enum.frequencies()
      |> Enum.find_value(fn
        {node_id, count} when count > 1 -> node_id
        _entry -> nil
      end)
    end

    defp valid_iso_date?(value) when is_binary(value) do
      match?({:ok, %Date{}}, Date.from_iso8601(value))
    end

    defp valid_iso_date?(_value), do: false

    defp reference_manifest! do
      @reference_corpus_root
      |> Path.join("manifest.sha256")
      |> File.read!()
      |> String.split("\n", trim: true)
      |> Enum.map(fn line ->
        case Regex.run(~r/^([0-9a-f]{64})  (.+)$/, line) do
          [_, sha256, path] -> %{path: normalize_path(path), sha256: sha256}
          _other -> flunk("malformed reference manifest row: #{inspect(line)}")
        end
      end)
    end

    defp tracked_reference_manifest! do
      {output, 0} = System.cmd("git", ["ls-files", "-z", "--", @reference_corpus_root])

      output
      |> :binary.split(<<0>>, [:global, :trim_all])
      |> Enum.map(&to_string/1)
      |> Enum.map(&Path.relative_to(&1, @reference_corpus_root))
      |> Enum.map(&normalize_path/1)
      |> Enum.reject(
        &(&1 in [
            "README.md",
            "manifest.sha256",
            "route-inventory.json",
            "source-surface-checklist.json"
          ])
      )
      |> Enum.sort()
      |> Enum.map(fn path ->
        bytes = File.read!(Path.join(@reference_corpus_root, path))
        %{path: path, sha256: sha256(bytes)}
      end)
    end

    defp validate_reference_manifest([], []), do: {:error, :empty_manifest}

    defp validate_reference_manifest(manifest, tracked) do
      manifest_paths = Enum.map(manifest, & &1.path)
      tracked_paths = Enum.map(tracked, & &1.path)

      case duplicate_path(manifest_paths) do
        nil ->
          if manifest_paths == Enum.sort(manifest_paths) and manifest_paths == tracked_paths do
            compare_reference_hashes(manifest, tracked)
          else
            {:error,
             {:path_set_mismatch,
              %{
                manifest: manifest_paths,
                tracked: tracked_paths
              }}}
          end

        path ->
          {:error, {:duplicate_manifest_path, path}}
      end
    end

    defp compare_reference_hashes(manifest, tracked) do
      Enum.zip(manifest, tracked)
      |> Enum.find_value(:ok, fn {expected, actual} ->
        if expected.sha256 == actual.sha256 do
          false
        else
          {:error,
           {:byte_hash_mismatch,
            %{path: expected.path, expected: expected.sha256, actual: actual.sha256}}}
        end
      end)
    end

    defp duplicate_path(paths) do
      paths
      |> Enum.frequencies()
      |> Enum.find_value(fn
        {path, count} when count > 1 -> path
        _entry -> nil
      end)
    end

    defp normalize_path(path), do: String.replace(path, "\\", "/")

    defp sha256(bytes), do: :crypto.hash(:sha256, bytes) |> Base.encode16(case: :lower)

    defp representative_render_inventory(conn) do
      {:ok, _timeline_export, timeline_export_html} =
        live(
          conn,
          "/audit/exports?table=ticket_replies&correlation_id=req_ef3&from=2026-05-01T00:00&to=2026-05-06T23:59"
        )

      subject_ref = URI.encode_www_form(Jason.encode!(%{"delivery_id" => "delivery-1"}))

      {:ok, _evidence_export, evidence_export_html} =
        live(
          conn,
          "/audit/exports?source=evidence&subject=export_delivery&mode=history&subject_ref_json=#{subject_ref}"
        )

      {:ok, _evidence, evidence_html} =
        live(conn, "/audit/evidence?subject=retention_run&mode=history")

      {:ok, _row_history, row_history_html} =
        live(
          conn,
          "/audit/rows/ticket_replies/render-contract-row?as_of=2026-05-03T12:00:00Z"
        )

      {:ok, _timeline, timeline_html} =
        live(
          conn,
          "/audit/timeline?from=2026-05-01T00:00&to=2026-05-06T23:59&table=ticket_replies&correlation_id=req_ef3"
        )

      %{
        "timeline.record_lookup" => select_one!(timeline_html, "form#tl-record-lookup"),
        "timeline.filters" => select_one!(timeline_html, "form#timeline-filters"),
        "exports.timeline_context" =>
          select_one!(timeline_export_html, ~s([data-testid="timeline-export-context"])),
        "exports.evidence_context" =>
          select_one!(evidence_export_html, ~s([data-testid="evidence-export-context"])),
        "evidence.carry_to_exports" => select_one!(evidence_html, ~s(a[href^="/audit/exports"])),
        "row_history.shell" => select_one!(row_history_html, ".threadline-ui"),
        "timeline.carry_to_exports" => select_one!(timeline_html, ~s(a[href^="/audit/exports?"]))
      }
    end

    defp scan_planning_vocabulary(file, content) when is_binary(content) do
      content
      |> String.split("\n")
      |> Enum.with_index(1)
      |> Enum.flat_map(&scan_line_vocabulary(file, &1))
    end

    defp scan_line_vocabulary(file, {line, line_number}) do
      Enum.flat_map(@planning_vocabulary, fn {kind, pattern} ->
        Regex.scan(pattern, line, return: :binary)
        |> Enum.map(fn [match] ->
          %{file: file, kind: kind, line: line_number, match: match}
        end)
      end)
    end

    defp scan_planning_attributes(file, content) when is_binary(content) do
      content
      |> String.split("\n")
      |> Enum.with_index(1)
      |> Enum.flat_map(&scan_line_attributes(file, &1))
    end

    defp scan_line_attributes(file, {line, line_number}) do
      Enum.flat_map(@planning_attributes, fn attribute ->
        pattern = ~r/#{Regex.escape(attribute)}\s*=\s*["'][^"']*["']/i

        Regex.scan(pattern, line, return: :binary)
        |> Enum.map(fn [match] ->
          %{
            file: file,
            kind: String.to_atom(String.replace(attribute, "-", "_")),
            line: line_number,
            match: match
          }
        end)
      end)
    end

    defp validate_render_inventory(inventory) when is_map(inventory) do
      actual_ids = inventory |> Map.keys() |> Enum.sort()

      if actual_ids == @representative_node_ids do
        offenders =
          Enum.flat_map(@representative_node_ids, fn node_id ->
            scan_planning_attributes(node_id, Map.fetch!(inventory, node_id))
          end)

        case offenders do
          [] -> :ok
          offenders -> {:error, {:planning_attributes, offenders}}
        end
      else
        {:error, {:unexpected_inventory, actual_ids}}
      end
    end

    defp scan_css_provenance(css) do
      Regex.scan(~r{/\*(.*?)\*/}s, css, return: :index)
      |> Enum.flat_map(fn [{comment_offset, comment_length}, {body_offset, body_length}] ->
        comment = binary_part(css, body_offset, body_length)
        starting_line = line_number_at(css, comment_offset)

        "Style.css/1"
        |> scan_planning_vocabulary(comment)
        |> Enum.map(&%{&1 | line: &1.line + starting_line - 1})
        |> Enum.map(&Map.put(&1, :comment_length, comment_length))
      end)
    end

    defp canonical_structure(html) do
      html
      |> LazyHTML.from_fragment()
      |> LazyHTML.to_tree(sort_attributes: true, skip_whitespace_nodes: true)
      |> canonical_nodes()
    end

    defp structure_receipt(node_id, html) do
      canonical = canonical_structure(html)

      %{
        elements: count_elements(canonical),
        sha256:
          :sha256
          |> :crypto.hash(:erlang.term_to_binary({node_id, canonical}))
          |> Base.encode16(case: :lower)
      }
    end

    defp canonical_nodes(nodes) when is_list(nodes) do
      Enum.flat_map(nodes, fn
        {tag, attributes, children} ->
          csrf_input? =
            tag == "input" and List.keyfind(attributes, "name", 0) == {"name", "_csrf_token"}

          coverage_chip? =
            List.keyfind(attributes, "data-testid", 0) == {"data-testid", "coverage-status"}

          normalized_attributes =
            attributes
            |> Enum.reject(fn {name, _value} -> name in @planning_attributes end)
            |> Enum.map(fn
              {"value", _value} when csrf_input? -> {"value", "<csrf-token>"}
              {"class", value} -> {"class", normalize_class(value)}
              {"title", value} when coverage_chip? -> {"title", normalize_checked_time(value)}
              attribute -> attribute
            end)
            |> Enum.sort()

          [{tag, normalized_attributes, canonical_nodes(children)}]

        _text_or_comment ->
          []
      end)
    end

    defp visible_text(nodes) when is_list(nodes) do
      nodes
      |> Enum.flat_map(fn
        {_tag, _attributes, children} -> [visible_text(children)]
        text when is_binary(text) -> [text]
        {:comment, _text} -> []
      end)
      |> Enum.join(" ")
    end

    defp count_elements(nodes) do
      Enum.reduce(nodes, 0, fn {_tag, _attributes, children}, count ->
        count + 1 + count_elements(children)
      end)
    end

    # The coverage chip title carries when the schema was checked. Only that clock
    # value is replaced, so the rest of the title stays part of the receipt.
    defp normalize_checked_time(title) do
      String.replace(
        title,
        ~r/(Today|[A-Z][a-z]{2} \d{1,2}(, \d{4})?), \d{1,2}:\d{2} [AP]M UTC/,
        "<checked-at>"
      )
    end

    defp normalize_class(value) do
      value
      |> String.split()
      |> Enum.sort()
      |> Enum.join(" ")
    end

    defp select_one!(html, selector) do
      case select_trees!(html, selector, 1) do
        [tree] -> tree_html(tree)
      end
    end

    defp select_trees!(html, selector, expected_count) do
      trees =
        html
        |> LazyHTML.from_fragment()
        |> LazyHTML.query(selector)
        |> LazyHTML.to_tree(sort_attributes: true, skip_whitespace_nodes: true)

      assert length(trees) == expected_count,
             "expected #{expected_count} nodes for #{inspect(selector)}, got #{length(trees)}"

      trees
    end

    defp tree_html(tree) do
      [tree]
      |> LazyHTML.from_tree()
      |> LazyHTML.to_html()
    end

    defp line_number_at(content, offset) do
      content
      |> binary_part(0, offset)
      |> String.split("\n")
      |> length()
    end

    defp restore_env(key, nil), do: Application.delete_env(:threadline, key)
    defp restore_env(key, value), do: Application.put_env(:threadline, key, value)
  end
end
