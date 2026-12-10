defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.FullValueStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc, do: nil
  def function, do: &UI.Display.full_value/1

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
    refs = Fixtures.replydock_correlation_refs()

    [
      %Variation{
        id: :correlation_id,
        description: "Inspect a long request or job ID",
        attributes: %{value: refs.long, label: "request or job ID"}
      },
      %Variation{
        id: :request_context,
        description: "Read the full request context",
        attributes: %{value: Fixtures.sample("non_ascii"), label: "request context"}
      }
    ]
  end
end
