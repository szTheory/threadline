defmodule ThreadlinePhoenixWeb.Storybook.Screens.Transactions.Acme4521ExcerptStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.InvestigationPreview

  def doc,
    do: "ReplyDock ticket #4521 shows the saved reply and the ticket closure in one transaction."

  def render(assigns), do: InvestigationPreview.transaction(assigns)
end
