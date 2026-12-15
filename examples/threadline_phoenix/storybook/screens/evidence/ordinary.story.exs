defmodule ThreadlinePhoenixWeb.Storybook.Screens.Evidence.OrdinaryStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.EvidenceFixtures
  alias ThreadlinePhoenixWeb.Storybook.EvidencePreview

  def doc do
    "Open the saved result of a cleanup to check or share it."
  end

  def source_doc do
    """
    Ordinary Evidence snapshot

    Fixture: `EvidenceFixtures.ordinary/0`, using the deterministic
    `walk-retention-offboarded-co` subject reference. Production presentation:
    `EvidenceLive.presentation/1`. This static screen does not authorize a host
    request or query current host data. The recorded “Proven” claim applies only
    to this snapshot; it does not independently establish purge completion,
    complete capture, or absence of other activity.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :fixture, EvidenceFixtures.ordinary())

    ~H"""
    <EvidencePreview.screen fixture={@fixture} />
    """
  end
end
