defmodule ThreadlinePhoenixWeb.Storybook.Components.Forms.ErrorStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Error component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `UI.Form.error/1` message with its error icon.
        The static messages do not represent a host validation request.

        Fixture provenance: ordinary text uses
        `Fixtures.component_assigns("forms").error`; the long state uses
        `Fixtures.sample("long_string")`.
        """)
    }
  end

  def function, do: &UI.Form.error/1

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
    forms = Fixtures.component_assigns("forms")

    [
      %Variation{
        id: :ordinary,
        description: "Ordinary validation message for a retention policy.",
        note: "Uses the shared form error fixture; no validation request is submitted.",
        slots: [forms.error]
      },
      %Variation{
        id: :long_error,
        description: "Long audit context rendered as an error message.",
        note: "Uses the shared long_string sample to inspect narrow wrapping.",
        slots: [Fixtures.sample("long_string")]
      }
    ]
  end
end
