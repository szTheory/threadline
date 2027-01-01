defmodule ThreadlinePhoenixWeb.Storybook.Screens.Timeline.BusyShiftStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "A busy support shift: replies, escalations, attachment cleanup and SLA updates in one result set."
  end

  def source_doc do
    """
    A busy support shift: replies, escalations, attachment cleanup and SLA updates in one result set.

    Fixtures: `Fixtures.support_shift_timeline_changes/0` in the window of
    `Fixtures.default_timeline_filters/0`. Mounted path: `TimelineLive` at
    `/audit/timeline`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    assigns =
      assign(assigns,
        filters: Fixtures.default_timeline_filters(),
        changes: Fixtures.support_shift_timeline_changes()
      )

    ~H"""
    <InvestigationPreview.timeline
      id_prefix="timeline-busy-shift"
      filters={@filters}
      changes={@changes}
    />
    """
  end
end
