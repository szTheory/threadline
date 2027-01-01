defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.InlineCopyStory do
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
      header: MarkdownRenderer.markdown_to_html("Inline Copy component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        `Threadline.OperatorSurface.UI.Display.inline_copy/1` makes its own content the copy
        control. With no value it is plain text. Request IDs and text come from
        `Fixtures.replydock_correlation_refs/0` and `Fixtures.sample/1`.
        """)
    }
  end

  def function, do: &UI.Display.inline_copy/1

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
    request_id = Fixtures.replydock_correlation_refs().long
    note = Fixtures.sample("non_ascii")

    [
      %Variation{
        id: :ticket_id,
        description: "Copy a ticket ID",
        attributes: %{value: "4521", label: "Copy ticket ID"},
        slots: ["#4521"]
      },
      %Variation{
        id: :request_id,
        description: "Copy a long request or job ID",
        attributes: %{value: request_id, label: "Copy request or job ID"},
        slots: [request_id]
      },
      %Variation{
        id: :carrier_note,
        description: "Copy a note written in French and Japanese",
        attributes: %{value: note, label: "Copy carrier note"},
        slots: [note]
      },
      %Variation{
        id: :captured_time,
        description: "A short time that copies the exact one",
        attributes: %{
          value: "2026-05-26T14:30:00Z",
          label: "Copy exact captured time",
          hint: "Copy exact captured time"
        },
        slots: ["May 26, 2:30 PM UTC"]
      },
      %Variation{
        id: :no_value,
        description: "Nothing to copy",
        attributes: %{value: "", label: "Copy request or job ID"},
        slots: ["Unknown"]
      }
    ]
  end
end
