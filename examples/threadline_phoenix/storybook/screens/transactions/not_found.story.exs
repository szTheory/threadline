defmodule ThreadlinePhoenixWeb.Storybook.Screens.Transactions.NotFoundStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.InvestigationPreview

  def doc do
    "No transaction is available at the address."
  end

  def source_doc do
    """
    No transaction is available at the address.

    State: the ID matches no visible transaction. Mounted path:
    `TransactionLive` at `/audit/transactions/:id`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.transaction id_prefix="transaction-not-found" not_found />
    """
  end
end
