defmodule ThreadlinePhoenixWeb.Storybook.Screens.Timeline.SearchUnavailableStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.InvestigationPreview

  def doc do
    "The audit store is temporarily unavailable while support looks up a ticket closure."
  end

  def source_doc do
    """
    The audit store is temporarily unavailable while support looks up a ticket closure.

    State: the changes could not be read. Mounted path: `TimelineLive` at
    `/audit/timeline`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.timeline id_prefix="timeline-unavailable" query_error />
    """
  end
end
