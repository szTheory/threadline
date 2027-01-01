defmodule ThreadlinePhoenixWeb.Storybook.Groups.ClipboardFeedbackStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias Threadline.OperatorSurface.{Script, UI}
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc, do: "See what happens when you copy one value or several in a row."

  def source_doc do
    """
    The long value is `Fixtures.replydock_correlation_refs().long`. The failed copy shows the
    message the copy script writes, with the whole value on screen as the script leaves it.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :long_request, Fixtures.replydock_correlation_refs().long)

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
      <section id="long-value" class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title">Long value</h2>
          <p class="psb-user-flow__description">
            A long request or job ID is shortened on screen. Copying it takes the whole value.
          </p>
        </header>
        <.threadline_preview theme_mode="storybook" class="tl-storybook-toast" inset>
          <div class="tl-stack tl-stack--tight">
            <span>Request or job ID</span>
            <UI.Display.ref inline value={@long_request} kind="correlation" copy_label="Copy request or job ID" />
          </div>
          <UI.Overlay.toast kind="success" class="tl-copy-toast">
            Copied to clipboard
          </UI.Overlay.toast>
        </.threadline_preview>
      </section>
      <section id="copy-failed" class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title">Copy failed</h2>
          <p class="psb-user-flow__description">
            The browser refused the copy, so the whole value is shown to select by hand.
          </p>
        </header>
        <.threadline_preview theme_mode="storybook" class="tl-storybook-toast" inset>
          <div class="tl-stack tl-stack--tight">
            <span>Request or job ID</span>
            <UI.Display.inline_copy value={@long_request} label="Copy request or job ID">
              <code class="tl-secondary-ref" data-tl-copy={@long_request}>{@long_request}</code>
            </UI.Display.inline_copy>
          </div>
          <UI.Overlay.toast kind="error" class="tl-copy-toast">
            Copy failed. Select the value and copy it manually.
          </UI.Overlay.toast>
        </.threadline_preview>
      </section>
    </div>
    """
  end
end
