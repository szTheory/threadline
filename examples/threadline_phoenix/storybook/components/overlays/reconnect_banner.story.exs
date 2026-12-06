defmodule ThreadlinePhoenixWeb.Storybook.Components.Overlays.ReconnectBannerStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc, do: nil

  def function, do: &UI.Overlay.reconnect_banner/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <div data-phx-main class={@psb_variation_attrs[0][:"data-storybook-lifecycle"]}>
      <.threadline_preview theme_mode="storybook">
        <.psb-variation />
      </.threadline_preview>
    </div>
    """
  end

  def variations do
    [
      %Variation{
        id: :disconnected,
        description: "Connection lost",
        attributes: %{
          :id => "reconnect-banner-story-single-disconnected",
          :"data-storybook-lifecycle" => "phx-error"
        }
      },
      %Variation{
        id: :reconnecting,
        description: "Reconnecting",
        attributes: %{
          :id => "reconnect-banner-story-single-reconnecting",
          :"data-storybook-lifecycle" => "phx-loading"
        }
      }
    ]
  end
end
