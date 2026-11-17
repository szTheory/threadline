defmodule ThreadlinePhoenixWeb.Storybook.Operations.CoverageReadinessStory do
  use PhoenixStorybook.Story, :page
  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.CoverageLive.Components
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    """
    Static production Coverage verdict for route.coverage / job.operator-coverage-readiness.
    It shows fixture.coverage-readiness-ordinary for a coverage-capable admin reviewing
    selected-schema readiness in the tracked-ready state. This supplied fixture is
    illustrative and is not evidence that the host is ready. Schema selection, refresh,
    authorization, route/query changes, database reads and remediation remain owned by
    the mounted Coverage route.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :coverage, Fixtures.operations_coverage_readiness())

    ~H"""
    <.threadline_preview theme="dark">
      <.preview_section title="Static Coverage readiness" description="Illustrative fixture only. The mounted Coverage route owns real schema selection, authorization, database reads, refresh, routing, queries and remediation.">
        <section aria-label="Static Coverage readiness example">
          <h2>Coverage-capable admin — selected-schema readiness</h2>
          <p>route.coverage · job.operator-coverage-readiness</p>
          <p>Fixture: <%= @coverage.fixture_id %> · Represented state: <%= @coverage.represented_state %></p>
          <p>This supplied static fixture is not evidence that the reviewed host is ready.</p>
          <Components.coverage_verdict snapshot={@coverage.snapshot} schema={@coverage.schema} />
          <p>The suggested verification command and refresh guidance above are prose only. Real selection, reads, refresh and remediation stay with the mounted Coverage route.</p>
        </section>
      </.preview_section>
    </.threadline_preview>
    """
  end
end
