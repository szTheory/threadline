defmodule ThreadlinePhoenixWeb.Storybook.Components.Data.CoverageVerdictStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.Live.CoverageLive.Components
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Coverage Verdict component variation"),
      body:
        MarkdownRenderer.markdown_to_html("""
        This variation renders the shared production `CoverageLive.Components.coverage_verdict/1`
        using the tracked-ready fixture: 3 covered tables, 0 needing capture, and 1 expected gap.

        Fixture provenance: `fixture.coverage-readiness-ordinary`. The preview does not inspect
        the host database or perform authorization, schema selection, refresh, or remediation.
        The production renderer has no component `id` attribute; PhoenixStorybook provides the
        direct variation anchor.
        """)
    }
  end

  def function, do: &Components.coverage_verdict/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme="dark">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    coverage = Fixtures.operations_coverage_readiness()

    [
      %Variation{
        id: :tracked_ready,
        description: "Tracked-ready Coverage verdict with explicit table counts.",
        note: "The supplied fixture represents 3 covered, 0 needing capture, and 1 expected gap.",
        attributes: %{snapshot: coverage.snapshot, schema: coverage.schema}
      }
    ]
  end
end
