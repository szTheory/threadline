defmodule ThreadlinePhoenixWeb.Storybook.Groups.OperatorGroupsStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.UI

  def doc do
    """
    Recurring operator groups

    This page composes six operator groups from the explicit allowlist owned by
    ThreadlinePhoenixWeb.Storybook.Fixtures and Threadline.OperatorSurface.StressFixtures.
    The full design-system ledger remains a ratchet/projection source and is not
    generated into Storybook navigation. No mounted route or operator job owns these
    component-group samples; the Storybook route is `/dev/storybook/groups/operator_groups`.
    This curated documentation covers group.toolbar.current, group.data-panel.current,
    group.detail-header.current, group.modal-destructive.current, group.offline.current,
    and group.permission-denied.current.

    Story identities: group.toolbar.current, group.data-panel.current,
    group.detail-header.current, group.modal-destructive.current, group.offline.current,
    and group.permission-denied.current.
    This is fixture provenance, not a mounted route inventory.
    Fixture identities: #{Enum.map_join(["toolbar", "data_panel", "detail_header", "modal_destructive", "offline", "permission_denied"], ", ", fn key -> Fixtures.group_sample(key).fixture_key end)}.
    The modal interaction is documented separately at `/dev/storybook/overlays/modal`.
    This is a static component composition; it does not establish host routes,
    authorization, live queries, mounted focus, or mutation behavior.

    Accessibility notes: disabled controls need real disabled attributes, permission
    denied uses alert semantics, and reconnect state disables mutating affordances
    without replacing authorization checks. Theme support: threadline_preview renders
    .threadline-ui with data-tl-theme. Scope decisions: D-182-06, D-182-07, D-182-11,
    D-182-12, D-182-13, and D-182-20.
    """
  end

  def render(assigns) do
    groups = %{
      "toolbar" => Fixtures.group_sample("toolbar"),
      "data_panel" => Fixtures.group_sample("data_panel"),
      "detail_header" => Fixtures.group_sample("detail_header"),
      "modal_destructive" => Fixtures.group_sample("modal_destructive"),
      "offline" => Fixtures.group_sample("offline"),
      "permission_denied" => Fixtures.group_sample("permission_denied")
    }

    assigns =
      assigns
      |> assign(:groups, groups)
      |> assign(:long_id, Fixtures.sample("long_id"))
      |> assign(:stale, Fixtures.sample("stale"))
      |> assign(:pager, Fixtures.sample("pagination_boundary"))

    ~H"""
    <.threadline_preview theme="light">
      <UI.Display.stack gap="section">
          <UI.Page.toolbar>
            <UI.Form.field
              id="group-toolbar-filter"
              name="group_toolbar_filter"
              label="Filter Audit Actions"
              value="ticket.reopened"
              help_text={@groups["toolbar"].body}
            />
            <UI.Actions.button type="button" variant="primary">Apply filters</UI.Actions.button>
            <UI.Actions.button type="button" variant="secondary">Reset</UI.Actions.button>
          </UI.Page.toolbar>

          <UI.Page.detail_header title="Transaction detail group">
            <:metadata key="Audit Transaction">
              <UI.Display.ref value={@long_id} kind="correlation" copy_label="Copy grouped detail reference" />
            </:metadata>
            <:metadata key="Cases"><%= Enum.join(@groups["detail_header"].cases, ", ") %></:metadata>
            <:actions>
              <UI.Actions.button type="button" variant="secondary">Compare changes</UI.Actions.button>
            </:actions>
          </UI.Page.detail_header>

          <UI.Data.data_panel state={:ok} id="group-data-panel" as_of={@stale.as_of}>
            <:data>
              <UI.Data.data_table rows={[%{subject: "ticket:4521", action: "ticket.reopened", status: "warning"}]}>
                <:col :let={row} label="Subject"><%= row.subject %></:col>
                <:col :let={row} label="Action"><%= row.action %></:col>
                <:col :let={row} label="Status"><%= row.status %></:col>
              </UI.Data.data_table>
            </:data>
            <:pager>
              <UI.Page.pager
                shown={@pager.shown}
                match_count={@pager.match_count}
                has_older={@pager.has_older}
                has_newer={@pager.has_newer}
              />
            </:pager>
          </UI.Data.data_panel>

          <UI.Display.cluster>
            <UI.Display.card>
              <p><%= @groups["modal_destructive"].body %></p>
            </UI.Display.card>

            <UI.Data.data_state reason={:unauthorized} />
          </UI.Display.cluster>

          <UI.Display.alert variant="warning" data-tl-mutating>
            <UI.Overlay.reconnect_banner />
            <span><%= @groups["offline"].body %></span>
            <UI.Actions.button type="button" disabled>Retry while reconnecting</UI.Actions.button>
          </UI.Display.alert>
      </UI.Display.stack>
    </.threadline_preview>
    """
  end
end
