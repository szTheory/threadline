defmodule ThreadlinePhoenixWeb.Storybook.Screens.Transactions.CarrierScanStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "A carrier scan captured without an application action."
  end

  def source_doc do
    """
    A carrier scan captured without an application action.

    Fixtures: `Fixtures.carrier_scan_transaction/0`. Mounted path:
    `TransactionLive` at `/audit/transactions/:id`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :fixture, Fixtures.carrier_scan_transaction())

    ~H"""
    <InvestigationPreview.transaction id_prefix="transaction-carrier-scan" fixture={@fixture} />
    """
  end
end
