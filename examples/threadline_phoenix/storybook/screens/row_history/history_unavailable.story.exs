defmodule ThreadlinePhoenixWeb.Storybook.Screens.RowHistory.HistoryUnavailableStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "The database cannot be reached while a record is opened."
  end

  def source_doc do
    """
    The database cannot be reached while a record is opened.

    Fixtures: `Fixtures.row_history/1` with `:unavailable`. Mounted path:
    `RowHistoryLive` at `/audit/rows/:table/:record_id`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.row_history id_prefix="row-history-history-unavailable" record={Fixtures.row_history(:unavailable)} />
    """
  end
end
