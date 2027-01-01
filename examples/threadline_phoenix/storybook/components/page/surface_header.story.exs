defmodule ThreadlinePhoenixWeb.Storybook.Components.Page.SurfaceHeaderStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.Components.SurfaceHeader
  alias Threadline.OperatorSurface.Coverage.Snapshot
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  @checked_at ~U[2026-05-27 12:00:00Z]
  @long_schema "replydock_support_conversation_archive"

  def doc do
    nil
  end

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Surface Header component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        `Threadline.OperatorSurface.Components.SurfaceHeader.surface_header/1` draws the top bar
        and the audit navigation on every screen. Coverage results are built with the
        `Threadline.OperatorSurface.Coverage.Snapshot` constructors from fictional ReplyDock
        table names. The navigation lists only the areas the account may open. These previews do
        not navigate or save a display choice.
        """)
    }
  end

  def function, do: &SurfaceHeader.surface_header/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" class="psb-shell-frame">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    ready = snapshot(covered: ~w(memberships tickets users))

    coverage_results() ++ navigation_shapes(ready) ++ display_choices(ready)
  end

  defp coverage_results do
    [
      result(:not_checked, "Coverage not checked yet", Snapshot.empty()),
      result(
        :couldnt_check,
        "Coverage could not be checked",
        Snapshot.failed(nil, "public", "connection closed")
      ),
      result(:no_tables, "A schema with no tables", snapshot([])),
      result(:ready, "Every table is ready", snapshot(covered: ~w(memberships tickets users))),
      result(
        :one_table_not_ready,
        "One table is not ready",
        snapshot(covered: ~w(memberships tickets), uncovered: ~w(users))
      ),
      result(
        :several_tables_not_ready,
        "Several tables are not ready",
        snapshot(covered: ~w(tickets), uncovered: ~w(memberships ticket_replies users))
      ),
      result(
        :long_schema_name,
        "A long schema name, shortened on a narrow screen",
        snapshot([uncovered: ~w(conversations)], @long_schema),
        %{coverage_schema: @long_schema}
      )
    ]
  end

  defp navigation_shapes(ready) do
    [
      header(:every_area, "Every area permitted", ready, every_area()),
      header(:timeline_only, "Timeline only", ready, %{}),
      header(:read_only_support, "Read-only support access", ready, %{
        scoped: true,
        scope: %{access: :support_read_only}
      }),
      header(:scoped_access, "Access limited by the host application", ready, %{
        scoped: true,
        scope: %{access: :organization}
      }),
      header(
        :display_choices_off,
        "Display choices turned off",
        ready,
        Map.put(every_area(), :display_preferences_enabled, false)
      )
    ]
  end

  # Each pair of rows has one choice selected in each; the other row keeps its
  # default.
  defp display_choices(ready) do
    [
      header(:system_theme, "System theme selected", ready, %{theme: "system"}),
      header(:light_theme, "Light theme selected", ready, %{theme: "light"}),
      header(:dark_theme, "Dark theme selected", ready, %{theme: "dark"}),
      header(:local_time, "Local time selected", ready, %{time: "local"}),
      header(:utc_time, "UTC selected", ready, %{time: "utc"})
    ]
  end

  defp every_area do
    %{
      current: :coverage,
      coverage_enabled: true,
      policy_enabled: true,
      evidence_enabled: true,
      exports_enabled: true
    }
  end

  defp result(id, description, coverage, extra \\ %{}),
    do: header(id, description, coverage, Map.put(extra, :coverage_enabled, true))

  # Every preview is inert and has its own ids.
  defp header(id, description, coverage, extra) do
    attributes = %{
      base_path: "/audit",
      coverage: coverage,
      static_preview: true,
      id_prefix: "surface-header-" <> String.replace(to_string(id), "_", "-")
    }

    %Variation{id: id, description: description, attributes: Map.merge(attributes, extra)}
  end

  defp snapshot(tables, schema \\ "public") do
    entries = for {status, names} <- tables, name <- names, do: {status, name}

    Snapshot.from_coverage(entries, schema: schema, last_checked_at: @checked_at)
  end
end
