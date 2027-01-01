defmodule ThreadlinePhoenixWeb.Storybook.Screens.Transactions.RowHistory.RecordHistoryStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "An operator opens one changed record from its transaction."
  end

  def source_doc do
    """
    An operator opens one changed record from its transaction.

    Fixtures: `Fixtures.row_history/1` with `:reply`. Mounted path:
    `TransactionLive` at `/audit/transactions/:id/history/:table/:record_id`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.transaction_row_history id_prefix="transaction-row-history-record-history" record={Fixtures.row_history(:reply)} />
    """
  end
end
