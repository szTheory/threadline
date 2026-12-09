defmodule ThreadlinePhoenixWeb.Storybook.Screens.Evidence.HistoryStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{EvidenceFixtures, EvidencePreview}

  def doc, do: "Compare the two saved results for the same Offboarded Co cleanup."

  def source_doc,
    do: "Static fixture from EvidenceFixtures.history/0 rendered by EvidenceLive.presentation/1."

  def render(assigns) do
    assigns = assign(assigns, :fixture, EvidenceFixtures.history())

    ~H"""
    <EvidencePreview.screen fixture={@fixture} />
    """
  end
end
