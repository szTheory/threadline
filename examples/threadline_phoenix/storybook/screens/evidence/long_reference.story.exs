defmodule ThreadlinePhoenixWeb.Storybook.Screens.Evidence.LongReferenceStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.EvidenceFixtures
  alias ThreadlinePhoenixWeb.Storybook.EvidencePreview

  def doc do
    "A long cleanup job reference still fits and copies in full."
  end

  def source_doc do
    """
    Long job reference

    Fixture: `EvidenceFixtures.long_reference/0`. Production presentation: `EvidenceLive.presentation/1`.
    Static state: it does not authorize a host request or query host data.
    """
  end

  def render(assigns) do
    ~H"""
    <EvidencePreview.screen fixture={EvidenceFixtures.long_reference()} id_prefix="results-long-reference" />
    """
  end
end
