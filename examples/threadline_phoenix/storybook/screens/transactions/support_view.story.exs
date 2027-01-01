defmodule ThreadlinePhoenixWeb.Storybook.Screens.Transactions.SupportViewStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "A support agent reads a transaction with access limited to their organization."
  end

  def source_doc do
    """
    A support agent reads a transaction with access limited to their organization.

    Fixtures: `Fixtures.seeded_acme_4521_close_transaction/0`. Mounted path:
    `TransactionLive` at `/audit/transactions/:id`, behind a host `authorize_fn`
    that returns a read-only support scope.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :fixture, Fixtures.seeded_acme_4521_close_transaction())

    ~H"""
    <InvestigationPreview.transaction id_prefix="transaction-support-view" fixture={@fixture} scoped />
    """
  end
end
