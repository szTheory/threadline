defmodule ThreadlinePhoenixWeb.Storybook.Screens.RowHistory.LongRecordIdStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "An operator reads an imported record with a very long ID."
  end

  def source_doc do
    """
    An operator reads an imported record with a very long ID.

    Fixtures: `Fixtures.row_history/1` with `:long_id`. Mounted path:
    `RowHistoryLive` at `/audit/rows/:table/:record_id`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.row_history id_prefix="row-history-long-record-id" record={Fixtures.row_history(:long_id)} />
    """
  end
end
