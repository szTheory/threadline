defmodule ThreadlinePhoenixWeb.Storybook.Components.Guides.DataDisplayStory do
  use PhoenixStorybook.Story, :page

  def doc do
    """
    Data Display component guide

    Browse one production component at a time. Each component story has its own fixture
    provenance, operational limit, and separately linkable meaningful variations.

    Fixture provenance: individual component stories use deterministic Storybook fixtures.
    Storybook documentation only. Static previews do not query host data or establish
    mounted permissions, route behavior, pagination, or refresh.

    **Reference and metadata**

    - [Reference](/dev/storybook/components/display/ref)
    - [Key Value](/dev/storybook/components/display/kv)
    - [Code Block](/dev/storybook/components/display/code_block)

    **Page controls**

    - [Page Header](/dev/storybook/components/page/page_header)
    - [Pager](/dev/storybook/components/page/pager)
    - [Toolbar](/dev/storybook/components/page/toolbar)
    - [Detail Header](/dev/storybook/components/page/detail_header)
    - [Tabs](/dev/storybook/components/page/tabs)
    - [Segmented Control](/dev/storybook/components/page/segmented_control)

    **Data components**

    - [Data Table](/dev/storybook/components/data/data_table)
    - [Data Panel](/dev/storybook/components/data/data_panel)
    """
  end

  def render(assigns) do
    ~H"""
    <div></div>
    """
  end
end
