defmodule ThreadlinePhoenixWeb.Storybook.Screens.Transactions.DeletionRecordedStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "A staged attachment was deleted; a deletion stores no field values."
  end

  def source_doc do
    """
    A staged attachment was deleted; a deletion stores no field values.

    Fixtures: `Fixtures.acme_4521_transaction/0` with one captured delete.
    Mounted path:
    `TransactionLive` at `/audit/transactions/:id`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    fixture = %{
      Fixtures.acme_4521_transaction()
      | audit_action: "staged_attachment_removed",
        changes: [
          %{
            table: "ticket_attachments",
            operation: :delete,
            table_pk: %{"id" => 45_210},
            fields: []
          }
        ]
    }

    assigns = assign(assigns, :fixture, fixture)

    ~H"""
    <InvestigationPreview.transaction id_prefix="transaction-deletion" fixture={@fixture} />
    """
  end
end
