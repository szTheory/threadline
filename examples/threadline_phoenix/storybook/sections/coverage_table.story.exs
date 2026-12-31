defmodule ThreadlinePhoenixWeb.Storybook.Sections.CoverageTableStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.CoverageLive
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "See which tables need a fix, which are not covered, which are expected gaps, and which are covered."
  end

  def render(assigns) do
    assigns =
      assign(assigns,
        ordinary: ordinary_rows(),
        recorded: Fixtures.coverage_screen(:all_recorded).snapshot,
        warned: Fixtures.coverage_screen(:with_warning).snapshot,
        partitioned: Fixtures.coverage_screen(:partitioned_not_recorded).snapshot,
        partition_fault: Fixtures.coverage_screen(:partition_needs_fix).snapshot
      )

    ~H"""
    <.threadline_preview theme_mode="storybook" inset>
      <h3 class="tl-section__title">Needs a fix, not covered and expected gap</h3>
      <CoverageLive.coverage_table
        id_prefix="coverage-section-ordinary"
        coverage_for_schema={@ordinary}
        schema_param="public"
        base_path="/audit"
        static_preview
      />
      <h3 class="tl-section__title">Covered, with a partitioned table</h3>
      <CoverageLive.coverage_table
        id_prefix="coverage-section-recorded"
        coverage_for_schema={@recorded}
        schema_param="public"
        base_path="/audit"
        static_preview
      />
      <h3 class="tl-section__title">Covered with a warning</h3>
      <CoverageLive.coverage_table
        id_prefix="coverage-section-warned"
        coverage_for_schema={@warned}
        schema_param="public"
        base_path="/audit"
        static_preview
      />
      <h3 class="tl-section__title">A partitioned table that isn't recorded</h3>
      <CoverageLive.coverage_table
        id_prefix="coverage-section-partitioned"
        coverage_for_schema={@partitioned}
        schema_param="public"
        base_path="/audit"
        static_preview
      />
      <h3 class="tl-section__title">A partition that needs a fix</h3>
      <CoverageLive.coverage_table
        id_prefix="coverage-section-partition-fault"
        coverage_for_schema={@partition_fault}
        schema_param="public"
        base_path="/audit"
        static_preview
      />
    </.threadline_preview>
    """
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
