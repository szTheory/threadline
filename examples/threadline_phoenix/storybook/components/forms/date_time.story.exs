defmodule ThreadlinePhoenixWeb.Storybook.Components.Forms.DateTimeStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header:
        MarkdownRenderer.markdown_to_html(
          "Timeline uses UTC. Open the calendar to choose a date and time."
        )
    }
  end

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Choose a date and time for Timeline."),
      body:
        MarkdownRenderer.markdown_to_html("""
        These examples use the May 26–28 ReplyDock investigation window. Choose a day,
        switch months or years, and apply a time. Timeline interprets the value as UTC.
        The manual input uses the browser’s date format.
        """)
    }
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
    end_field = %{
      type: "datetime-local",
      name: "filter[to]",
      label: "To",
      min: "2026-05-26T00:00"
    }

    [
      %Variation{
        id: :selected,
        description: "End of the investigation window",
        attributes: Map.put(end_field, :value, "2026-05-28T00:00")
      },
      %Variation{
        id: :open_ended,
        description: "Search with no end time",
        attributes: Map.put(end_field, :value, "")
      },
      %Variation{
        id: :at_minimum,
        description: "End time at the lower limit",
        attributes: Map.put(end_field, :value, "2026-05-26T00:00")
      },
      %Variation{
        id: :before_minimum,
        description: "End time earlier than the start",
        attributes:
          Map.merge(end_field, %{
            value: "2026-05-25T23:45",
            errors: ["Choose an end time on or after the start time."]
          })
      },
      %Variation{
        id: :disabled,
        description: "End time unavailable while reconnecting",
        attributes: Map.merge(end_field, %{value: "2026-05-28T00:00", disabled: true})
      }
    ]
  end
end
