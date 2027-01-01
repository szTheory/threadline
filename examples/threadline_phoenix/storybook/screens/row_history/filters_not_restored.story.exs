defmodule ThreadlinePhoenixWeb.Storybook.Screens.RowHistory.FiltersNotRestoredStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "A link from Timeline carries filters that can no longer be read."
  end

  def source_doc do
    """
    A link from Timeline carries filters that can no longer be read.

    Fixtures: `Fixtures.row_history/1` with `:reply`. Mounted path:
    `RowHistoryLive` at `/audit/rows/:table/:record_id`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.row_history id_prefix="row-history-filters-not-restored" record={Fixtures.row_history(:reply)} context_lost />
    """
  end
end
