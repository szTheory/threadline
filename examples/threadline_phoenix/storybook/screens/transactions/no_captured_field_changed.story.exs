defmodule ThreadlinePhoenixWeb.Storybook.Screens.Transactions.NoCapturedFieldChangedStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "A ticket was saved without changing any captured field."
  end

  def source_doc do
    """
    A ticket was saved without changing any captured field.

    Fixtures: `Fixtures.acme_4521_transaction/0` with one update that changed
    nothing. Mounted path:
    `TransactionLive` at `/audit/transactions/:id`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    fixture = %{
      Fixtures.acme_4521_transaction()
      | audit_action: "ticket_saved",
        changes: [
          %{table: "tickets", operation: :update, table_pk: %{"id" => 4521}, fields: []}
        ]
    }

    assigns = assign(assigns, :fixture, fixture)

    ~H"""
    <InvestigationPreview.transaction id_prefix="transaction-unchanged" fixture={@fixture} />
    """
  end
end
