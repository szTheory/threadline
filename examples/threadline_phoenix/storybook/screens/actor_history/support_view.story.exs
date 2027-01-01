defmodule ThreadlinePhoenixWeb.Storybook.Screens.ActorHistory.SupportViewStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "A support agent reviews a person with access limited to their organization."
  end

  def source_doc do
    """
    A support agent reviews a person with access limited to their
    organization.

    Fixtures: `Fixtures.actor_activity/1` with `:support_view`. Mounted path:
    `ActorLive` at `/audit/actors/:kind/:id`, behind a host `authorize_fn`
    that returns a read-only support scope.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.actor_activity id_prefix="actor-activity-support-view" activity={Fixtures.actor_activity(:support_view)} />
    """
  end
end
