defmodule ThreadlinePhoenixWeb.Storybook.Screens.ActorHistory.Quiet30DaysStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "A person has not changed anything in 30 days."
  end

  def source_doc do
    """
    A person has not changed anything in 30 days.

    Fixtures: `Fixtures.actor_activity/1` with `:quiet_month`. Mounted path:
    `ActorLive` at `/audit/actors/:kind/:id`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.actor_activity id_prefix="actor-activity-quiet-30-days" activity={Fixtures.actor_activity(:quiet_month)} />
    """
  end
end
