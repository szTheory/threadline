defmodule ThreadlinePhoenixWeb.Storybook.Screens.Transactions.LongIdentifiersStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "A translation import with long identifiers."
  end

  def source_doc do
    """
    A translation import with long identifiers.

    Fixture: `Fixtures.seeded_acme_4521_close_transaction/0` with long identifiers.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    fixture = %{
      Fixtures.seeded_acme_4521_close_transaction()
      | ticket: "Acme reply translations for 東京 support",
        correlation: Fixtures.sample("long_string"),
        transaction_id: Fixtures.sample("long_id")
    }

    assigns = assign(assigns, :fixture, fixture)

    ~H"""
    <InvestigationPreview.transaction id_prefix="transaction-long-identifiers" fixture={@fixture} />
    """
  end
end
