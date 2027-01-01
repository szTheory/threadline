defmodule ThreadlinePhoenixWeb.Storybook.Screens.RowHistory.NoHistoryStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "An operator opens a record that has no captured change."
  end

  def source_doc do
    """
    An operator opens a record that has no captured change.

    Fixtures: `Fixtures.row_history/1` with `:no_history`. Mounted path:
    `RowHistoryLive` at `/audit/rows/:table/:record_id`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.row_history id_prefix="row-history-no-history" record={Fixtures.row_history(:no_history)} />
    """
  end
end
