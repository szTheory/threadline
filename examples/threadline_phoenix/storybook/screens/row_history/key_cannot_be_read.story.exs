defmodule ThreadlinePhoenixWeb.Storybook.Screens.RowHistory.KeyCannotBeReadStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "An operator opens a record of a table with a two-part key by one value."
  end

  def source_doc do
    """
    An operator opens a record of a table with a two-part key by one value.

    Fixtures: `Fixtures.row_history/1` with `:key_unreadable`. Mounted path:
    `RowHistoryLive` at `/audit/rows/:table/:record_id`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.row_history id_prefix="row-history-key-cannot-be-read" record={Fixtures.row_history(:key_unreadable)} />
    """
  end
end
