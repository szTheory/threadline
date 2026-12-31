if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.DisclosureStateTest.Row do
    use Ecto.Schema

    @primary_key {:id, :string, autogenerate: false}
    schema "disclosure_rows" do
      field(:title, :string)
    end
  end

  defmodule Threadline.OperatorSurface.DisclosureStateTest.Router do
    use Threadline.OperatorSurfaceTest.Router

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit",
        adopter_acknowledges_unauthenticated: true,
        coverage_authorize_fn: &__MODULE__.allow/1,
        policy_authorize_fn: &__MODULE__.allow/1,
        schemas: %{"disclosure_rows" => Threadline.OperatorSurface.DisclosureStateTest.Row}
      )
    end

    def allow(_mirror), do: true
  end

  defmodule Threadline.OperatorSurface.DisclosureStateTest.Endpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.DisclosureStateTest.Router
  end

  defmodule Threadline.OperatorSurface.DisclosureStateTest do
    @moduledoc """
    The 30-second coverage poll patches every operator page. Disclosures the
    server can change keep their open state in the LiveView, so the patch leaves
    them as the operator left them.
    """
    use ExUnit.Case, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.DisclosureStateTest.Endpoint

    alias Threadline.OperatorSurface.Live.PolicyRedactionLive
    alias Threadline.OperatorSurface.Live.TimelineLive.{Filters, RecordLookup}

    @lookup ".tl-timeline-record-lookup"
    @more ".tl-timeline-more-filters"
    @row "details.tl-policy__row"
    # The page also lists every table the test database has a trigger on.
    @table "disclosure_rows"

    setup_all do
      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      original = Application.get_env(:threadline, :trigger_capture)

      # A configured table with no trigger is enough to draw one Redaction row.
      Application.put_env(:threadline, :trigger_capture,
        tables: %{"disclosure_rows" => [mask: ["email"]]}
      )

      on_exit(fn ->
        if is_nil(original),
          do: Application.delete_env(:threadline, :trigger_capture),
          else: Application.put_env(:threadline, :trigger_capture, original)
      end)

      {:ok, conn: build_conn()}
    end

    describe "Timeline" do
      for {name, selector} <- [{"Look up a record", @lookup}, {"More filters", @more}] do
        test "#{name} stays open, then closed, across a coverage refresh", %{conn: conn} do
          view = timeline(conn)
          selector = unquote(selector)

          refute open?(view, selector)
          toggle(view, selector)
          assert open?(view, selector)
          refresh(view)
          assert open?(view, selector)

          toggle(view, selector)
          refute open?(view, selector)
          refresh(view)
          refute open?(view, selector)
        end
      end

      test "a lookup error opens the lookup, and closing it holds until the next error",
           %{conn: conn} do
        view = timeline(conn)
        fail = fn -> view |> form("#tl-record-lookup") |> render_submit() end

        fail.()
        assert has_element?(view, "#{@lookup} .tl-alert", "Choose a table")
        assert open?(view, @lookup)

        toggle(view, @lookup)
        refresh(view)
        refute open?(view, @lookup)

        fail.()
        assert open?(view, @lookup)
      end

      test "active advanced filters open More filters, and closing it holds until the filters change",
           %{conn: conn} do
        view = timeline(conn, "?correlation_id=first")
        assert open?(view, @more)

        toggle(view, @more)
        refresh(view)
        refute open?(view, @more)

        # The same filters again are not a change.
        render_patch(view, "/audit/timeline?correlation_id=first")
        refute open?(view, @more)

        render_patch(view, "/audit/timeline?correlation_id=second")
        assert open?(view, @more)

        render_patch(view, "/audit/timeline?table=disclosure_rows")
        refute open?(view, @more)
      end

      # Browser specs match a summary with an anchored expression, which space
      # around the label defeats.
      test "each summary holds its label with no space around it", %{conn: conn} do
        {:ok, _view, html} = live(conn, "/audit/timeline?table=disclosure_rows")

        assert html =~ ">Look up a record</summary>"
        assert html =~ ">More filters</summary>"
      end

      test "a disclosure name the page does not hold changes nothing", %{conn: conn} do
        view = timeline(conn)
        held = assigns(view).disclosures

        render_hook(view, "toggle-disclosure", %{"name" => "made-up"})
        render_hook(view, "toggle-disclosure", %{})

        assert assigns(view).disclosures == held
      end
    end

    describe "Redaction" do
      test "a row stays open, then closed, across a coverage refresh", %{conn: conn} do
        view = redaction(conn)

        refute row_open?(view)
        toggle_row(view)
        assert row_open?(view)
        refresh(view)
        assert row_open?(view)

        toggle_row(view)
        refute row_open?(view)
        refresh(view)
        refute row_open?(view)
      end

      test "only a table listed on the page can be held open", %{conn: conn} do
        view = redaction(conn)

        render_hook(view, "toggle-policy-row", %{"table" => "made_up"})
        render_hook(view, "toggle-policy-row", %{})

        assert MapSet.size(assigns(view).open_rows) == 0
      end

      test "another schema starts with its rows closed", %{conn: conn} do
        view = redaction(conn)
        toggle_row(view)

        render_patch(view, "/audit/policy/redaction?schema=not_a_schema")
        render_patch(view, "/audit/policy/redaction?schema=public")

        refute row_open?(view)
      end

      test "a story can still draw its rows open", %{conn: conn} do
        html =
          render_component(&PolicyRedactionLive.inspection_results/1,
            report: report(conn),
            open_policy_details: true,
            static_preview: true
          )

        assert length(matches(html, "#{@row}[open]")) == length(matches(html, @row))
        assert matches(html, @row) != []
      end
    end

    test "a static preview binds no toggle", %{conn: conn} do
      lookup =
        render_component(&RecordLookup.lookup/1,
          tables: ["tickets"],
          lookup: %{table: "", record_id: "", error: nil},
          static_preview: true
        )

      editable =
        render_component(&RecordLookup.lookup/1,
          tables: ["tickets"],
          lookup: %{table: "", record_id: "", error: nil},
          editable_preview: true
        )

      form =
        render_component(&Filters.filter_form/1,
          filters_raw: %{},
          audited_tables: ["tickets"],
          timeline_path: "/audit/timeline",
          static_preview: true
        )

      rows =
        render_component(&PolicyRedactionLive.inspection_results/1,
          report: report(conn),
          static_preview: true
        )

      for html <- [lookup, editable, form, rows] do
        assert matches(html, "summary") != []
        assert matches(html, "summary[phx-click]") == []
        assert matches(html, "details[data-tl-toggle]") == []
      end
    end

    # The report in the shape the page draws it.
    defp report(conn), do: assigns(redaction(conn)).report

    defp timeline(conn, query \\ "?table=disclosure_rows") do
      {:ok, view, _html} = live(conn, "/audit/timeline" <> query)
      view
    end

    defp redaction(conn) do
      {:ok, view, _html} = live(conn, "/audit/policy/redaction?schema=public")
      view
    end

    # A summary only asks its <details> to send the toggle, and LiveViewTest can't
    # follow that step. Check the two are wired together, then send what the
    # element holds.
    defp toggle(view, selector, text \\ nil) do
      details = attributes(view, selector, text)
      summary = attributes(view, "#{selector} > summary", text)

      assert [["exec", %{"attr" => "data-tl-toggle", "to" => to}]] =
               Jason.decode!(summary["phx-click"])

      assert to == "#" <> details["id"]

      assert [["push", %{"event" => event, "value" => value}]] =
               Jason.decode!(details["data-tl-toggle"])

      render_click(view, event, value)
    end

    defp attributes(view, selector, text) do
      html = view |> element(selector, text) |> render()
      [attributes | _] = html |> LazyHTML.from_fragment() |> LazyHTML.attributes()
      Map.new(attributes)
    end

    defp open?(view, selector), do: has_element?(view, "#{selector}[open]")

    defp toggle_row(view), do: toggle(view, @row, @table)

    defp row_open?(view), do: has_element?(view, "#{@row}[open]", @table)

    # One coverage poll. The check that the snapshot moved keeps a mount with no
    # poll from passing.
    defp refresh(view) do
      checked_at = assigns(view).threadline_coverage.last_checked_at
      send(view.pid, :threadline_refresh_coverage)
      render(view)
      assert assigns(view).threadline_coverage.last_checked_at != checked_at
    end

    defp assigns(view), do: :sys.get_state(view.pid).socket.assigns

    defp matches(html, selector) do
      html |> LazyHTML.from_fragment() |> LazyHTML.query(selector) |> LazyHTML.attributes()
    end
  end
end
