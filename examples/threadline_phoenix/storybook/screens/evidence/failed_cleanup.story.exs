defmodule ThreadlinePhoenixWeb.Storybook.Screens.Evidence.FailedCleanupStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.EvidenceFixtures
  alias ThreadlinePhoenixWeb.Storybook.EvidencePreview

  def doc do
    "A cleanup run that failed keeps its saved result."
  end

  def source_doc do
    """
    Failed cleanup

    Fixture: `EvidenceFixtures.failed/0`. Production presentation: `EvidenceLive.presentation/1`.
    Static state: it does not authorize a host request or query host data.
    """
  end

  def render(assigns) do
    ~H"""
    <EvidencePreview.screen fixture={EvidenceFixtures.failed()} id_prefix="results-failed-cleanup" />
    """
  end
end
