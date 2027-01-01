defmodule ThreadlinePhoenixWeb.Storybook.Screens.ActorHistory.InvalidReferenceStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "A shared link names a kind of actor that does not exist."
  end

  def source_doc do
    """
    A shared link names a kind of actor that does not exist.

    Fixtures: `Fixtures.actor_activity/1` with `:invalid_reference`. Mounted path:
    `ActorLive` at `/audit/actors/:kind/:id`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.actor_activity id_prefix="actor-activity-invalid-reference" activity={Fixtures.actor_activity(:invalid_reference)} />
    """
  end
end
