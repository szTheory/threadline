defmodule ThreadlinePhoenixWeb.Storybook.States.DataStateStory do
  use PhoenixStorybook.Story, :page

  def doc do
    """
    Semantic state owners

    `UI.Data.data_state/1` dispatches to focused stories so each state can be reviewed and linked
    independently. These links document static production-renderer examples; they do not exercise
    mounted authorization, database reads, refresh, or host state.
    """
  end

  def render(assigns) do
    ~H"""
    <main>
      <h1>Semantic state owners</h1>
      <p>Browse each production state separately. This guide contains Storybook documentation only.</p>

      <h2>Data states</h2>
      <ul>
        <li><a href="/dev/storybook/states/loading">Loading</a></li>
        <li><a href="/dev/storybook/states/no_data">No Data</a></li>
        <li><a href="/dev/storybook/states/permission">Permission</a></li>
        <li><a href="/dev/storybook/states/unavailable">Unavailable</a></li>
        <li><a href="/dev/storybook/states/redacted">Redacted</a></li>
        <li><a href="/dev/storybook/states/pruned">Pruned</a></li>
        <li><a href="/dev/storybook/states/fallback">Fallback error</a></li>
      </ul>

      <h2>Component owners</h2>
      <ul>
        <li><a href="/dev/storybook/components/data/empty_state">Empty State</a></li>
        <li><a href="/dev/storybook/components/data/error_state">Error State</a></li>
        <li><a href="/dev/storybook/components/data/stale_banner">Stale Banner</a></li>
        <li><a href="/dev/storybook/components/display/kv">Key Value: null and timezone boundaries</a></li>
        <li><a href="/dev/storybook/components/page/pager">Pager: zero, one, many, and pagination boundaries</a></li>
        <li><a href="/dev/storybook/components/data/data_table">Data Table: zero and populated rows</a></li>
      </ul>
    </main>
    """
  end
end
