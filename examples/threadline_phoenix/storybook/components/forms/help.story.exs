defmodule ThreadlinePhoenixWeb.Storybook.Components.Forms.HelpStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc, do: nil

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Help component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        Use help text below an input to tell a support person what to enter or how the field works.
        Both Timeline fields connect to the help text through `aria-describedby`.
        """)
    }
  end

  def function, do: &UI.Form.help/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    help_template(
      :ordinary,
      "Request or job ID",
      "correlation_id",
      "text",
      Fixtures.replydock_correlation_refs().ordinary
    )
  end

  def variations do
    [
      %Variation{
        id: :ordinary,
        description: "Where to find a Request or job ID",
        slots: ["Use the ID from the request, job, or integration you want to trace."]
      },
      %Variation{
        id: :date_window,
        description: "Which time zone the end time uses",
        slots: ["Times are in UTC. Choose an end time on or after the start time."],
        template: help_template("date-window", "To", "to", "datetime-local", "2026-05-28T00:00")
      }
    ]
  end

  defp help_template(variation, label, name, type, value) do
    input_id = "storybook-help-target-#{variation}"
    help_id = "help-story-single-#{variation}"

    """
    <.threadline_preview theme_mode="storybook" surface="transparent" class="tl-storybook-field-message">
      <div class="tl-field">
        <label class="tl-label" for="#{input_id}">#{label}</label>
        <input id="#{input_id}" name="filter[#{name}]" type="#{type}" value="#{value}" aria-describedby="#{help_id}" class="tl-control" />
        <.psb-variation />
      </div>
    </.threadline_preview>
    """
  end
end
