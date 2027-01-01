defmodule ThreadlinePhoenixWeb.Storybook.Sections.CoverageTableStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.CoverageLive
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "See which tables need a fix, which are not covered, which are expected gaps, and which are covered."
  end

  def render(assigns) do
    states = [
      {"needs_fix", "Needs a fix, not covered and expected gap", "ordinary", ordinary_rows(), []},
      scene_state("covered", "Covered, with a partitioned table", "recorded", :all_recorded),
      scene_state("warning", "Covered with a warning", "warned", :with_warning),
      scene_state(
        "partitioned",
        "A partitioned table that isn't recorded",
        "partitioned",
        :partitioned_not_recorded
      ),
      scene_state(
        "partition_fault",
        "A partition that needs a fix",
        "partition-fault",
        :partition_needs_fix
      ),
      long_names_state()
    ]

    assigns = assign(assigns, :states, states)

    ~H"""
    <div class="psb-user-flow psb-section-states">
      <section :for={{id, title, prefix, snapshot, open_fixes} <- @states} id={id} class="psb-user-flow__step">
        <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href={"#" <> id}>{title}</a></h2>
        <.threadline_preview theme_mode="storybook" inset>
          <CoverageLive.coverage_table
            id_prefix={"coverage-section-" <> prefix}
            coverage_for_schema={snapshot}
            schema_param="public"
            base_path="/audit"
            open_fixes={open_fixes}
            static_preview
          />
        </.threadline_preview>
      </section>
    </div>
    """
  end

  defp scene_state(id, title, prefix, scene),
    do: {id, title, prefix, Fixtures.coverage_screen(scene).snapshot, []}

  # The Coverage screen opens both fixes, so the commands carry the long names too.
  defp long_names_state do
    scene = Fixtures.coverage_screen(:long_names)

    {"long_names", "Long table names", "long-names", scene.snapshot, scene.open_fixes}
  end

  defp ordinary_rows do
    Fixtures.operations_coverage_disabled_trigger(
      [
        {:covered, "tickets"},
        {:covered, "ticket_attachments"},
        {:uncovered, "ticket_replies"},
        {:expected_uncovered, "schema_migrations"}
      ],
      "ticket_attachments"
    )
  end
end
