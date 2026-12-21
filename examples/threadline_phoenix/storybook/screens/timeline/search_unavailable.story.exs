defmodule ThreadlinePhoenixWeb.Storybook.Screens.Timeline.SearchUnavailableStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "The audit store is temporarily unavailable while support looks up a ticket closure."
  end

  def source_doc do
    """
    Search unavailable

    State: the Timeline read-failure result.

    Static screen: it does not run a query, navigate, or refresh.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.timeline id_prefix="timeline-unavailable" state={:error} />
    """
  end
end
