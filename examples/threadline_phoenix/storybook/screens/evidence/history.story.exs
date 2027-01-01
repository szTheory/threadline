defmodule ThreadlinePhoenixWeb.Storybook.Screens.Evidence.HistoryStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.EvidenceFixtures
  alias ThreadlinePhoenixWeb.Storybook.EvidencePreview

  def doc do
    "Every result saved for one cleanup run, newest first."
  end

  def source_doc do
    """
    One run's history

    Fixture: `EvidenceFixtures.history/0`. Production presentation: `EvidenceLive.presentation/1`.
    Static state: it does not authorize a host request or query host data.
    """
  end

  def render(assigns) do
    ~H"""
    <EvidencePreview.screen fixture={EvidenceFixtures.history()} id_prefix="results-history" />
    """
  end
end
