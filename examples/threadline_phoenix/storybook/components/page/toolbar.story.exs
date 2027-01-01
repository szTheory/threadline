defmodule ThreadlinePhoenixWeb.Storybook.Components.Page.ToolbarStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    nil
  end

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Toolbar component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        Group fields with the actions that apply to them. Keep field help visible when a control is unavailable.
        """)
    }
  end

  def function, do: &UI.Page.toolbar/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" surface="transparent" class="tl-storybook-layout-row">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    disabled = Fixtures.sample("disabled")

    [
      %Variation{
        id: :ordinary,
        description: "Filter by audit action",
        attributes: %{disabled: false},
        slots: [
          "<Threadline.OperatorSurface.UI.Form.field id=\"toolbar-story-single-ordinary-filter\" name=\"audit_action\" label=\"Audit Action\" value=\"ticket.reopened\" />",
          ~s'<:actions><Threadline.OperatorSurface.UI.Actions.button id="toolbar-story-single-ordinary-apply" variant="primary">Apply filters</Threadline.OperatorSurface.UI.Actions.button></:actions>'
        ]
      },
      %Variation{
        id: :disabled,
        description: "Filters unavailable while reconnecting",
        attributes: %{disabled: disabled.disabled},
        slots: [
          "<Threadline.OperatorSurface.UI.Form.field id=\"toolbar-story-single-disabled-filter\" name=\"audit_action\" label=\"Audit Action\" value=\"ticket.reopened\" help_text=\"#{disabled.reason}\" disabled />",
          ~s'<:actions><Threadline.OperatorSurface.UI.Actions.button id="toolbar-story-single-disabled-apply" variant="primary" disabled>Apply filters</Threadline.OperatorSurface.UI.Actions.button></:actions>'
        ]
      },
      %Variation{
        id: :long_content,
        description: "Audit action filter on a narrow screen",
        attributes: %{disabled: false, class: "tl-storybook-layout-row--narrow"},
        slots: [
          ~s'<Threadline.OperatorSurface.UI.Form.field id="toolbar-story-single-long-content-filter" name="audit_action" label="Audit Action" value="ticket.reopened" help_text="Use the full dot-separated action name." />',
          ~s'<:actions><Threadline.OperatorSurface.UI.Actions.button id="toolbar-story-single-long-content-apply" variant="primary">Apply filters</Threadline.OperatorSurface.UI.Actions.button></:actions>'
        ]
      },
      %Variation{
        id: :no_actions,
        description: "A filter field with no buttons",
        attributes: %{disabled: false},
        slots: [
          "<Threadline.OperatorSurface.UI.Form.field id=\"toolbar-story-single-no-actions-filter\" name=\"audit_action\" label=\"Audit Action\" value=\"ticket.reopened\" />"
        ]
      }
    ]
  end
end
