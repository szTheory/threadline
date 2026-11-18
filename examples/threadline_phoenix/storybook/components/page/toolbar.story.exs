defmodule ThreadlinePhoenixWeb.Storybook.Components.Page.ToolbarStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Toolbar component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render `Threadline.OperatorSurface.UI.Page.toolbar/1` with production
        filter fields and action buttons.

        Fixture provenance: `ThreadlinePhoenixWeb.Storybook.Fixtures.sample("disabled")` and
        `sample("long_string")`. The disabled variation marks both child controls disabled; the
        static toolbar does not submit filters or query host records.
        """)
    }
  end

  def function, do: &UI.Page.toolbar/1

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
    disabled = Fixtures.sample("disabled")
    long_content = Fixtures.sample("long_string")

    [
      %Variation{
        id: :ordinary,
        description: "Toolbar with an ordinary Audit Action filter and apply control.",
        note:
          "The filter value and action label are fixed sample content; neither control submits a host query.",
        attributes: %{disabled: false},
        slots: [
          "<Threadline.OperatorSurface.UI.Form.field id=\"toolbar-story-single-ordinary-filter\" name=\"audit_action\" label=\"Audit Action\" value=\"ticket.reopened\" />",
          "<Threadline.OperatorSurface.UI.Actions.button id=\"toolbar-story-single-ordinary-apply\" type=\"button\" variant=\"primary\">Apply filters</Threadline.OperatorSurface.UI.Actions.button>"
        ]
      },
      %Variation{
        id: :disabled,
        description: "Toolbar with its real child form control and action disabled.",
        note:
          "The container and both HTML controls expose the production disabled state; no host request is sent.",
        attributes: %{disabled: disabled.disabled},
        slots: [
          "<Threadline.OperatorSurface.UI.Form.field id=\"toolbar-story-single-disabled-filter\" name=\"audit_action\" label=\"Audit Action\" value=\"ticket.reopened\" help_text=\"#{disabled.reason}\" disabled />",
          "<Threadline.OperatorSurface.UI.Actions.button id=\"toolbar-story-single-disabled-apply\" type=\"button\" variant=\"primary\" disabled>Apply filters</Threadline.OperatorSurface.UI.Actions.button>"
        ]
      },
      %Variation{
        id: :long_content,
        description: "Toolbar whose filter help text uses the existing long audit summary.",
        note:
          "The complete long_string fixture remains visible as field guidance and should wrap on narrow screens.",
        attributes: %{disabled: false},
        slots: [
          "<Threadline.OperatorSurface.UI.Form.field id=\"toolbar-story-single-long-content-filter\" name=\"audit_action\" label=\"Audit Action\" value=\"ticket.reopened\" help_text=\"#{long_content}\" />",
          "<Threadline.OperatorSurface.UI.Actions.button id=\"toolbar-story-single-long-content-apply\" type=\"button\" variant=\"primary\">Apply filters</Threadline.OperatorSurface.UI.Actions.button>"
        ]
      }
    ]
  end
end
