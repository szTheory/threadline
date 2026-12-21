defmodule ThreadlinePhoenixWeb.Storybook.Screens.Timeline.NoMatchesStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "A search for a ticket escalation that was never recorded."
  end

  def source_doc do
    """
    No matches

    State: the Timeline empty result for an applied filter.

    Static screen: it does not run a query, navigate, or refresh.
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
    <InvestigationPreview.timeline id_prefix="timeline-no-matches" state={:empty} filters={@filters} />
    """
  end
end
