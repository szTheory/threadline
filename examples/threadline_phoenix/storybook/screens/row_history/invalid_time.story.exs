defmodule ThreadlinePhoenixWeb.Storybook.Screens.RowHistory.InvalidTimeStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "A shared link carries a time that cannot be read."
  end

  def source_doc do
    """
    A shared link carries a time that cannot be read.

    Fixtures: `Fixtures.row_history/1` with `:invalid_time`. Mounted path:
    `RowHistoryLive` at `/audit/rows/:table/:record_id`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.row_history id_prefix="row-history-invalid-time" record={Fixtures.row_history(:invalid_time)} />
    """
  end
end
