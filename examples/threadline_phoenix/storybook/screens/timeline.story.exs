defmodule ThreadlinePhoenixWeb.Storybook.Screens.TimelineStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.InvestigationPreview
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "Review the audit search opened by the RelayDesk shortcut for Acme ticket #4521."
  end

  def source_doc do
    """
    A static Timeline screen for the canonical Acme #4521 investigation. The RelayDesk demo
    shortcut searches all dates for request or job ID `walk-acme-4521-close`. Edit the filters
    or use Look up a record to try the fields. The preview controls perform no database query or navigation.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.timeline
      id_prefix="timeline-screen"
      fixture={Fixtures.seeded_acme_4521_close_transaction()}
    />
    """
  end
end
