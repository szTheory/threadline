defmodule ThreadlinePhoenixWeb.Storybook.Components.Forms.SelectStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{header: MarkdownRenderer.markdown_to_html("Choose one option from a fixed list.")}
  end

  def function, do: &UI.Form.field/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" surface="transparent">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    table_field = %{
      type: "select",
      label: "Table",
      name: "table",
      options: [
        {"Choose table", ""},
        {"tickets", "tickets"},
        {"ticket_replies", "ticket_replies"}
      ]
    }

    long_table = "conversation_escalation_assignment_history"

    [
      %Variation{
        id: :unselected,
        description: "Ready for a table selection",
        attributes: Map.put(table_field, :value, "")
      },
      %Variation{
        id: :selected,
        description: "A table is selected",
        attributes: Map.put(table_field, :value, "ticket_replies")
      },
      %Variation{
        id: :invalid,
        description: "A selection is required",
        attributes:
          Map.merge(table_field, %{value: "", errors: ["Choose a table to open record history."]})
      },
      %Variation{
        id: :unavailable,
        description: "No tables are configured",
        attributes:
          Map.merge(table_field, %{
            value: "",
            disabled: true,
            options: [{"Choose table", ""}],
            help_text: "No tables are configured for record history."
          })
      },
      %Variation{
        id: :long_option,
        description: "Long table name",
        attributes:
          Map.merge(table_field, %{options: [{long_table, long_table}], value: long_table})
      },
      %Variation{
        id: :disabled,
        description: "Selection stays visible while reconnecting",
        attributes:
          Map.merge(table_field, %{
            value: "ticket_replies",
            disabled: true,
            help_text: "Table selection resumes when the connection returns."
          })
      }
    ]
  end
end
