defmodule ThreadlinePhoenixWeb.Storybook.Screens.Evidence.NoneYetStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.EvidenceFixtures
  alias ThreadlinePhoenixWeb.Storybook.EvidencePreview

  def doc do
    "Your app hasn’t recorded a result yet."
  end

  def source_doc do
    """
    No results yet

    Fixture: `EvidenceFixtures.none_yet/0`. Production presentation: `EvidenceLive.presentation/1`.
    Static state: it does not authorize a host request or query host data.
    """
  end

  def render(assigns) do
    ~H"""
    <EvidencePreview.screen fixture={EvidenceFixtures.none_yet()} id_prefix="results-none-yet" />
    """
  end
end
