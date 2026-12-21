defmodule ThreadlinePhoenixWeb.Storybook.Screens.Transactions.TransactionUnavailableStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "The transaction could not be loaded."
  end

  def source_doc do
    """
    The transaction could not be loaded.

    State: `TransactionLive.load_error/1`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    ~H"""
    <.operator_screen current={:timeline} scoped id_prefix="transaction-unavailable">
      <Threadline.OperatorSurface.Live.TransactionLive.load_error timeline_path="/dev/storybook/screens/timeline/several_changes_one_transaction" />
    </.operator_screen>
    """
  end
end
