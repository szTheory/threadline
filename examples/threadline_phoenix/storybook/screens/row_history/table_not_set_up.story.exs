defmodule ThreadlinePhoenixWeb.Storybook.Screens.RowHistory.TableNotSetUpStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "An operator opens a record in a table the developers have not mapped."
  end

  def source_doc do
    """
    An operator opens a record in a table the developers have not mapped.

    Fixtures: `Fixtures.row_history/1` with `:table_not_set_up`. Mounted path:
    `RowHistoryLive` at `/audit/rows/:table/:record_id`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.row_history id_prefix="row-history-table-not-set-up" record={Fixtures.row_history(:table_not_set_up)} />
    """
  end
end
