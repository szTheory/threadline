if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.StaticPreviewControlsTest do
    @moduledoc """
    A static preview shows the controls its screen has in that state,
    enabled-looking and inert (SWP-01). The rule is in `DESIGN-SYSTEM.md`.

    Each case renders the same component twice, mounted and as a preview, and
    compares the controls by name and by whether they are disabled. The element
    may differ, such as a button standing in for a link.
    """
    use ExUnit.Case, async: true

    import Phoenix.LiveViewTest

    alias Threadline.OperatorSurface.Components.SurfaceHeader
    alias Threadline.OperatorSurface.Live.EvidenceLive
    alias Threadline.OperatorSurface.Live.ExportStatusLive
    alias Threadline.OperatorSurface.Live.ExportStatusLive.Components, as: Exports
    alias Threadline.OperatorSurface.Live.PolicyRedactionLive
    alias Threadline.OperatorSurface.Live.RetentionHistoryLive.Components, as: Retention
    alias Threadline.OperatorSurface.Live.RowHistoryView
    alias Threadline.OperatorSurface.Live.TimelineLive.{Changes, Filters, RecordLookup}
    alias Threadline.OperatorSurface.Live.TimelineLive.SavedSearchModal
    alias Threadline.OperatorSurface.Live.TransactionLive
    alias Threadline.Semantics.ActorRef

    @at ~U[2026-05-26 14:30:00Z]
    @controls "a[href], button, input:not([type=hidden]), select, textarea, summary"

    describe "Results" do
      test "the load error keeps Retry and its next step" do
        assert {"Retry", false} in assert_same_controls(&results_load_error/1)

        assert [{"Threadline couldn’t load the saved results. Try again.", _}] =
                 find(results_load_error(true), ".tl-page-state__body")
      end

      test "the mounted load error binds Retry" do
        assert [{"Retry", %{"phx-click" => "retry"}}] =
                 find(results_load_error(false), ".tl-page-state__actions button")
      end
    end

    describe "Timeline" do
      test "the read failure and the empty result keep their one action enabled" do
        read_failure = fn static_preview ->
          render_component(&Filters.results_error/1,
            timeline_path: "/audit/timeline",
            static_preview: static_preview
          )
        end

        empty = fn static_preview ->
          render_component(&Filters.results_empty/1,
            timeline_path: "/audit/timeline",
            filters_raw: %{"table" => "tickets"},
            static_preview: static_preview
          )
        end

        assert [{"Retry search", false}] = assert_same_controls(read_failure)
        assert [{_label, false}] = assert_same_controls(empty)
      end

      test "a failed search keeps Retry search when drawn through the results feedback" do
        feedback = fn static_preview ->
          render_component(&Filters.results_feedback/1,
            form_error: nil,
            query_error: true,
            timeline_path: "/audit/timeline",
            filter_query: "table=tickets",
            empty_changes: true,
            unknown_table_attempted: false,
            filters_raw: %{"table" => "tickets"},
            audited_tables: ["tickets"],
            match_count: nil,
            static_preview: static_preview
          )
        end

        assert [{"Retry search", false}] = assert_same_controls(feedback)

        assert [{"Retry search", %{"href" => "/audit/timeline?table=tickets"}}] =
                 find(feedback.(false), ".tl-empty__actions a")
      end

      test "the header heading id follows the preview prefix only in a preview" do
        heading = fn options ->
          html =
            render_component(
              &Filters.timeline_command/1,
              [filters_raw: %{}, audited_tables: ["tickets"], timeline_path: "/audit/timeline"] ++
                options
            )

          [{"Timeline", %{"id" => id}}] = find(html, "h1")
          assert [_] = find(html, ~s(section.tl-timeline-command[aria-labelledby="#{id}"]))
          id
        end

        for options <- [[], [preview_prefix: "shift"], [static_preview: true]] do
          assert heading.(options) == "timeline-command-title"
        end

        assert heading.(static_preview: true, preview_prefix: "shift") == "shift-title"
      end

      test "the search form keeps Search tools, pointing at no missing drawer" do
        form = fn static_preview ->
          render_component(&Filters.filter_form/1,
            filters_raw: %{},
            audited_tables: ["tickets"],
            timeline_path: "/audit/timeline",
            static_preview: static_preview
          )
        end

        assert {"Search tools", false} in assert_same_controls(form)

        assert [{_, search_tools}] =
                 form.(true)
                 |> find("button")
                 |> Enum.filter(&(elem(&1, 0) == "Search tools"))

        refute Map.has_key?(search_tools, "aria-controls")
      end

      test "a filter chip is not announced as disabled" do
        summary = fn static_preview ->
          render_component(&Filters.active_filter_summary/1,
            window: %{label: "1 hour", detail: "One hour", title: "One hour"},
            filters_raw: %{"table" => "tickets"},
            timeline_path: "/audit/timeline",
            static_preview: static_preview
          )
        end

        assert [{"Remove table filter", false}] = assert_same_controls(summary)
        refute summary.(true) =~ "aria-disabled"
      end

      test "record lookup offers Open record history enabled" do
        lookup = fn options ->
          render_component(
            &RecordLookup.lookup/1,
            [tables: ["tickets"], lookup: %{table: "", record_id: "", error: nil}] ++ options
          )
        end

        mounted = controls(lookup.([]))
        assert {"Open record history", false} in mounted

        for options <- [
              [static_preview: true],
              [static_preview: true, editable_preview: true],
              [editable_preview: true]
            ] do
          html = lookup.(options)
          assert controls(html) == mounted
          assert acting(html) == []
        end
      end

      test "a row offers Open transaction without a preview destination" do
        change = %{
          transaction_id: "4f8354b3-451a-49e9-b451-f397a5de6650",
          op: "update",
          table_schema: "public",
          table_name: "tickets",
          table_pk: %{"id" => "4521"},
          captured_at: @at,
          transaction: %{actor_ref: %{type: "user", id: "ana"}, action: nil}
        }

        list = fn static_preview ->
          render_component(&Changes.change_list/1,
            changes: [{"row-1", change}],
            base_path: "/audit",
            static_preview: static_preview
          )
        end

        assert {"Open transaction", false} in assert_same_controls(list)
      end
    end

    describe "Search tools" do
      test "keeps every control, with no event and no host link" do
        for assigns <- [[], [form_error: "not applied", export_ready: false]] do
          drawer = &search_tools(&1, assigns)
          names = drawer |> assert_same_controls() |> Enum.map(&elem(&1, 0))

          assert "Close" in names
          assert "Apply saved search Ticket replies" in names
          assert "Delete Ticket replies" in names
          assert "Save search" in names
          assert find(drawer.(true), ~s(a[href^="/audit"])) == []
        end

        assert {"Copy search URL", true} in controls(search_tools(true, form_error: "no"))
      end

      test "the mounted drawer keeps its events and links" do
        html = search_tools(false, [])

        for event <- ~w(apply-view delete-view request_background_export) do
          assert [_] = find(html, ~s(button[phx-click="#{event}"]))
        end

        assert [_] = find(html, ~s(form#save-view-form[phx-submit="save-view"]))
        assert [_] = find(html, ~s(a[href="/audit/exports?table=tickets"][data-phx-link]))
        assert [_, _, _] = find(html, ~s(a[download][href^="/audit/exports/changes."]))
        assert [_] = find(html, ~s(a[href="/audit/coverage"]))
        assert [_] = find(html, ~s(a[href="/audit/evidence"]))
      end

      test "ids carry the given prefix and the mounted ids are unchanged" do
        ids = fn html ->
          html
          |> LazyHTML.from_fragment()
          |> LazyHTML.query("[id]")
          |> LazyHTML.attribute("id")
        end

        mounted = ids.(search_tools(false, []))

        for id <- ~w(timeline-filters-drawer timeline-filters-drawer-title
                     timeline-filters-drawer-description timeline-share-hint save-view-form) do
          assert id in mounted
        end

        preview = search_tools(true, id_prefix: "saved", show: true)
        drawn = ids.(preview)

        assert "saved-timeline-filters-drawer" in drawn
        assert Enum.all?(drawn, &String.starts_with?(&1, "saved-"))

        for attribute <- ~w(aria-labelledby aria-describedby),
            {_, attributes} <- find(preview, "[#{attribute}]") do
          assert attributes[attribute] in drawn
        end

        assert [{_, container}] = find(preview, "#saved-timeline-filters-drawer")
        refute container["class"] =~ "hidden"
        refute Map.has_key?(container, "phx-mounted")
        assert find(preview, "[aria-modal]") == []
      end
    end

    describe "Delete saved search" do
      @delete_errors [
        nil,
        "Could not delete this saved search. Try again.",
        "This saved search is no longer available."
      ]

      test "keeps both choices, with nothing bound" do
        for error <- @delete_errors do
          names = assert_same_controls(&delete_dialog(&1, error: error))

          assert names == [{"Keep saved search", false}, {"Delete search", false}]
        end
      end

      test "the mounted dialog keeps its events and focus handling" do
        html = delete_dialog(false, [])
        id = "saved-search-delete-confirm"

        assert [{_, container}] = find(html, "#" <> id)

        for name <- ~w(phx-mounted phx-remove data-tl-hide data-tl-cancel) do
          assert Map.has_key?(container, name)
        end

        assert [{_, %{"phx-click" => _}}] = find(html, "##{id}-bg")

        assert [{_, %{"phx-key" => "escape", "tabindex" => "-1"}}] =
                 find(html, "##{id}-content[phx-window-keydown]")

        assert [{_, %{"aria-modal" => "true", "aria-labelledby" => labelled}}] =
                 find(html, ~s([role="dialog"]))

        assert labelled == id <> "-title"
        assert [_] = find(html, ~s(button[phx-click="close-delete-view"]))
        assert [_] = find(html, ~s(button[phx-click="confirm-delete-view"]))
      end

      test "a preview is a labelled dialog with no commands" do
        html = delete_dialog(true, id: "long-delete")

        elements =
          for node <- html |> LazyHTML.from_fragment() |> LazyHTML.query("*") do
            node |> LazyHTML.attributes() |> hd() |> Map.new()
          end

        commands =
          for attributes <- elements,
              {name, _} <- attributes,
              String.starts_with?(name, "phx-") or
                name in ~w(data-tl-hide data-tl-cancel tabindex aria-modal) do
            name
          end

        ids = for %{"id" => id} <- elements, do: id

        assert commands == []
        assert Enum.all?(ids, &String.starts_with?(&1, "long-delete"))

        assert [{_, dialog}] = find(html, ~s([role="dialog"]))
        assert dialog["aria-labelledby"] in ids
        assert dialog["aria-describedby"] in ids
        assert [{_, container}] = find(html, "#long-delete")
        refute container["class"] =~ "hidden"
      end
    end

    describe "Row history drawer" do
      test "offers Close and each saved change" do
        drawer = &drawer(&1, %{history: [%{op: :insert, captured_at: @at}]})
        names = drawer |> assert_same_controls() |> Enum.map(&elem(&1, 0))

        assert "Close" in names
        assert Enum.any?(names, &(to_string(&1) =~ "INSERT"))
      end

      test "offers Retry row history where the read can be retried" do
        drawer = &drawer(&1, %{error: "Row history is unavailable.", retryable: true})

        assert {"Retry row history", false} in assert_same_controls(drawer)
      end

      test "keeps the invalid time hint and View latest snapshot" do
        drawer = &drawer(&1, %{snapshot_invalid?: true, snapshot_result: nil, as_of_dt: nil})

        assert {"View latest snapshot", false} in assert_same_controls(drawer)

        assert drawer.(true) =~
                 "Enter a valid date and time, or clear the field to view the latest snapshot."
      end

      test "keeps a preview destination for Close as a plain link" do
        html = drawer(true, %{close_path: "#transaction"})

        assert [{"Close", %{"href" => "#transaction"} = close}] =
                 find(html, "a[data-tl-initial-focus]")

        refute Map.has_key?(close, "data-phx-link")
      end
    end

    describe "Transaction" do
      test "a routeable change offers Row history without a preview destination" do
        change = %{
          change_diff: %{
            "id" => "change-1",
            "op" => "UPDATE",
            "table_name" => "tickets",
            "table_pk" => %{"id" => "4521"},
            "captured_at" => @at,
            "field_changes" => []
          }
        }

        list = fn static_preview ->
          render_component(&TransactionLive.change_list/1,
            changes: [{"change-1", change}],
            base_path: "/audit",
            static_preview: static_preview
          )
        end

        assert {"Row history", false} in assert_same_controls(list)
      end
    end

    describe "read errors" do
      test "the transaction load error keeps Retry and Open timeline" do
        error = fn static_preview ->
          options =
            if static_preview,
              do: [static_preview: true],
              else: [retry_path: "/audit/transactions/1", timeline_path: "/audit/timeline"]

          render_component(&TransactionLive.load_error/1, options)
        end

        assert [{"Retry", false}, {"Open timeline", false}] = assert_same_controls(error)
        assert error.(true) =~ "Retry or return to Timeline."
      end
    end

    describe "Exports" do
      test "export details keep their links" do
        detail = fn static_preview ->
          render_component(&Exports.job_detail/1,
            job: export_job(),
            base_path: "/audit",
            static_preview: static_preview
          )
        end

        names = detail |> assert_same_controls() |> Enum.map(&elem(&1, 0))
        assert "Exports" in names
        assert "View in Timeline" in names
      end

      test "an export that is unavailable keeps its way back" do
        unavailable = fn static_preview ->
          render_component(&Exports.job_unavailable/1,
            base_path: "/audit",
            static_preview: static_preview
          )
        end

        assert [{"Exports", false}] = assert_same_controls(unavailable)
        assert unavailable.(true) =~ "Export unavailable"
        assert unavailable.(true) =~ "Choose another export from the list."
      end

      test "the Exports page keeps the controls of its carried Timeline and Results filters" do
        timeline = %{
          status: :valid,
          query_params: %{"table" => "tickets"},
          pairs: [{"table", "tickets"}]
        }

        results = %{
          status: :valid,
          pairs: [{"subject", "retention_run"}],
          evidence_path: "/audit/evidence?subject=retention_run"
        }

        for {label, carried} <- [
              {"Queue Timeline export", [timeline_export_context: timeline]},
              {"Use scoped download",
               [timeline_export_context: timeline, threadline_export_scope: %{}]},
              {"View these results", [evidence_export_context: results]}
            ] do
          page = fn static_preview ->
            render_component(
              &ExportStatusLive.page/1,
              [
                base_path: "/audit",
                exports_enabled: true,
                jobs_state: :loaded,
                threadline_actor_ref: %ActorRef{type: :user, id: "owner"},
                static_preview: static_preview
              ] ++ carried
            )
          end

          assert {label, false} in assert_same_controls(page)
        end
      end

      test "recent exports show their search field" do
        history = fn static_preview ->
          render_component(&Exports.job_history/1,
            job_groups: [%{title: "Ready to download", jobs: [export_job()]}],
            base_path: "/audit",
            static_preview: static_preview
          )
        end

        assert_same_controls(history)

        # The embedded script reveals it on the mounted page. A preview shows it
        # whether or not the story includes that script, which filters locally.
        assert [{_, mounted}] = find(history.(false), "[data-tl-export-search-control]")
        assert Map.has_key?(mounted, "hidden")
        assert [{_, preview}] = find(history.(true), "[data-tl-export-search-control]")
        refute Map.has_key?(preview, "hidden")
        refute Map.has_key?(preview, "inert")
      end

      test "history notices keep their one action" do
        for component <- [
              &Exports.history_error/1,
              &Exports.history_empty/1,
              &Exports.scoped_history_unavailable/1
            ] do
          notice = fn static_preview ->
            render_component(component, base_path: "/audit", static_preview: static_preview)
          end

          assert [{_label, false}] = assert_same_controls(notice)
        end
      end
    end

    describe "shared chrome and the other screens" do
      test "the header and sidebar keep every link and display control" do
        header = fn static_preview ->
          render_component(&SurfaceHeader.surface_header/1,
            coverage: %{uncovered_count: 0},
            base_path: "/audit",
            coverage_enabled: true,
            policy_enabled: true,
            evidence_enabled: true,
            exports_enabled: true,
            static_preview: static_preview
          )
        end

        assert {"Audit cleanup", false} in assert_same_controls(header)
      end

      test "audit cleanup keeps start, run again and the saved result links" do
        run = %{
          id: "run-1",
          status: "failed",
          started_at: @at,
          cutoff_at: @at,
          deleted_count: 5,
          error_message: "prune_error",
          origin: "manual",
          actor_ref: nil
        }

        result = %{
          id: "result-1",
          recorded_at: @at,
          summary_status: "completed",
          subject_ref: %{"run_id" => "run-1"},
          subject_ref_json: ~s({"run_id":"run-1"})
        }

        page = fn static_preview ->
          render_component(&Retention.retention_page/1,
            runs_state: :loaded,
            retention_actions: %{evidence_path: "/audit/evidence?subject=retention_run"},
            runs: [{"run-1", run}],
            runs_count: 1,
            default_limit: 20,
            streamed: false,
            start_path: "/audit/policy/retention/new",
            latest_failure_id: "run-1",
            saved_results: %{state: :loaded, rows: [result], more?: true},
            static_preview: static_preview
          )
        end

        names = page |> assert_same_controls() |> Enum.map(&elem(&1, 0))
        assert "Start a cleanup" in names
        assert "Run cleanup again" in names
      end

      test "redaction keeps the schema choice and the way back to public" do
        inspection = fn static_preview ->
          render_component(&PolicyRedactionLive.inspection/1,
            schema: "support",
            available_schemas: ["public", "support"],
            form_error: "Choose a schema from the list.",
            base_path: "/audit",
            static_preview: static_preview
          )
        end

        assert [_schema, {"Use public schema", false}] = assert_same_controls(inspection)
      end
    end

    defp results_load_error(static_preview) do
      render_component(&EvidenceLive.presentation/1,
        base_path: "/audit",
        request: %{subject: "retention_run", subject_ref: %{"run_id" => "run-1"}, mode: :latest},
        read_unavailable: true,
        static_preview: static_preview
      )
    end

    defp search_tools(static_preview, overrides) do
      render_component(
        &Filters.timeline_filter_drawer/1,
        Keyword.merge(
          [
            coverage_enabled: true,
            evidence_enabled: true,
            exports_enabled: true,
            actor_ref: %ActorRef{type: :user, id: "maya"},
            saved_views: [
              %{id: "view-1", name: "Ticket replies", filters: %{"table" => "tickets"}}
            ],
            search_url: "https://example.test/audit/timeline?table=tickets",
            form_error: nil,
            base_path: "/audit",
            filter_query: "table=tickets",
            export_ready: true,
            background_export_ready: true,
            static_preview: static_preview
          ],
          overrides
        )
      )
    end

    defp delete_dialog(static_preview, overrides) do
      render_component(
        &SavedSearchModal.saved_search_delete_modal/1,
        Keyword.merge(
          [view: %{id: "view-1", name: "Ticket replies"}, static_preview: static_preview],
          overrides
        )
      )
    end

    # A preview has no destination for Close unless a story gives it one.
    defp drawer(static_preview, overrides) do
      render_component(
        &RowHistoryView.drawer/1,
        Map.merge(
          %{
            id: "history",
            table: "tickets",
            record_id: "4521",
            history: [],
            error: nil,
            retryable: false,
            close_path: if(!static_preview, do: "/audit/timeline"),
            history_path: "/audit/history/tickets/4521",
            snapshot_result: {:ok, %{}},
            as_of_dt: @at,
            static_preview: static_preview
          },
          overrides
        )
      )
    end

    defp export_job do
      %{
        id: "job-1",
        status: "completed",
        file_path: "exports/job-1.csv",
        query_params: %{"table" => "tickets"},
        inserted_at: @at,
        expires_at: nil
      }
    end

    defp assert_same_controls(render) do
      mounted = controls(render.(false))
      preview = render.(true)

      assert controls(preview) == mounted
      assert acting(preview) == []
      mounted
    end

    # Each control as its accessible name and whether it is disabled.
    defp controls(html) do
      for node <- html |> LazyHTML.from_fragment() |> LazyHTML.query(@controls) do
        [attributes] = LazyHTML.attributes(node)
        attributes = Map.new(attributes)

        name =
          attributes["aria-label"] ||
            if(LazyHTML.tag(node) in [["input"], ["select"], ["textarea"]],
              do: attributes["name"],
              else: squish(LazyHTML.text(node))
            )

        {name, Map.has_key?(attributes, "disabled")}
      end
    end

    # Event and navigation bindings that would still act: any outside `inert`.
    # `phx-mounted` is left out: it moves focus on load, nothing a press triggers.
    defp acting(html), do: html |> LazyHTML.from_fragment() |> LazyHTML.to_tree() |> bound()

    defp bound(nodes) do
      Enum.flat_map(nodes, fn
        {tag, attributes, children} ->
          if List.keymember?(attributes, "inert", 0),
            do: [],
            else: bindings(tag, attributes) ++ bound(children)

        _text_or_comment ->
          []
      end)
    end

    defp bindings(tag, attributes) do
      for {name, value} <- attributes, binding?(tag, name, value), do: {tag, name, value}
    end

    # A fragment moves within the preview itself.
    defp binding?(_tag, "href", "#" <> _), do: false
    defp binding?("a", "href", _value), do: true

    defp binding?(_tag, "phx-" <> name, _value),
      do: name not in ~w(debounce disable-with update mounted)

    defp binding?(_tag, name, _value), do: name == "data-phx-link"

    # Each element matching `selector`, as its text and its attributes.
    defp find(html, selector) do
      for node <- html |> LazyHTML.from_fragment() |> LazyHTML.query(selector) do
        [attributes] = LazyHTML.attributes(node)
        {squish(LazyHTML.text(node)), Map.new(attributes)}
      end
    end

    defp squish(text), do: text |> String.split() |> Enum.join(" ")
  end
end
