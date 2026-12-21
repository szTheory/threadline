defmodule ThreadlinePhoenixWeb.Storybook.Screens.Transactions.IntegerUserIdStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "A support agent whose user ID is an integer rather than a UUID."
  end

  def source_doc do
    """
    A support agent whose user ID is an integer rather than a UUID.

    Fixture: `Fixtures.seeded_acme_4521_close_transaction/0` with an integer actor ID.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    fixture =
      Fixtures.seeded_acme_4521_close_transaction()
      |> Map.put(:actor_ref, %{type: :user, id: 8_431_905_117})

    assigns = assign(assigns, :fixture, fixture)

    ~H"""
    <InvestigationPreview.transaction id_prefix="transaction-integer-user-id" fixture={@fixture} />
    """
  end
end
