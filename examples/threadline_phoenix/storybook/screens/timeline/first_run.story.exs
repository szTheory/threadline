defmodule ThreadlinePhoenixWeb.Storybook.Screens.Timeline.FirstRunStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "Timeline before any audit change has been captured."
  end

  def source_doc do
    """
    First run, no audit history

    State: the Timeline empty result with no filters applied.

    Static screen: it does not run a query, navigate, or refresh.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.timeline id_prefix="timeline-first-run" state={:empty} filters={%{}} />
    """
  end
end
