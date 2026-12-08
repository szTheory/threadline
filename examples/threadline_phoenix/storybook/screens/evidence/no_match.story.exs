defmodule ThreadlinePhoenixWeb.Storybook.Screens.Evidence.NoMatchStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.EvidenceFixtures
  alias ThreadlinePhoenixWeb.Storybook.EvidencePreview

  def doc do
    "No recorded Evidence matches this retention-run reference."
  end

  def source_doc do
    """
    No-match Evidence selection

    Fixture: `EvidenceFixtures.no_match/0`, scoped to the deterministic
    `walk-retention-offboarded-co` subject reference. Production presentation:
    `EvidenceLive.presentation/1`. The empty result does not establish whether
    other activity occurred. This static screen does not authorize a host
    request or query host data.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :fixture, EvidenceFixtures.no_match())

    ~H"""
    <EvidencePreview.screen fixture={@fixture} />
    """
  end
end
