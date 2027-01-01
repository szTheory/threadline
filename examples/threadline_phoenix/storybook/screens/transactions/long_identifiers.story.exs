defmodule ThreadlinePhoenixWeb.Storybook.Screens.Transactions.LongIdentifiersStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "A translation import with long identifiers."
  end

  def source_doc do
    """
    A translation import with long identifiers.

    Fixtures: `Fixtures.imported_support_translation_transaction/0`, the
    transaction behind the long Timeline change. Mounted path:
    `TransactionLive` at `/audit/transactions/:id`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :fixture, Fixtures.imported_support_translation_transaction())

    ~H"""
    <InvestigationPreview.transaction id_prefix="transaction-long-identifiers" fixture={@fixture} />
    """
  end
end
