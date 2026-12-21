defmodule ThreadlinePhoenixWeb.Storybook.Screens.Evidence.CouldNotLoadStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.EvidenceFixtures
  alias ThreadlinePhoenixWeb.Storybook.EvidencePreview

  def doc do
    "The read can fail while the page is open. The screen stays and offers Retry instead of a 500."
  end

  def source_doc do
    """
    Result couldn’t load

    Fixture: `EvidenceFixtures.read_failure/0`. Production presentation: `EvidenceLive.presentation/1`.
    Static state: it does not authorize a host request or query host data.
    """
  end

  def render(assigns) do
    ~H"""
    <EvidencePreview.screen fixture={EvidenceFixtures.read_failure()} id_prefix="results-could-not-load" />
    """
  end
end
