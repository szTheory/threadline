defmodule ThreadlinePhoenixWeb.Storybook.Screens.Evidence.StillRunningStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.EvidenceFixtures
  alias ThreadlinePhoenixWeb.Storybook.EvidencePreview

  def doc do
    "The saved result for a cleanup that was still running when it was recorded."
  end

  def source_doc do
    """
    Cleanup still running

    Fixture: `EvidenceFixtures.running/0`. Production presentation: `EvidenceLive.presentation/1`.
    Static state: it does not authorize a host request or query host data.
    """
  end

  def render(assigns) do
    ~H"""
    <EvidencePreview.screen fixture={EvidenceFixtures.running()} id_prefix="results-still-running" />
    """
  end
end
