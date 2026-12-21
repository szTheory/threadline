defmodule ThreadlinePhoenixWeb.Storybook.Screens.Evidence.NotFoundStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.EvidenceFixtures
  alias ThreadlinePhoenixWeb.Storybook.EvidencePreview

  def doc do
    "A missing or stale reference lands on the not-found page instead of an empty result."
  end

  def source_doc do
    """
    Result not found

    Fixture: `EvidenceFixtures.no_match/0`. Production presentation: `EvidenceLive.presentation/1`.
    Static state: it does not authorize a host request or query host data.
    """
  end

  def render(assigns) do
    ~H"""
    <EvidencePreview.screen fixture={EvidenceFixtures.no_match()} id_prefix="results-not-found" />
    """
  end
end
