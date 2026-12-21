defmodule ThreadlinePhoenixWeb.Storybook.Groups.ClipboardFeedbackStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias Threadline.OperatorSurface.{Script, UI}

  def doc, do: "See what happens when you copy one value or several in a row."

  def render(assigns) do
    ~H"""
    <div class="psb-user-flow">
      <section id="pinned" class="psb-user-flow__step">
        <h2 class="psb-user-flow__step-title">Pinned confirmation</h2>
        <.threadline_preview theme_mode="storybook" class="tl-storybook-toast" inset>
          <UI.Overlay.toast kind="success" class="tl-copy-toast">
            Copied to clipboard
          </UI.Overlay.toast>
        </.threadline_preview>
      </section>
      <section id="copy-a-reference" class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title">Copy a delivery reference</h2>
          <p class="psb-user-flow__description">Copy the delivery reference, then copy the ticket ID before the confirmation disappears. The second copy refreshes the confirmation.</p>
        </header>
        <.threadline_preview theme_mode="storybook" class="tl-storybook-clipboard-feedback" inset>
          <Script.js />
          <div class="tl-stack">
            <div class="tl-stack tl-stack--tight">
              <span>Delivery reference</span>
              <UI.Display.ref inline value="return-label-4521-東京-warehouse-04" copy_label="Copy delivery reference" />
            </div>
            <div class="tl-stack tl-stack--tight">
              <span>Ticket ID</span>
              <UI.Display.ref inline value="4521" copy_label="Copy ticket ID" />
            </div>
          </div>
        </.threadline_preview>
      </section>
    </div>
    """
  end
end
