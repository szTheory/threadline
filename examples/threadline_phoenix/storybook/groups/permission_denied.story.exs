defmodule ThreadlinePhoenixWeb.Storybook.Groups.PermissionDeniedStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.UI

  def doc do
    sample = Fixtures.group_sample("permission_denied")

    """
    Permission Denied group

    The production permission state preserves its alert semantics and names the
    required audit:read capability. This example was previously shown in both the
    Groups and Patterns galleries.

    Fixture identity: `#{sample.story_id}`; fixture key: `#{sample.fixture_key}`.
    No mounted product route or operator job is claimed. This static Storybook page
    does not run an authorization check or load host data.
    Accessibility: the denied state remains a named alert. Theme support: Threadline's
    light and dark previews.
    """
  end

  def render(assigns) do
    permission = Fixtures.sample("permission_denied")
    assigns = assign(assigns, :permission, permission)

    ~H"""
    <.threadline_preview theme="dark">
      <UI.Data.data_state reason={:unauthorized} capability={@permission.capability} />
    </.threadline_preview>
    """
  end
end
