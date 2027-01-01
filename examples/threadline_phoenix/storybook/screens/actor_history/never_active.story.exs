defmodule ThreadlinePhoenixWeb.Storybook.Screens.ActorHistory.NeverActiveStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "An operator opens a person who has changed nothing that was captured."
  end

  def source_doc do
    """
    An operator opens a person who has changed nothing that was captured.

    Fixtures: `Fixtures.actor_activity/1` with `:never_active`. Mounted path:
    `ActorLive` at `/audit/actors/:kind/:id`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.actor_activity id_prefix="actor-activity-never-active" activity={Fixtures.actor_activity(:never_active)} />
    """
  end
end
