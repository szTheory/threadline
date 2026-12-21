defmodule ThreadlinePhoenixWeb.Storybook.Screens.Timeline.SeveralChangesOneTransactionStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "One transaction that replies to Acme ticket #4521 and closes it."
  end

  def source_doc do
    """
    Several changes in one transaction

    Fixture: `Fixtures.seeded_acme_4521_close_transaction/0`.

    Static screen: it does not run a query, navigate, or refresh.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :fixture, Fixtures.seeded_acme_4521_close_transaction())

    ~H"""
    <InvestigationPreview.timeline
      id_prefix="timeline-one-transaction"
      fixture={@fixture}
      preview_transaction_path="/dev/storybook/user_flows/acme_4521_investigation#investigation-step-transaction"
    />
    """
  end
end
