defmodule ThreadlinePhoenixWeb.Storybook.Screens.Transactions.TransactionUnavailableStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.InvestigationPreview

  def doc do
    "The transaction could not be loaded."
  end

  def source_doc do
    """
    The transaction could not be loaded.

    State: the transaction could not be read. Mounted path:
    `TransactionLive` at `/audit/transactions/:id`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.transaction id_prefix="transaction-unavailable" unavailable />
    """
  end
end
