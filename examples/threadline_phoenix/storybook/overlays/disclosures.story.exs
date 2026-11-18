defmodule ThreadlinePhoenixWeb.Storybook.Overlays.DisclosuresStory do
  use PhoenixStorybook.Story, :page

  def doc do
    """
    Overlay component directory

    Open one production component at a time. Each component story owns its variations, fixture
    notes, and local preview controls:

    - [Toast](/dev/storybook/components/overlays/toast)
    - [Reconnect Banner](/dev/storybook/components/overlays/reconnect_banner)
    - [Tooltip](/dev/storybook/components/overlays/tooltip)
    - [Popover](/dev/storybook/components/overlays/popover)
    - [Dropdown](/dev/storybook/components/overlays/dropdown)
    - [Accordion](/dev/storybook/components/overlays/accordion)
    - [Modal](/dev/storybook/overlays/modal)
    - [Drawer](/dev/storybook/overlays/drawer)

    Tabs and Segmented Control are page controls with their own focused stories: [Tabs](/dev/storybook/components/page/tabs)
    and [Segmented Control](/dev/storybook/components/page/segmented_control).

    These static component previews use deterministic Storybook content. They do not establish
    mounted authorization, keyboard focus lifecycle, host routing, refresh, exports, or mutations.
    """
  end

  def render(assigns) do
    ~H"""
    <div></div>
    """
  end
end
