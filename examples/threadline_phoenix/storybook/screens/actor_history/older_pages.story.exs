defmodule ThreadlinePhoenixWeb.Storybook.Screens.ActorHistory.OlderPagesStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "An operator reviews a job that writes far more than one page."
  end

  def source_doc do
    """
    An operator reviews a job that writes far more than one page.

    Fixtures: `Fixtures.actor_activity/1` with `:busy_job`. Mounted path:
    `ActorLive` at `/audit/actors/:kind/:id`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.actor_activity id_prefix="actor-activity-older-pages" activity={Fixtures.actor_activity(:busy_job)} />
    """
  end
end
