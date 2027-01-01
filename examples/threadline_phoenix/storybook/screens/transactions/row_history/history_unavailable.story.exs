defmodule ThreadlinePhoenixWeb.Storybook.Screens.Transactions.RowHistory.HistoryUnavailableStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "The transaction loads, and the record's history cannot be read."
  end

  def source_doc do
    """
    The transaction loads, and the record's history cannot be read.

    Fixtures: `Fixtures.row_history/1` with `:unavailable_under_transaction`. Mounted path:
    `TransactionLive` at `/audit/transactions/:id/history/:table/:record_id`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.transaction_row_history id_prefix="transaction-row-history-history-unavailable" record={Fixtures.row_history(:unavailable_under_transaction)} />
    """
  end
end
