defmodule ThreadlinePhoenixWeb.Storybook.Screens.Transactions.FiltersNotRestoredStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "The Timeline filters carried in the address could not be read back."
  end

  def source_doc do
    """
    The Timeline filters carried in the address could not be read back.

    Fixtures: `Fixtures.seeded_acme_4521_close_transaction/0`. Mounted path:
    `TransactionLive` at `/audit/transactions/:id` with an unreadable Timeline
    context in the address.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :fixture, Fixtures.seeded_acme_4521_close_transaction())

    ~H"""
    <InvestigationPreview.transaction id_prefix="transaction-filters-lost" fixture={@fixture} context_lost />
    """
  end
end
