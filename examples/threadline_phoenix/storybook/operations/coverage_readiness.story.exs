defmodule ThreadlinePhoenixWeb.Storybook.Operations.CoverageReadinessStory do
  use PhoenixStorybook.Story, :page
  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.CoverageLive.Components
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    """
    Review audit readiness for `/coverage` (`route.coverage`) / `job.operator-coverage-readiness` with `fixture.coverage-readiness-ordinary`; this is static, not a host DB read.

    The supplied ordinary fixture represents `tracked-ready`: three covered tables in public and one expected gap, `schema_migrations` (database migration history). The mounted `/coverage` route owns schema selection, authorization, database reads, refresh and remediation.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :coverage, Fixtures.operations_coverage_readiness())

    ~H"""
    <.threadline_preview theme="dark">
      <section
        class="tl-storybook-section tl-stack tl-coverage-readiness-story"
        data-threadline-preview-section="true"
        aria-label="Static table audit readiness example"
      >
        <div class="tl-storybook-section__body">
          <Components.coverage_verdict snapshot={@coverage.snapshot} schema={@coverage.schema} />
        </div>
      </section>
    </.threadline_preview>
    """
  end
end
