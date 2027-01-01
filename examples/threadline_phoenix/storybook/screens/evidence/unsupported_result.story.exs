defmodule ThreadlinePhoenixWeb.Storybook.Screens.Evidence.UnsupportedResultStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.EvidenceFixtures
  alias ThreadlinePhoenixWeb.Storybook.EvidencePreview

  def doc do
    "A saved result whose own claim is marked unsupported."
  end

  def source_doc do
    """
    Unsupported result

    Fixture: `EvidenceFixtures.unsupported/0`. Production presentation: `EvidenceLive.presentation/1`.
    Static state: it does not authorize a host request or query host data.
    """
  end

  def render(assigns) do
    ~H"""
    <EvidencePreview.screen fixture={EvidenceFixtures.unsupported()} id_prefix="results-unsupported" />
    """
  end
end
