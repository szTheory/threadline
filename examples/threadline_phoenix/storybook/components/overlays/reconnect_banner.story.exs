defmodule ThreadlinePhoenixWeb.Storybook.Components.Overlays.ReconnectBannerStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Reconnect Banner component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `UI.Overlay.reconnect_banner/1` under the real
        Threadline lifecycle CSS selectors for disconnected and reconnecting states.

        The enclosing `data-phx-main` classes are static selector samples only. They do not
        represent a LiveView socket state, mounted host connection, or disabled host action.
        """)
    }
  end

  def function, do: &UI.Overlay.reconnect_banner/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <div data-phx-main class={@psb_variation_attrs[0][:"data-storybook-lifecycle"]}>
      <.threadline_preview theme="dark">
        <.psb-variation />
      </.threadline_preview>
    </div>
    """
  end

  def variations do
    [
      %Variation{
        id: :disconnected,
        description: "Connection-lost message while read-only data may be stale.",
        note: "The phx-error class selects production CSS only; no connection is interrupted.",
        attributes: %{
          :id => "reconnect-banner-story-single-disconnected",
          :"data-storybook-lifecycle" => "phx-error"
        }
      },
      %Variation{
        id: :reconnecting,
        description: "Reconnecting message while actions remain paused.",
        note:
          "The phx-loading class selects production CSS only; no socket reconnect is simulated.",
        attributes: %{
          :id => "reconnect-banner-story-single-reconnecting",
          :"data-storybook-lifecycle" => "phx-loading"
        }
      }
    ]
  end
end
