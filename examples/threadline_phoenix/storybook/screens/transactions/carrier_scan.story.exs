defmodule ThreadlinePhoenixWeb.Storybook.Screens.Transactions.CarrierScanStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "A carrier scan captured without an application action."
  end

  def source_doc do
    """
    A carrier scan captured without an application action.

    Fixture: `Fixtures.seeded_acme_4521_close_transaction/0` with no action and an unknown actor.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    fixture = %{
      Fixtures.seeded_acme_4521_close_transaction()
      | audit_action: nil,
        actor: "Unknown",
        correlation: nil
    }

    assigns = assign(assigns, :fixture, fixture)

    ~H"""
    <InvestigationPreview.transaction id_prefix="transaction-carrier-scan" fixture={@fixture} />
    """
  end
end
