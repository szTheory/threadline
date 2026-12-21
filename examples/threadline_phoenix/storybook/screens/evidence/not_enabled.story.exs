defmodule ThreadlinePhoenixWeb.Storybook.Screens.Evidence.NotEnabledStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.EvidenceFixtures
  alias ThreadlinePhoenixWeb.Storybook.EvidencePreview

  def doc do
    "When the host hasn’t enabled Results, a direct URL shows this page and the Results nav item is hidden."
  end

  def source_doc do
    """
    Results aren’t turned on

    Fixture: `EvidenceFixtures.capability_disabled/0`. Production presentation: `EvidenceLive.presentation/1`.
    Static state: it does not authorize a host request or query host data.
    """
  end

  def render(assigns) do
    ~H"""
    <EvidencePreview.screen fixture={EvidenceFixtures.capability_disabled()} id_prefix="results-not-enabled" />
    """
  end
end
