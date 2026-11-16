defmodule ThreadlinePhoenixWeb.Storybook.Overlays.DisclosuresStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.UI

  def doc do
    """
    Static examples for non-modal overlays and disclosure controls. Full-screen modal and drawer
    examples live in separate stories so a fixed layer cannot cover the rest of this page.
    Fixture provenance: examples use the curated Storybook fixtures. Accessibility notes:
    disclosure state stays connected to its trigger, and keyboard focus remains visible.
    """
  end

  def render(assigns) do
    assigns =
      assigns
      |> assign(:non_ascii, Fixtures.sample("non_ascii"))
      |> assign(:stale, Fixtures.sample("stale"))

    ~H"""
    <.threadline_preview theme="dark">
      <.preview_section title="Overlay and disclosure contracts" description="Static examples for non-modal overlays and expandable controls.">
        <UI.Display.stack gap="section">
          <UI.Display.alert variant="info">
            Destructive modal and filter drawer previews are isolated in their own stories. This page keeps toast,
            tooltip, popover, dropdown, accordion, tabs, and segmented-control examples in normal document flow.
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
              <a href="/audit/exports" role="menuitem" class="tl-link">Download CSV</a>
              <a href="/audit/exports" role="menuitem" class="tl-link">Download NDJSON</a>
            </UI.Overlay.dropdown>
          </UI.Display.cluster>

          <UI.Overlay.accordion id="storybook-accordion" title="Keyboard contract">
            Disclosure state is announced through aria-expanded and the panel remains tied to the trigger.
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
      </.preview_section>
    </.threadline_preview>
    """
  end
end
