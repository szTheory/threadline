defmodule ThreadlinePhoenixWeb.Storybook.Components.Actions.ButtonStory do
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
      header: MarkdownRenderer.markdown_to_html("Button component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `Threadline.OperatorSurface.UI.Actions.button/1`
        function with deterministic examples. Fixture provenance is
        `ThreadlinePhoenixWeb.Storybook.Fixtures`.

        Static buttons are unbound previews. Host authorization, submissions, route transitions,
        and mutations remain owned by mounted application screens.
        """)
    }
  end

  def function, do: &UI.Actions.button/1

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
    button = Fixtures.component_assigns("primitives").button

    [
      %Variation{
        id: :primary,
        description: "Primary action",
        attributes: %{variant: "primary"},
        slots: ["Apply"]
      },
      %Variation{
        id: :primary_with_icon,
        description: "Primary action with an icon",
        attributes: %{variant: "primary", icon: :search},
        slots: ["Apply filters"]
      },
      %Variation{
        id: :secondary,
        description: "Secondary action",
        attributes: %{variant: "secondary"},
        slots: ["Use public schema"]
      },
      %Variation{
        id: :retry_row_history,
        description: "Secondary action with an icon",
        attributes: %{variant: "secondary", icon: :refresh},
        slots: ["Retry row history"]
      },
      %Variation{
        id: :ghost,
        description: "Ghost action",
        attributes: %{variant: "ghost"},
        slots: ["Cancel"]
      },
      %Variation{
        id: :ghost_with_icon,
        description: "Ghost action with an icon",
        attributes: %{variant: "ghost", icon: :search},
        slots: ["View activity"]
      },
      %Variation{
        id: :danger,
        description: "Destructive action",
        attributes: %{variant: "danger"},
        slots: ["Permanently delete"]
      },
      %Variation{
        id: :disabled,
        description: "Export history refresh unavailable",
        attributes: %{variant: "secondary", disabled: true},
        slots: [button.disabled_label]
      },
      %Variation{
        id: :icon_only,
        description: "Refresh with an icon alone",
        attributes: %{variant: "icon", "aria-label": button.disabled_label},
        slots: [
          ~s|<Threadline.OperatorSurface.Components.Icon.icon name={:refresh} class="tl-button__icon" />|
        ]
      },
      %Variation{
        id: :compact,
        description: "Smaller action inside a list row",
        attributes: %{variant: "secondary", compact: true},
        slots: ["Download"]
      }
    ]
  end
end
