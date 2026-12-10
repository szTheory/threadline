defmodule ThreadlinePhoenixWeb.Storybook.Components.Actions.DisclosureButtonStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias Phoenix.LiveView.JS
  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{header: MarkdownRenderer.markdown_to_html("Reveal related controls when you need them.")}
  end

  def function, do: &UI.Actions.disclosure_button/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" surface="transparent">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    [
      inline_variation(:collapsed, "More filters collapsed", false),
      inline_variation(:expanded, "More filters expanded", true),
      %Variation{
        id: :dialog,
        description: "Opens the Timeline filter dialog",
        attributes: %{icon: :funnel, dialog: true},
        slots: ["More filters"]
      },
      %Variation{
        id: :disabled,
        description: "More filters unavailable",
        attributes: %{icon: :funnel, disabled: true},
        slots: ["More filters"]
      },
      inline_variation(:narrow, "More filters in a narrow space", false,
        class: "psb-button-narrow-example"
      )
    ]
  end

  defp inline_variation(id, description, expanded, options \\ []) do
    panel_id = "disclosure-example-#{id}-panel"

    toggle =
      JS.toggle_attribute({"aria-expanded", "true", "false"})
      |> JS.toggle_attribute({"hidden", ""}, to: "##{panel_id}")

    attrs = %{"phx-click": toggle, controls: panel_id, expanded: expanded}

    %Variation{
      id: id,
      description: description,
      attributes: Map.merge(attrs, Map.new(options)),
      slots: ["More filters"],
      template: """
      <.threadline_preview theme_mode="storybook" surface="transparent">
        <div class="tl-stack">
          <.psb-variation />
          <div id="#{panel_id}" #{unless expanded, do: "hidden"}>
            Schema, actor kind, and actor ID
          </div>
        </div>
      </.threadline_preview>
      """
    }
  end
end
