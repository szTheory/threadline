defmodule ThreadlinePhoenixWeb.Storybook.Screens.RowHistory.RecordHistoryStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "A support lead reads what one reply holds and when it was saved."
  end

  def source_doc do
    """
    A support lead reads what one reply holds and when it was saved.

    Fixtures: `Fixtures.row_history/1` with `:reply`. Mounted path:
    `RowHistoryLive` at `/audit/rows/:table/:record_id`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.row_history id_prefix="row-history-record-history" record={Fixtures.row_history(:reply)} />
    """
  end
end
