defmodule ThreadlinePhoenixWeb.Storybook.Overlays.DisclosuresStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.UI

  def doc do
    """
    Disclosure and overlay examples

    Fixture provenance: examples use the curated Storybook fixtures. Accessibility notes:
    disclosure state stays connected to its trigger, and keyboard focus remains visible. Full-screen
    modal and drawer examples live in separate stories so a fixed layer cannot cover this page.
    Keyboard contract: the disclosure exposes its state through `aria-expanded` and keeps its
    panel associated with the trigger. This preview does not verify mounted keyboard focus.
    The CSV and NDJSON menu entries are disabled visual samples; the mounted Timeline owns real exports.
    Preview limitation: These previews do not establish host authorization or keyboard-focus behavior.
    """
  end

  def render(assigns) do
    assigns =
      assigns
      |> assign(:non_ascii, Fixtures.sample("non_ascii"))
      |> assign(:stale, Fixtures.sample("stale"))

    ~H"""
    <.threadline_preview theme="dark">
      <UI.Display.stack gap="section">
          <UI.Display.alert variant="info">
            Recent audit activity is available for review.
          </UI.Display.alert>

          <UI.Display.cluster>
            <UI.Overlay.toast id="storybook-toast" kind="warning" title="Timeline stale">
              Could not refresh - showing last known <%= @stale.object_label %> from <%= @stale.as_of %>.
            </UI.Overlay.toast>

            <UI.Overlay.tooltip id="storybook-tooltip">
              <:trigger>
                <span class="tl-button tl-button--secondary">Why disabled?</span>
              </:trigger>
              Refresh is disabled while the source is reconnecting.
            </UI.Overlay.tooltip>
          </UI.Display.cluster>

          <UI.Display.cluster>
            <UI.Overlay.popover id="storybook-popover">
              <:trigger>
                <span class="tl-button tl-button--secondary">Inspect policy</span>
              </:trigger>
              <UI.Display.kv>
                <:item key="Policy">retention.default</:item>
                <:item key="Sample"><%= @non_ascii %></:item>
              </UI.Display.kv>
            </UI.Overlay.popover>

            <UI.Overlay.dropdown id="storybook-dropdown">
              <:trigger>
                <span class="tl-button tl-button--secondary">Export actions</span>
              </:trigger>
              <span role="menuitem" aria-disabled="true" tabindex="-1" class="tl-link">Download CSV</span>
              <span role="menuitem" aria-disabled="true" tabindex="-1" class="tl-link">Download NDJSON</span>
            </UI.Overlay.dropdown>
          </UI.Display.cluster>

          <UI.Overlay.accordion id="storybook-accordion" title="Show Audit Action details">
            Actor, intent, and correlation details are grouped with the Audit Action.
          </UI.Overlay.accordion>

          <UI.Display.stack>
            <UI.Page.tabs>
              <:tab id="storybook-tab-action" controls="storybook-panel-action" active>Audit Action</:tab>
              <:tab id="storybook-tab-change" controls="storybook-panel-change">Audit Change</:tab>
              <:tab id="storybook-tab-actor" controls="storybook-panel-actor">Actor</:tab>
            </UI.Page.tabs>
            <div id="storybook-panel-action" role="tabpanel" aria-labelledby="storybook-tab-action">
              <%= Fixtures.sample("long_string") %>
            </div>
          </UI.Display.stack>

          <UI.Page.segmented_control aria-label="Theme support">
            <:segment active>Dark</:segment>
            <:segment>Light</:segment>
            <:segment>System</:segment>
          </UI.Page.segmented_control>
      </UI.Display.stack>
    </.threadline_preview>
    """
  end
end
