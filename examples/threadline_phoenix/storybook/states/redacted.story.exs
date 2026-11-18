defmodule ThreadlinePhoenixWeb.Storybook.States.RedactedStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Redacted semantic state"),
      body:
        MarkdownRenderer.markdown_to_html("""
        This story renders `UI.Data.data_state/1` with `reason: :redacted`. The production
        message distinguishes a withheld value from missing permission and pruned data.

        Fixture provenance: fixed redaction copy in the shared production renderer. This static
        example does not read a value or make a redaction-policy decision.
        """)
    }
  end

  def function, do: &UI.Data.data_state/1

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
    [
      %Variation{
        id: :redacted,
        description: "A value exists but is withheld under policy.",
        note: "Production copy explains the distinction; no value or policy is inspected here.",
        attributes: %{id: "redacted-story-single-redacted", reason: :redacted}
      }
    ]
  end
end
