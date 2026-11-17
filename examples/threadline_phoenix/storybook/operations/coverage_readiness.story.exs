defmodule ThreadlinePhoenixWeb.Storybook.Operations.CoverageReadinessStory do
  use PhoenixStorybook.Story, :page
  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.CoverageLive.Components
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    """
    Static production verdict for the public table audit-readiness page.
    The ordinary fixture includes a migration-history gap and does not describe
    the host database. The mounted Coverage route owns schema selection, refresh,
    authorization, database reads and remediation.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :coverage, Fixtures.operations_coverage_readiness())

    ~H"""
    <.threadline_preview theme="dark">
      <.preview_section title="Static table audit readiness" description="An example of which public tables are recorded. This static fixture does not describe the host app's database.">
        <section class="tl-coverage-readiness-story" aria-label="Static table audit readiness example">
          <h2>Audit readiness for public tables</h2>
          <p>See which tables record changes and what needs attention.</p>
          <p class="tl-meta" role="group" aria-label="Route and job references">
            <span>Route </span><code>route.coverage</code><span> · Job </span><code>job.operator-coverage-readiness</code>
          </p>
          <p class="tl-meta" role="group" aria-label="Example fixture and state">
            <span>Fixture: </span><code><%= @coverage.fixture_id %></code><span> · Represented state: </span><code><%= @coverage.represented_state %></code>
          </p>
          <p>This supplied static fixture is not evidence that the reviewed host is ready.</p>
          <Components.coverage_verdict snapshot={@coverage.snapshot} schema={@coverage.schema} />
          <p>The one expected gap here is <code>schema_migrations</code>, the table that records database migration history.</p>
          <p>The suggested verification command and refresh guidance above are prose only. Real selection, reads, refresh and remediation stay with the mounted Coverage route.</p>
        </section>
      </.preview_section>
    </.threadline_preview>
    """
  end
end
