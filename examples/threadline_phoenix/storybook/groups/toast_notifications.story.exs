defmodule ThreadlinePhoenixWeb.Storybook.Groups.ToastNotificationsStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias Threadline.OperatorSurface.UI.{Actions, Overlay}

  def doc, do: "See two notifications appear in the same corner and dismiss them independently."

  def render(assigns) do
    ~H"""
    <div class="psb-user-flow">
      <section id="two-notifications" class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title">Two notifications</h2>
          <p class="psb-user-flow__description">
            While the export confirmation is visible, show the Timeline warning. The new message appears below the first.
          </p>
        </header>
        <.threadline_preview theme_mode="storybook" class="tl-storybook-toast tl-storybook-toast--stack" inset>
          <Actions.button phx-click={Overlay.show_toast("story-toast-refresh")} variant="secondary">
            Show Timeline warning
          </Actions.button>
          <div class="tl-toast-stack">
            <Overlay.toast id="story-toast-export" kind="success" title="Export ready">
              Download the file from Exports.
            </Overlay.toast>
            <Overlay.toast id="story-toast-refresh" kind="warning" title="Timeline couldn’t refresh" show_on_mount={false}>
              The last results are still available. Try refreshing Timeline again.
            </Overlay.toast>
          </div>
        </.threadline_preview>
      </section>
    </div>
    """
  end
end
