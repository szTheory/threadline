defmodule ThreadlinePhoenixWeb.Storybook.Screens.Evidence.InvalidLinkStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.EvidenceFixtures
  alias ThreadlinePhoenixWeb.Storybook.EvidencePreview

  def doc do
    "A link that doesn’t point to a saved result says so."
  end

  def source_doc do
    """
    Link not recognized

    Fixture: `EvidenceFixtures.invalid_selection/0`. Production presentation: `EvidenceLive.presentation/1`.
    Static state: it does not authorize a host request or query host data.
    """
  end

  def render(assigns) do
    ~H"""
    <EvidencePreview.screen fixture={EvidenceFixtures.invalid_selection()} id_prefix="results-invalid-link" />
    """
  end
end
