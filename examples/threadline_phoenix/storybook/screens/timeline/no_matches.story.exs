defmodule ThreadlinePhoenixWeb.Storybook.Screens.Timeline.NoMatchesStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.InvestigationPreview

  def doc do
    "A search for a ticket escalation that was never recorded."
  end

  def source_doc do
    """
    A search for a ticket escalation that was never recorded.

    State: an applied filter that matches no change. Mounted path:
    `TimelineLive` at `/audit/timeline`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    assigns =
      assign(assigns, :filters, %{
        "correlation_id" => "acme-4571-escalate",
        "from" => "2026-05-26T16:00",
        "to" => "2026-05-26T17:00"
      })

    ~H"""
    <InvestigationPreview.timeline id_prefix="timeline-no-matches" filters={@filters} changes={[]} />
    """
  end
end
