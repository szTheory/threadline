defmodule ThreadlinePhoenixWeb.Storybook.Screens.Evidence.CapabilityDisabledStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.EvidenceFixtures
  alias ThreadlinePhoenixWeb.Storybook.EvidencePreview

  def doc do
    "Evidence is unavailable because this host has not enabled the capability."
  end

  def source_doc do
    """
    Host capability-disabled Evidence state

    Fixture: `EvidenceFixtures.capability_disabled/0`; production fallback:
    `UnsupportedView.unsupported_view/1` through `EvidenceLive.presentation/1`.
    This static state represents a disabled host capability, not an
    authorization denial. It does not authorize a host request or query host
    data.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :fixture, EvidenceFixtures.capability_disabled())

    ~H"""
    <EvidencePreview.screen fixture={@fixture} />
    """
  end
end
