defmodule ThreadlinePhoenixWeb.Storybook.Primitives.ButtonStory do
  use PhoenixStorybook.Story, :page

  def doc do
    """
    Focused component guide

    The former primitive gallery combined unrelated controls and examples. Browse each production
    component on its own page; meaningful states and labels have separate variation anchors there.
    Each link opens its own focused production component story.

    Actions: [Button](/dev/storybook/components/actions/button) · [Icon Button](/dev/storybook/components/actions/icon_button) · [Link](/dev/storybook/components/actions/link)

    Display: [Badge](/dev/storybook/components/display/badge) · [Alert](/dev/storybook/components/display/alert) · [Divider](/dev/storybook/components/display/divider) · [Spinner](/dev/storybook/components/display/spinner) · [Avatar](/dev/storybook/components/display/avatar) · [Card](/dev/storybook/components/display/card) · [Stack](/dev/storybook/components/display/stack) · [Cluster](/dev/storybook/components/display/cluster) · [Stat Tile](/dev/storybook/components/display/stat_tile) · [Reference](/dev/storybook/components/display/ref) · [Key Value](/dev/storybook/components/display/kv) · [Code Block](/dev/storybook/components/display/code_block)

    Page: [Page Header](/dev/storybook/components/page/page_header) · [Pager](/dev/storybook/components/page/pager) · [Toolbar](/dev/storybook/components/page/toolbar) · [Detail Header](/dev/storybook/components/page/detail_header) · [Tabs](/dev/storybook/components/page/tabs) · [Segmented Control](/dev/storybook/components/page/segmented_control)

    These are static component previews; they do not establish mounted host routing or behavior.
    """
  end

  def render(assigns) do
    ~H"""
    <p>Choose a component story to inspect its production example and separately named variations.</p>
    """
  end
end
