defmodule ThreadlinePhoenixWeb.Storybook.Screens.Evidence.EveryKindStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.EvidenceFixtures
  alias ThreadlinePhoenixWeb.Storybook.EvidencePreview

  def doc do
    "One saved result of every kind, each with its next step."
  end

  def source_doc do
    """
    Every kind of result

    Fixture: `EvidenceFixtures.every_kind/0`. Production presentation: `EvidenceLive.presentation/1`.
    Static state: it does not authorize a host request or query host data.
    """
  end

  def render(assigns) do
    ~H"""
    <EvidencePreview.screen fixture={EvidenceFixtures.every_kind()} id_prefix="results-every-kind" />
    """
  end
end
