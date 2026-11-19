defmodule ThreadlinePhoenixWeb.Storybook.Groups.OfflineStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.UI

  def doc do
    sample = Fixtures.group_sample("offline")

    """
    Offline group

    The production reconnect banner and disabled retry action keep stale data status
    visible together. These examples were previously shown in both the Groups and
    Patterns galleries.

    Fixture identity: `#{sample.story_id}`; fixture key: `#{sample.fixture_key}`.
    No mounted product route or operator job is claimed. This static Storybook page
    does not reconnect, retry a request, or replace host authorization checks.
    Accessibility: the reconnect status is shown when LiveView applies its real
    connection-state classes; this static page leaves it hidden. The retry control
    uses a real disabled attribute. Theme support: Threadline's light and dark previews.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :reconnecting, Fixtures.sample("reconnecting"))

    ~H"""
    <.threadline_preview theme="light">
      <UI.Display.alert variant="warning" data-tl-mutating>
        <UI.Overlay.reconnect_banner />
        <span>Timeline data is stale while the source reconnects.</span>
        <UI.Actions.button type="button" disabled={@reconnecting.disabled}>
          Retry while reconnecting
        </UI.Actions.button>
      </UI.Display.alert>
    </.threadline_preview>
    """
  end
end
