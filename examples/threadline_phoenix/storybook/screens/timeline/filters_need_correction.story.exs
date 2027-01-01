defmodule ThreadlinePhoenixWeb.Storybook.Screens.Timeline.FiltersNeedCorrectionStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "An actor kind was chosen without an actor ID, so nothing was queried."
  end

  def source_doc do
    """
    An actor kind was chosen without an actor ID, so nothing was queried.

    State: `Fixtures.default_timeline_filters/0` with an actor kind only. Mounted
    path: `TimelineLive` at `/audit/timeline`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    assigns =
      assign(
        assigns,
        :filters,
        Map.put(Fixtures.default_timeline_filters(), "actor_kind", "user")
      )

    ~H"""
    <InvestigationPreview.timeline
      id_prefix="timeline-filters-need-correction"
      filters={@filters}
      form_error="actor id is required for non-anonymous actors"
    />
    """
  end
end
