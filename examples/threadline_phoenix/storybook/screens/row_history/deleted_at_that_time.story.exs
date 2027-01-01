defmodule ThreadlinePhoenixWeb.Storybook.Screens.RowHistory.DeletedAtThatTimeStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "An operator picks a time after the record was deleted."
  end

  def source_doc do
    """
    An operator picks a time after the record was deleted.

    Fixtures: `Fixtures.row_history/1` with `:deleted`. Mounted path:
    `RowHistoryLive` at `/audit/rows/:table/:record_id`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.row_history id_prefix="row-history-deleted-at-that-time" record={Fixtures.row_history(:deleted)} />
    """
  end
end
