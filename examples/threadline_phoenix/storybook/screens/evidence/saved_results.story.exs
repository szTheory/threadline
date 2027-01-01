defmodule ThreadlinePhoenixWeb.Storybook.Screens.Evidence.SavedResultsStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.EvidenceFixtures
  alias ThreadlinePhoenixWeb.Storybook.EvidencePreview

  def doc do
    "The latest saved results, grouped by what they are about."
  end

  def source_doc do
    """
    Saved results

    Fixture: `EvidenceFixtures.saved_results/0`. Production presentation: `EvidenceLive.presentation/1`.
    Static state: it does not authorize a host request or query host data.
    """
  end

  def render(assigns) do
    ~H"""
    <EvidencePreview.screen fixture={EvidenceFixtures.saved_results()} id_prefix="results-saved-results" />
    """
  end
end
