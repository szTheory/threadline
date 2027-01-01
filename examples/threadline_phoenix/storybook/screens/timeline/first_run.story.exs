defmodule ThreadlinePhoenixWeb.Storybook.Screens.Timeline.FirstRunStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "Timeline before any audit change has been captured."
  end

  def source_doc do
    """
    Timeline before any audit change has been captured.

    State: no change in the window Timeline opens with,
    `Fixtures.default_timeline_filters/0`. Mounted path: `TimelineLive` at
    `/audit/timeline`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :filters, Fixtures.default_timeline_filters())

    ~H"""
    <InvestigationPreview.timeline id_prefix="timeline-first-run" filters={@filters} changes={[]} />
    """
  end
end
