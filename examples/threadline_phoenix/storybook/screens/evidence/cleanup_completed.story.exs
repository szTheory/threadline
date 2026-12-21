defmodule ThreadlinePhoenixWeb.Storybook.Screens.Evidence.CleanupCompletedStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.EvidenceFixtures
  alias ThreadlinePhoenixWeb.Storybook.EvidencePreview

  def doc do
    "The saved result for a finished cleanup, with the facts needed to check or share it."
  end

  def source_doc do
    """
    Cleanup completed

    Fixture: `EvidenceFixtures.ordinary/0`. Production presentation: `EvidenceLive.presentation/1`.
    Static state: it does not authorize a host request or query host data.
    """
  end

  def render(assigns) do
    ~H"""
    <EvidencePreview.screen fixture={EvidenceFixtures.ordinary()} id_prefix="results-cleanup-completed" />
    """
  end
end
