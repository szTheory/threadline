defmodule ThreadlinePhoenixWeb.Storybook.Components.Actions.IconButtonStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Icon Button component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These icon-only variations render `Threadline.OperatorSurface.UI.Actions.icon_button/1`
        with deterministic labels from `ThreadlinePhoenixWeb.Storybook.Fixtures`.

        Each preview keeps its accessible name in the native button label. Static icon buttons
        are unbound; mounted screens own authorization and host actions.
        """)
    }
  end

  def function, do: &UI.Actions.icon_button/1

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
    icon_button = Fixtures.component_assigns("primitives").icon_button
    long_label = Fixtures.sample("long_string")

    icon =
      ~s|<svg aria-hidden="true" class="tl-icon" viewBox="0 0 24 24"><path d="M4 12h16M12 4v16"/></svg>|

    [
      %Variation{
        id: :default,
        description: "Icon-only action with a specific accessible name.",
        note:
          "Uses the existing icon_button fixture label. The decorative icon does not replace the button's accessible name.",
        attributes: %{"aria-label": icon_button.label},
        slots: [icon]
      },
      %Variation{
        id: :disabled,
        description: "Unavailable icon action with a real disabled button state.",
        note:
          "The native disabled attribute is static fixture state; no reconnect or host failure is simulated.",
        attributes: %{"aria-label": "Refresh unavailable", disabled: true},
        slots: [icon]
      },
      %Variation{
        id: :long_label,
        description: "Icon-only action with a long accessible name.",
        note:
          "The accessible name uses the long_string fixture. It remains an icon-only control and does not announce a host workflow result.",
        attributes: %{"aria-label": long_label},
        slots: [icon]
      }
    ]
  end
end
