defmodule ThreadlinePhoenixWeb.Storybook.Screens.Transactions.Acme4521ExcerptStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.InvestigationPreview
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc,
    do: "Acme ticket #4521 shows the seeded reply and ticket closure in one transaction."

  def source_doc do
    doc() <>
      " See [Transaction summary](/dev/storybook/sections/transaction_summary) for the section on its own."
  end

  def render(assigns) do
    InvestigationPreview.transaction(
      Map.put(assigns, :fixture, Fixtures.seeded_acme_4521_close_transaction())
    )
  end
end
