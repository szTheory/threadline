defmodule ThreadlinePhoenixWeb.Storybook.Screens.ActorHistory.ActivityStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "A support lead reviews what one person changed this week."
  end

  def source_doc do
    """
    A support lead reviews what one person changed this week.

    Fixtures: `Fixtures.actor_activity/1` with `:closer`. Mounted path:
    `ActorLive` at `/audit/actors/:kind/:id`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.actor_activity id_prefix="actor-activity-activity" activity={Fixtures.actor_activity(:closer)} />
    """
  end
end
