defmodule ThreadlinePhoenixWeb.Storybook.Screens.Evidence.ReadFailureStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.EvidenceFixtures
  alias ThreadlinePhoenixWeb.Storybook.EvidencePreview

  def doc do
    "Evidence could not be read for the selected retention-run reference."
  end

  def source_doc do
    """
    Evidence read-failure presentation

    Fixture: `EvidenceFixtures.read_failure/0`, scoped to the deterministic
    `walk-retention-offboarded-co` subject reference. Production presentation:
    `EvidenceLive.presentation/1`. Retry is omitted because this static story
    cannot perform a read. It does not inject or establish a host database
    failure and does not imply an empty result.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :fixture, EvidenceFixtures.read_failure())

    ~H"""
    <EvidencePreview.screen fixture={@fixture} />
    """
  end
end
