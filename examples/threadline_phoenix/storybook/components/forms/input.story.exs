defmodule ThreadlinePhoenixWeb.Storybook.Components.Forms.InputStory do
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
      header: MarkdownRenderer.markdown_to_html("Text input component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        Timeline uses text inputs for a Request or job ID, a saved search name, or a table name.
        Each preview shows a separate text field, with its label and any inline validation.
        Checkbox, Select, Textarea, and Date and time have their own stories.
        """)
    }
  end

  def function, do: &UI.Form.field/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" surface="transparent" class="tl-storybook-field-message">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    correlation = %{name: "filter[correlation_id]", label: "Request or job ID", maxlength: 256}
    refs = Fixtures.replydock_correlation_refs()

    [
      %Variation{
        id: :text,
        description: "Search for changes from a ReplyDock request",
        attributes: Map.put(correlation, :value, refs.ordinary)
      },
      %Variation{
        id: :empty,
        description: "Start with an empty search",
        attributes: Map.put(correlation, :placeholder, "Request, job, or integration ID")
      },
      %Variation{
        id: :invalid,
        description: "A saved search needs a name",
        attributes: %{
          name: "name",
          label: "Saved search name",
          required: true,
          errors: ["Enter a name for this saved search."]
        }
      },
      %Variation{
        id: :long_value,
        description: "A long request ID in a single-line input",
        attributes: Map.put(correlation, :value, refs.long)
      },
      %Variation{
        id: :disabled,
        description: "Request or job ID unavailable while reconnecting",
        attributes: Map.merge(correlation, %{value: refs.ordinary, disabled: true})
      },
      %Variation{
        id: :suggestions,
        description: "Type a table name or choose an audited table",
        attributes: %{
          name: "filter[table]",
          label: "Table",
          placeholder: "Find a table",
          value: "ticket_replies",
          list: "input-story-audited-tables"
        },
        template: suggestions_template()
      }
    ]
  end

  defp suggestions_template do
    options =
      Fixtures.acme_4521_transaction().changes
      |> Enum.map(& &1.table)
      |> Enum.uniq()
      |> Enum.map_join("\n", &~s(<option value="#{&1}"></option>))

    """
    <.threadline_preview theme_mode="storybook" surface="transparent" class="tl-storybook-field-message">
      <.psb-variation />
      <datalist id="input-story-audited-tables">#{options}</datalist>
    </.threadline_preview>
    """
  end
end
