defmodule ThreadlinePhoenixWeb.Storybook.Screens.ActorHistory.ActivityUnavailableStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "The database cannot be reached while activity is read."
  end

  def source_doc do
    """
    The database cannot be reached while activity is read.

    Fixtures: `Fixtures.actor_activity/1` with `:unavailable`. Mounted path:
    `ActorLive` at `/audit/actors/:kind/:id`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.actor_activity id_prefix="actor-activity-activity-unavailable" activity={Fixtures.actor_activity(:unavailable)} />
    """
  end
end
