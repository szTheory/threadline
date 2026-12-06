defmodule ThreadlinePhoenixWeb.Storybook.Components.Overlays.DropdownStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc, do: nil
  def function, do: &UI.Overlay.dropdown/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" class="tl-storybook-anchored">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    [
      %Variation{
        id: :closed,
        description: "Menu opens with unavailable export formats",
        attributes: %{id: "dropdown-story-single-closed"},
        slots: [
          "<:trigger>Export actions</:trigger>",
          """
          <span role="menuitem" aria-disabled="true" tabindex="-1">Download CSV</span>
          <span role="menuitem" aria-disabled="true" tabindex="-1">Download NDJSON</span>
          """
        ]
      },
      %Variation{
        id: :open_preview,
        description: "Export formats",
        attributes: %{id: "dropdown-story-single-open-preview"},
        slots: [
          "<:trigger>Export</:trigger>",
          """
          <button type="button" role="menuitem" tabindex="-1" phx-click={Phoenix.LiveView.JS.exec("data-tl-close", to: "#dropdown-story-single-open-preview-menu")}>Download CSV</button>
          <button type="button" role="menuitem" tabindex="-1" phx-click={Phoenix.LiveView.JS.exec("data-tl-close", to: "#dropdown-story-single-open-preview-menu")}>Download NDJSON</button>
          """
        ]
      },
      %Variation{
        id: :long_content,
        description: "Long menu label",
        attributes: %{id: "dropdown-story-single-long-content"},
        slots: [
          "<:trigger>Export actions</:trigger>",
          """
          <button type="button" role="menuitem" tabindex="-1" phx-click={Phoenix.LiveView.JS.exec("data-tl-close", to: "#dropdown-story-single-long-content-menu")}>Reopen the Timeline search used for this export</button>
          """
        ]
      },
      %Variation{
        id: :disabled,
        description: "Export actions paused while reconnecting",
        attributes: %{id: "dropdown-story-single-disabled", disabled: true},
        slots: [
          "<:trigger>Export actions</:trigger>",
          """
          <span role="menuitem" aria-disabled="true" tabindex="-1">Download CSV</span>
          <span role="menuitem" aria-disabled="true" tabindex="-1">Download NDJSON</span>
          """
        ]
      }
    ]
  end
end
