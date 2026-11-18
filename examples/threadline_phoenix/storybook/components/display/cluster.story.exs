defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.ClusterStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Cluster component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These examples render the production `Threadline.OperatorSurface.UI.Display.cluster/1` with
        its `start`, `between`, and `end` alignment options, plus long content that can wrap.

        The long variation uses deterministic shared fixtures from
        `ThreadlinePhoenixWeb.Storybook.Fixtures`; it does not read host records.
        The previews show static layout behavior; they do not read host records.
        """)
    }
  end

  def function, do: &UI.Display.cluster/1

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
    long_text = Enum.join([Fixtures.sample("long_string"), Fixtures.sample("non_ascii")], " · ")

    [
      %Variation{
        id: :start,
        description: "Cluster items aligned at the start.",
        note:
          "The same compact items keep this preview focused on the production alignment value.",
        attributes: %{justify: "start"},
        slots: ["<span>Audit Transaction</span>", "<span>ticket.reopened</span>"]
      },
      %Variation{
        id: :between,
        description: "Cluster items spaced between the available edges.",
        note:
          "The same compact items keep this preview focused on the production alignment value.",
        attributes: %{justify: "between"},
        slots: ["<span>Audit Transaction</span>", "<span>ticket.reopened</span>"]
      },
      %Variation{
        id: :end,
        description: "Cluster items aligned at the end.",
        note:
          "The same compact items keep this preview focused on the production alignment value.",
        attributes: %{justify: "end"},
        slots: ["<span>Audit Transaction</span>", "<span>ticket.reopened</span>"]
      },
      %Variation{
        id: :wrapping_long_content,
        description: "Long audit text reflows across narrow available widths.",
        note:
          "Combines the existing long_string and non_ascii fixtures so the full meaning stays visible.",
        attributes: %{justify: "between"},
        slots: ["<span>Ticket #4521</span>", "<span>#{long_text}</span>"]
      }
    ]
  end
end
