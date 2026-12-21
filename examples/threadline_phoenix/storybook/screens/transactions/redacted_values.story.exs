defmodule ThreadlinePhoenixWeb.Storybook.Screens.Transactions.RedactedValuesStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "A transaction whose internal note was redacted by policy."
  end

  def source_doc do
    """
    A transaction whose internal note was redacted by policy.

    Fixture: `Fixtures.acme_4521_transaction/0` (internal note redacted).

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :fixture, Fixtures.acme_4521_transaction())

    ~H"""
    <InvestigationPreview.transaction id_prefix="transaction-redacted-values" fixture={@fixture} />
    """
  end
end
