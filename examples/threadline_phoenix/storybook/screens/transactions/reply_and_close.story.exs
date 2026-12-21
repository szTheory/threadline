defmodule ThreadlinePhoenixWeb.Storybook.Screens.Transactions.ReplyAndCloseStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "A support agent replies to Acme ticket #4521 and closes it in one transaction."
  end

  def source_doc do
    """
    A support agent replies to Acme ticket #4521 and closes it in one transaction.

    Fixture: `Fixtures.seeded_acme_4521_close_transaction/0`: the seeded reply and
    ticket closure from the Acme #4521 investigation. Source: `route.transaction`;
    mounted proof owner `proof-4521-db`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :fixture, Fixtures.seeded_acme_4521_close_transaction())

    ~H"""
    <InvestigationPreview.transaction id_prefix="transaction-reply-and-close" fixture={@fixture} />
    """
  end
end
