defmodule ThreadlinePhoenixWeb.Storybook.Screens.Timeline.UnknownTableStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "The table filter names a table that is not audited."
  end

  def source_doc do
    """
    The table filter names a table that is not audited.

    State: `Fixtures.default_timeline_filters/0` with a misspelled table. Mounted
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
        Map.put(Fixtures.default_timeline_filters(), "table", "ticket_reply")
      )

    ~H"""
    <InvestigationPreview.timeline id_prefix="timeline-unknown-table" filters={@filters} changes={[]} />
    """
  end
end
