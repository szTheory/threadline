defmodule ThreadlinePhoenixWeb.Storybook.Components.Data.LoadingStateStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Loading State component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `UI.Data.loading_state/1` with its status role,
        busy state and spinner.

        Fixture provenance: the ordinary production default and `Fixtures.sample("long_string")`.
        These static previews do not start or measure a request.
        """)
    }
  end

  def function, do: &UI.Data.loading_state/1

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
    [
      %Variation{
        id: :ordinary,
        description: "Ordinary loading state with production default copy.",
        note: "The default message retains role=status and aria-busy=true.",
        attributes: %{id: "loading-state-story-single-ordinary"}
      },
      %Variation{
        id: :long_label,
        description: "Long loading context remains readable while work is pending.",
        note: "Uses the shared long_string sample without implying a live request.",
        attributes: %{id: "loading-state-story-single-long-label"},
        slots: ["Loading audit changes for #{Fixtures.sample("long_string")}"]
      }
    ]
  end
end
