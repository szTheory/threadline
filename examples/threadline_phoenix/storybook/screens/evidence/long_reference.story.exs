defmodule ThreadlinePhoenixWeb.Storybook.Screens.Evidence.LongReferenceStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{EvidenceFixtures, EvidencePreview}

  def doc, do: "Find and copy the exact reference for a warehouse cleanup with a long job ID."

  def source_doc,
    do:
      "Static fixture from EvidenceFixtures.long_reference/0 rendered by EvidenceLive.presentation/1."

  def render(assigns) do
    assigns = assign(assigns, :fixture, EvidenceFixtures.long_reference())

    ~H"""
    <EvidencePreview.screen fixture={@fixture} />
    """
  end
end
