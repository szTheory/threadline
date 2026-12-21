defmodule ThreadlinePhoenixWeb.Storybook.Screens.Timeline.BusyShiftStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "A busy support shift: replies, escalations, attachment cleanup and SLA updates in one result set."
  end

  def source_doc do
    """
    Busy support shift

    Fixture: `Fixtures.support_shift_timeline_changes/0`.

    Static screen: it does not run a query, navigate, or refresh.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :changes, Fixtures.support_shift_timeline_changes())

    ~H"""
    <InvestigationPreview.timeline
      id_prefix="timeline-busy-shift"
      filters={%{}}
      changes={@changes}
    />
    """
  end
end
