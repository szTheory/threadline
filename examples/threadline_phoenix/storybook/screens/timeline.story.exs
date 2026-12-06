defmodule ThreadlinePhoenixWeb.Storybook.Screens.TimelineStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.InvestigationPreview

  def doc do
    "Follow the reply and status change for ReplyDock ticket #4521."
  end

  def source_doc do
    """
    A static Timeline preview for the ReplyDock ticket #4521 investigation. The operator starts
    on Timeline after the compatibility root redirect; the correlation filter shows two changes
    recorded together. The ReplyDock preview's `req_4521_reply_and_close` value is illustrative;
    the mounted Acme seed uses `walk-acme-4521-close`. Edit the filters or use Look up a record to
    try the fields. These controls stay in the preview and perform no database query or navigation.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.timeline id_prefix="timeline-screen" />
    """
  end
end
