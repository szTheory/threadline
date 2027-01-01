defmodule ThreadlinePhoenixWeb.Storybook.Screens.ActorHistory.QuietWindowStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "A person was active, but not in the last day."
  end

  def source_doc do
    """
    A person was active, but not in the last day.

    Fixtures: `Fixtures.actor_activity/1` with `:quiet_day`. Mounted path:
    `ActorLive` at `/audit/actors/:kind/:id`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.actor_activity id_prefix="actor-activity-quiet-window" activity={Fixtures.actor_activity(:quiet_day)} />
    """
  end
end
