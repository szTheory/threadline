defmodule ThreadlinePhoenixWeb.Storybook.Screens.Transactions.NoRowLevelChangesStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "A transaction was recorded with no row changes."
  end

  def source_doc do
    """
    A transaction was recorded with no row changes.

    Fixtures: `Fixtures.acme_4521_transaction/0` with no changes. Mounted path:
    `TransactionLive` at `/audit/transactions/:id`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :fixture, %{Fixtures.acme_4521_transaction() | changes: []})

    ~H"""
    <InvestigationPreview.transaction id_prefix="transaction-no-changes" fixture={@fixture} />
    """
  end
end
