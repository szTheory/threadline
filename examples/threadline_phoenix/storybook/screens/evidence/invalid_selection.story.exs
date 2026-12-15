defmodule ThreadlinePhoenixWeb.Storybook.Screens.Evidence.InvalidSelectionStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{EvidenceFixtures, EvidencePreview}

  def doc, do: "See what shows when a link is missing the cleanup it should open."

  def source_doc,
    do:
      "Static fixture from EvidenceFixtures.invalid_selection/0 rendered by EvidenceLive.presentation/1."

  def render(assigns) do
    assigns = assign(assigns, :fixture, EvidenceFixtures.invalid_selection())

    ~H"""
    <EvidencePreview.screen fixture={@fixture} />
    """
  end
end
