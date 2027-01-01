defmodule ThreadlinePhoenixWeb.Storybook.Screens.ActorHistory.LongActorIdStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "An operator reviews an import service account with a very long ID."
  end

  def source_doc do
    """
    An operator reviews an import service account with a very long ID.

    Fixtures: `Fixtures.actor_activity/1` with `:long_id`. Mounted path:
    `ActorLive` at `/audit/actors/:kind/:id`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.actor_activity id_prefix="actor-activity-long-actor-id" activity={Fixtures.actor_activity(:long_id)} />
    """
  end
end
