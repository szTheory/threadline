defmodule ThreadlinePhoenixWeb.Storybook.Screens.Timeline.WindowAheadOfTheDataStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.InvestigationPreview

  def doc do
    "The chosen window starts after the latest captured change."
  end

  def source_doc do
    """
    The chosen window starts after the latest captured change.

    State: an empty window later than the data. Mounted path: `TimelineLive` at
    `/audit/timeline`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    assigns =
      assign(assigns, :filters, %{"from" => "2026-05-28T12:00", "to" => "2026-05-29T12:00"})

    ~H"""
    <InvestigationPreview.timeline
      id_prefix="timeline-window-ahead"
      filters={@filters}
      changes={[]}
      future_window_empty
    />
    """
  end
end
