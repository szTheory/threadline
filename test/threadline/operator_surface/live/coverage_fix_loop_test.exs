if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.CoverageFixLoopTest.Auth do
    def authorize(_), do: true
  end

  defmodule Threadline.OperatorSurface.CoverageFixLoopTest.Router do
    use Threadline.OperatorSurfaceTest.Router

    alias Threadline.OperatorSurface.CoverageFixLoopTest.Auth

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit",
        adopter_acknowledges_unauthenticated: true,
        coverage_authorize_fn: &Auth.authorize/1
      )
    end
  end

  defmodule Threadline.OperatorSurface.CoverageFixLoopTest.Endpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.CoverageFixLoopTest.Router
  end

  defmodule Threadline.OperatorSurface.CoverageFixLoopTest do
    @moduledoc """
    An operator reads why a table needs a fix, copies what its row offers, runs
    that text unchanged, selects Check again and reaches a Covered table in a
    Ready schema.
    """

    # async: false: creates schemas, changes application env, and runs a Mix
    # task and the migrations it writes.
    use ExUnit.Case, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.CoverageFixLoopTest.Endpoint

    alias Ecto.Adapters.SQL
    alias Threadline.Capture.TriggerSQL
    alias Threadline.Test.MigrationHarness, as: Harness

    @repo Threadline.Test.Repo
    @schema "coverage_fix_loop"

    setup_all do
      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      previous_shell = Mix.shell()
      Mix.shell(Mix.Shell.Process)

      originals =
        for key <- [:trigger_capture, :health], do: {key, Application.fetch_env(:threadline, key)}

      tmp =
        Path.join(System.tmp_dir!(), "threadline-fix-loop-#{System.unique_integer([:positive])}")

      File.mkdir_p!(tmp)
      query!("DROP SCHEMA IF EXISTS #{@schema} CASCADE")
      query!("CREATE SCHEMA #{@schema}")

      on_exit(fn ->
        Mix.shell(previous_shell)

        Enum.each(originals, fn
          {key, {:ok, value}} -> Application.put_env(:threadline, key, value)
          {key, :error} -> Application.delete_env(:threadline, key)
        end)

        Harness.cleanup!(Harness.migration_files(tmp))
        query!("DROP SCHEMA IF EXISTS #{@schema} CASCADE")
        File.rm_rf!(tmp)
      end)

      {:ok, conn: build_conn(), tmp: tmp}
    end

    describe "capture switched off" do
      test "the copied ENABLE statement, then Check again, gives Covered and Ready",
           %{conn: conn, tmp: tmp} do
        healthy_table!("orders")
        query!("ALTER TABLE #{@schema}.orders DISABLE TRIGGER #{trigger("orders")}")

        view = open!(conn)

        assert chip(view, "orders") == "Needs a fix"

        assert causes(view, "orders") == [
                 "Capture is switched off, so changes aren't recorded. " <>
                   "Changes made while it was off are not in history."
               ]

        statement =
          ~s|ALTER TABLE "#{@schema}"."orders" ENABLE TRIGGER "#{trigger("orders")}";|

        assert copy_values(view, "orders") == [statement]
        assert has_element?(view, ~s|button[aria-label="Copy SQL for #{@schema}.orders"]|)

        apply_copied!(view, "orders", tmp)

        assert_recorded!(view, "orders")
      end
    end

    describe "View activity" do
      test "names the schema for a public table too", %{conn: conn} do
        table = "fix_loop_public_probe"
        query!("DROP TABLE IF EXISTS public.#{table}")
        on_exit(fn -> query!("DROP TABLE IF EXISTS public.#{table}") end)
        query!("CREATE TABLE public.#{table} (id bigserial PRIMARY KEY)")
        query!(TriggerSQL.create_trigger(table))

        {:ok, view, _html} = live(conn, "/audit/coverage?schema=public")

        assert activity_query(view, table) == %{"table_schema" => "public", "table" => table}
      end
    end

    # Runs every value the row offers to copy, in page order, without editing it.
    defp apply_copied!(view, table, tmp) do
      values = copy_values(view, table)
      assert values != [], "#{table} offers nothing to copy"
      Enum.each(values, &run_copied!(&1, tmp))
    end

    defp run_copied!("mix threadline.gen.triggers " <> arguments, tmp) do
      file = Harness.generate!(tmp, String.split(arguments, " "))
      {:ok, _log} = Harness.migrate_up(file)
      Harness.cleanup!([file])
    end

    defp run_copied!(sql, _tmp) do
      for statement <- String.split(sql, "\n"), do: query!(statement)
    end

    defp assert_recorded!(view, table) do
      view |> element("button", "Check again") |> render_click()

      assert chip(view, table) == "Covered"
      assert header_text(view) == "#{@schema}: Ready"
      assert activity_query(view, table) == %{"table_schema" => @schema, "table" => table}
    end

    defp open!(conn, schema \\ @schema) do
      {:ok, view, _html} = live(conn, "/audit/coverage?schema=#{schema}")
      view
    end

    defp row(view, table) do
      found =
        view
        |> render()
        |> LazyHTML.from_fragment()
        |> LazyHTML.query(~s([data-testid="coverage-table"] tbody tr))
        |> Enum.find(&(text(&1, ~s(td[data-label="TABLE"])) == table))

      assert found, "no row for #{table}"
      found
    end

    defp text(node, selector),
      do: node |> LazyHTML.query(selector) |> LazyHTML.text() |> squish()

    defp squish(string), do: string |> String.replace(~r/\s+/, " ") |> String.trim()

    defp chip(view, table), do: view |> row(table) |> text(~s(td[data-label="STATUS"]))

    defp causes(view, table) do
      view
      |> row(table)
      |> LazyHTML.query(".tl-coverage-cause")
      |> Enum.map(&(&1 |> LazyHTML.text() |> squish()))
    end

    defp copy_values(view, table) do
      view
      |> row(table)
      |> LazyHTML.query("[data-tl-copy]")
      |> LazyHTML.attribute("data-tl-copy")
    end

    defp activity_query(view, table) do
      [href] = view |> row(table) |> LazyHTML.query("a") |> LazyHTML.attribute("href")
      href |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()
    end

    defp header_text(view) do
      view
      |> element(~s([data-testid="coverage-status"]))
      |> render()
      |> LazyHTML.from_fragment()
      |> LazyHTML.text()
      |> String.trim()
    end

    defp trigger(table), do: "threadline_audit_#{@schema}_#{table}"

    defp healthy_table!(table) do
      query!("CREATE TABLE #{@schema}.#{table} (id bigserial PRIMARY KEY)")
      query!(TriggerSQL.create_trigger("#{@schema}.#{table}"))
    end

    defp query!(sql), do: SQL.query!(@repo, sql, [])
  end
end
