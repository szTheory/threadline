if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.Health.VerdictAgreementTest.Auth do
    def authorize(_), do: true
  end

  defmodule Threadline.Health.VerdictAgreementTest.Router do
    use Threadline.OperatorSurfaceTest.Router

    alias Threadline.Health.VerdictAgreementTest.Auth

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit",
        adopter_acknowledges_unauthenticated: true,
        coverage_authorize_fn: &Auth.authorize/1
      )
    end
  end

  defmodule Threadline.Health.VerdictAgreementTest.Endpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.Health.VerdictAgreementTest.Router
  end

  defmodule Threadline.Health.VerdictAgreementTest do
    @moduledoc """
    One real-PostgreSQL schema, asserted the same way on every surface that
    reports coverage: the shared result, the Coverage page, the header chip and
    `mix threadline.verify_coverage`.
    """

    # async: false: creates schemas, changes application env and runs a Mix task.
    use ExUnit.Case, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.Health.VerdictAgreementTest.Endpoint

    import ExUnit.CaptureIO

    alias Ecto.Adapters.SQL
    alias Mix.Tasks.Threadline.VerifyCoverage
    alias Threadline.Capture.TriggerSQL
    alias Threadline.Health.Verdict

    @repo Threadline.Test.Repo
    @schema "verdict_agreement"

    setup_all do
      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      original_verify_coverage = Application.get_env(:threadline, :verify_coverage)

      drop_schema!()
      query!("CREATE SCHEMA #{@schema}")

      on_exit(fn ->
        drop_schema!()

        case original_verify_coverage do
          nil -> Application.delete_env(:threadline, :verify_coverage)
          value -> Application.put_env(:threadline, :verify_coverage, value)
        end
      end)

      Mix.Task.reenable("threadline.verify_coverage")

      {:ok, conn: build_conn()}
    end

    test "a drifted table is never Covered or Ready on any surface", %{conn: conn} do
      healthy_table!("healthy")
      drifted_table!("drifted")

      {:ok, view, _html} = live(conn, "/audit/coverage?schema=#{@schema}")
      html = render(view)

      assert page_rows(html) == [{"drifted", "Needs a fix"}, {"healthy", "Covered"}]
      assert page_badge(html) == "Not ready"

      drifted_row = row_html(view, "tl-table__row--needs-fix")
      assert drifted_row =~ "drifted"
      assert drifted_row =~ "trigger problem"
      assert drifted_row =~ "Run the coverage check"
      refute drifted_row =~ "Add capture"

      assert header_text(view) == "#{@schema}: Not ready (1 table)"
      assert has_element?(view, ~s([data-testid="coverage-status"].tl-chip--warning))

      {reason, output} = verify_coverage(["drifted", "healthy"])

      assert reason == {:shutdown, 1}
      assert mix_rows(output) == %{"drifted" => "needs_fix", "healthy" => "covered"}

      assert {:ok, verdict} = Verdict.fetch(@repo, @schema)
      assert verdict.status == :not_ready
      assert Verdict.tables(verdict, :needs_fix) == ["drifted"]
      assert Verdict.tables(verdict, :covered) == ["healthy"]
      assert Verdict.count(verdict, :needs_fix) == 1
    end

    defp drop_schema!, do: query!("DROP SCHEMA IF EXISTS #{@schema} CASCADE")

    defp query!(sql), do: SQL.query!(@repo, sql, [])

    defp healthy_table!(table) do
      query!("CREATE TABLE #{@schema}.#{table} (id bigserial PRIMARY KEY)")
      query!(TriggerSQL.create_trigger("#{@schema}.#{table}"))
    end

    # The trigger records the key (a, b); the live primary key then becomes
    # (a, b, c), so every write after that is recorded under the wrong key.
    defp drifted_table!(table) do
      query!(
        "CREATE TABLE #{@schema}.#{table} " <>
          "(a int NOT NULL, b int NOT NULL, c int NOT NULL, PRIMARY KEY (a, b))"
      )

      query!(TriggerSQL.create_trigger("#{@schema}.#{table}"))

      query!(
        "ALTER TABLE #{@schema}.#{table} " <>
          "DROP CONSTRAINT #{table}_pkey, ADD PRIMARY KEY (a, b, c)"
      )
    end

    # `{table, chip text}` in the order the page renders the rows.
    defp page_rows(html) do
      html
      |> LazyHTML.from_fragment()
      |> LazyHTML.query(~s([data-testid="coverage-table"] tbody tr))
      |> Enum.map(fn row ->
        {cell_text(row, "TABLE"), cell_text(row, "STATUS")}
      end)
    end

    defp cell_text(row, label) do
      row
      |> LazyHTML.query(~s(td[data-label="#{label}"]))
      |> LazyHTML.text()
      |> String.trim()
    end

    defp page_badge(html) do
      html
      |> LazyHTML.from_fragment()
      |> LazyHTML.query(".tl-coverage-verdict__status")
      |> LazyHTML.text()
      |> String.trim()
    end

    defp row_html(view, class), do: view |> element("tr.#{class}") |> render()

    defp header_text(view) do
      view
      |> element(~s([data-testid="coverage-status"]))
      |> render()
      |> LazyHTML.from_fragment()
      |> LazyHTML.text()
      |> String.trim()
    end

    # Runs the task in process and returns `{exit reason or :ok, stdout}`.
    defp verify_coverage(expected_tables) do
      Application.put_env(:threadline, :verify_coverage, expected_tables: expected_tables)
      Mix.Task.reenable("threadline.verify_coverage")

      with_io(fn ->
        try do
          VerifyCoverage.run(["--schema=#{@schema}"])
          :ok
        catch
          :exit, reason -> reason
        end
      end)
    end

    # The TABLE/STATUS report rows as a map.
    defp mix_rows(output) do
      ~r/^(\S+)[ ]+(covered|needs_fix|uncovered|expected|missing)$/m
      |> Regex.scan(output, capture: :all_but_first)
      |> Map.new(fn [table, status] -> {table, status} end)
    end
  end
end
