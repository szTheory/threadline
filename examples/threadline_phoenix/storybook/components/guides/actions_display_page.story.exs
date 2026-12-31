defmodule ThreadlinePhoenixWeb.Storybook.Components.Guides.ActionsDisplayPageStory do
  use PhoenixStorybook.Story, :page

  def doc do
    "Browse actions, display primitives, and page controls."
  end

  def source_doc do
    """
    Actions, Display and Page component guide

    The former primitive gallery combined unrelated controls and examples. Browse each production
    component on its own page; meaningful states and labels have separate variation anchors there.
    Each link opens its own focused production component story.

    ### Actions

    - [Button](/dev/storybook/components/actions/button)
    - [Icon Button](/dev/storybook/components/actions/icon_button)
    - [Link](/dev/storybook/components/actions/link)

    ### Display

    - [Badge](/dev/storybook/components/display/badge)
    - [Alert](/dev/storybook/components/display/alert)
    - [Divider](/dev/storybook/components/display/divider)
    - [Spinner](/dev/storybook/components/display/spinner)
    - [Avatar](/dev/storybook/components/display/avatar)
    - [Card](/dev/storybook/components/display/card)
    - [Stack](/dev/storybook/components/display/stack)
    - [Cluster](/dev/storybook/components/display/cluster)
    - [Stat Tile](/dev/storybook/components/display/stat_tile)
    - [Reference](/dev/storybook/components/display/ref)
    - [Key Value](/dev/storybook/components/display/kv)
    - [Code Block](/dev/storybook/components/display/code_block)
    - [Icon](/dev/storybook/components/display/icon)
    - [Logo](/dev/storybook/components/display/logo)
    - [Inline Copy](/dev/storybook/components/display/inline_copy)
    - [Value](/dev/storybook/components/display/value)

    ### Page

    - [Active Filters](/dev/storybook/components/page/active_filters)
    - [Breadcrumbs](/dev/storybook/components/page/breadcrumbs)
    - [Page Header](/dev/storybook/components/page/page_header)
    - [Pager](/dev/storybook/components/page/pager)
    - [Toolbar](/dev/storybook/components/page/toolbar)
    - [Detail Header](/dev/storybook/components/page/detail_header)
    - [Segmented Control](/dev/storybook/components/page/segmented_control)
    - [Unavailable View](/dev/storybook/components/page/unsupported_view)
    - [Surface Header](/dev/storybook/components/page/surface_header)
    - [Page Shell](/dev/storybook/components/page/shell)

    Storybook documentation only. Static component previews do not establish mounted host routing or behavior.
    """
  end

  def render(assigns) do
    ~H"""
    <nav aria-label="Related stories" class="psb psb-doc" data-storybook-guide>
      <ul>
        <li><a href="/dev/storybook/components/actions/button">Button</a></li>
        <li><a href="/dev/storybook/components/actions/disclosure_button">Disclosure Button</a></li>
        <li><a href="/dev/storybook/components/actions/icon_button">Icon Button</a></li>
        <li><a href="/dev/storybook/components/actions/link">Link</a></li>
        <li><a href="/dev/storybook/components/display/badge">Badge</a></li>
        <li><a href="/dev/storybook/components/display/alert">Alert</a></li>
        <li><a href="/dev/storybook/components/display/divider">Divider</a></li>
        <li><a href="/dev/storybook/components/display/spinner">Spinner</a></li>
        <li><a href="/dev/storybook/components/display/avatar">Avatar</a></li>
        <li><a href="/dev/storybook/components/display/card">Card</a></li>
        <li><a href="/dev/storybook/components/display/stack">Stack</a></li>
        <li><a href="/dev/storybook/components/display/cluster">Cluster</a></li>
        <li><a href="/dev/storybook/components/display/stat_tile">Stat Tile</a></li>
        <li><a href="/dev/storybook/components/display/ref">Reference</a></li>
        <li><a href="/dev/storybook/components/display/full_value">Full Value</a></li>
        <li><a href="/dev/storybook/components/display/kv">Key Value</a></li>
        <li><a href="/dev/storybook/components/display/code_block">Code Block</a></li>
        <li><a href="/dev/storybook/components/display/icon">Icon</a></li>
        <li><a href="/dev/storybook/components/display/logo">Logo</a></li>
        <li><a href="/dev/storybook/components/display/inline_copy">Inline Copy</a></li>
        <li><a href="/dev/storybook/components/display/value">Value</a></li>
        <li><a href="/dev/storybook/components/page/page_header">Page Header</a></li>
      <li><a href="/dev/storybook/components/page/active_filters">Active Filters</a></li>
      <li><a href="/dev/storybook/components/page/breadcrumbs">Breadcrumbs</a></li>
        <li><a href="/dev/storybook/components/page/pager">Pager</a></li>
        <li><a href="/dev/storybook/components/page/toolbar">Toolbar</a></li>
        <li><a href="/dev/storybook/components/page/detail_header">Detail Header</a></li>
        <li><a href="/dev/storybook/components/page/segmented_control">Segmented Control</a></li>
        <li><a href="/dev/storybook/components/page/unsupported_view">Unavailable View</a></li>
        <li><a href="/dev/storybook/components/page/surface_header">Surface Header</a></li>
        <li><a href="/dev/storybook/components/page/shell">Page Shell</a></li>
      </ul>
    </nav>
    """
  end
end
