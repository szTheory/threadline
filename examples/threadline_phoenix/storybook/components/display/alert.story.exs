defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.AlertStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.Live.TimelineLive.Helpers
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    nil
  end

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Alert component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These examples use the production `Threadline.OperatorSurface.UI.Display.alert/1`.
        Errors use `role=alert`; informational, warning, and success messages use `role=status`.
        Color is a secondary cue.
        Examples are fixed fixtures and do not report a live request or database result.
        """)
    }
  end

  def function, do: &UI.Display.alert/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" surface="transparent" class="tl-storybook-alert">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    [
      %Variation{
        id: :info,
        description: "Large export",
        attributes: %{variant: "info"},
        slots: ["Large export — will stream in chunks."]
      },
      %Variation{
        id: :warning,
        description: "Export limit reached",
        attributes: %{variant: "warning"},
        slots: [
          "Truncated to first 10,000 rows. Use <code>mix threadline.export --max-rows N</code> for the full window."
        ]
      },
      %Variation{
        id: :success,
        description: "Export queued",
        attributes: %{variant: "success"},
        slots: ["Export queued. You can follow its status here."]
      },
      %Variation{
        id: :error,
        description: "Export history unavailable",
        attributes: %{variant: "error"},
        slots: [
          "Export history could not be loaded. Your saved jobs are unchanged; try refreshing this page."
        ]
      },
      %Variation{
        id: :long_text,
        description: "Unaudited table with a long name",
        attributes: %{variant: "info"},
        slots: [
          Helpers.unknown_table_message("東京_support_ticket_delivery_attempts_archive", [
            "ticket_replies",
            "tickets"
          ])
        ]
      }
    ]
  end
end
