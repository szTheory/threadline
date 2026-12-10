defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.ClusterStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    nil
  end

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Cluster component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        Cluster aligns related actions in a row and wraps them when space runs out.
        """)
    }
  end

  def function, do: &UI.Display.cluster/1

  def aliases, do: [Threadline.OperatorSurface.UI]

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
    evidence_actions = [
      ~S'<UI.Actions.button compact icon={:arrow_left}>Back to latest for Ticket #4521</UI.Actions.button>',
      ~S'<UI.Actions.button compact icon={:arrow_right}>Carry to Exports</UI.Actions.button>'
    ]

    [
      %Variation{
        id: :start,
        description: "Evidence history actions",
        attributes: %{justify: "start"},
        slots: evidence_actions
      },
      %Variation{
        id: :end,
        description: "Filter drawer actions",
        attributes: %{justify: "end"},
        slots: [
          "<UI.Actions.button>Cancel</UI.Actions.button>",
          ~s'<UI.Actions.button variant="primary">Apply filters</UI.Actions.button>'
        ]
      }
    ]
  end
end
