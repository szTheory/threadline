defmodule ThreadlinePhoenixWeb.Storybook.Primitives.ButtonStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.UI

  def doc do
    """
    Primitive variation groups

    Variation groups show interesting states without duplicating every theme/state combination.
    fixture provenance is explicit: ThreadlinePhoenixWeb.Storybook.Fixtures samples
    Threadline.OperatorSurface.StressFixtures through an allowlist.
    accessibility notes: icon buttons need an aria-label; link text names its destination;
    the spinner sits inside a role=status parent. Theme support is rendered through
    threadline_preview, .threadline-ui, and data-tl-theme.

    These static examples do not invoke host mutations or establish mounted authorization.

    Covered primitives: UI.button, UI.icon_button, UI.link, UI.badge, UI.alert,
    UI.divider, UI.spinner, UI.avatar, UI.card, UI.stack, UI.cluster, UI.page_header,
    UI.pager, and UI.stat_tile. Ugly cases covered: #{Enum.join(Fixtures.ugly_cases(), ", ")}.
    Scope decisions: D-182-08, D-182-10, D-182-13, D-182-15, D-182-16, D-182-17,
    D-182-23, D-182-24, and D-182-25.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :fixtures, Fixtures.component_assigns("primitives"))

    ~H"""
    <.threadline_preview theme="dark">
      <UI.Display.stack gap="section">
        <UI.Page.page_header title="Audit Transaction #4521">
          <:actions>
            <UI.Actions.button variant="primary"><%= @fixtures.button.primary_label %></UI.Actions.button>
            <UI.Actions.button variant="secondary" disabled><%= @fixtures.button.disabled_label %></UI.Actions.button>
          </:actions>
        </UI.Page.page_header>

        <UI.Display.cluster>
          <UI.Actions.button variant="primary">Open Audit Transaction</UI.Actions.button>
          <UI.Actions.button variant="secondary">Refresh Timeline</UI.Actions.button>
          <UI.Actions.button variant="danger">Confirm prune</UI.Actions.button>
          <UI.Actions.icon_button aria-label={@fixtures.icon_button.label}>Copy</UI.Actions.icon_button>
          <UI.Actions.link href={@fixtures.link.href}><%= @fixtures.link.label %></UI.Actions.link>
        </UI.Display.cluster>

        <UI.Display.divider />

        <UI.Display.cluster>
          <UI.Display.badge variant="info">info</UI.Display.badge>
          <UI.Display.badge variant="warning">warning</UI.Display.badge>
          <UI.Display.badge variant="danger">danger</UI.Display.badge>
          <UI.Display.badge variant="success">success</UI.Display.badge>
          <UI.Display.badge variant="neutral">neutral</UI.Display.badge>
        </UI.Display.cluster>

        <UI.Display.alert variant="warning">
          <%= @fixtures.alert.body %>
        </UI.Display.alert>

        <UI.Display.card>
          <:title>Audit Transaction #4521</:title>
          <UI.Display.stack>
            <p>Correlation details</p>
            <UI.Display.ref value={@fixtures.ref.value} kind="correlation" copy_label="Copy Audit Change reference" />
          </UI.Display.stack>
        </UI.Display.card>

        <UI.Display.cluster>
          <UI.Display.avatar
            src="data:image/gif;base64,R0lGODlhAQABAAAAACw="
            alt="Support operator avatar"
          />
          <div role="status" aria-live="polite">
            <UI.Display.spinner /> Loading Timeline Entry
          </div>
        </UI.Display.cluster>

        <UI.Display.stack>
          <UI.Display.stat_tile label={@fixtures.stat_tile.label} value={@fixtures.stat_tile.value} status="warning" />
          <UI.Page.pager
            shown={@fixtures.pager.shown}
            match_count={@fixtures.pager.match_count}
            has_older={@fixtures.pager.has_older}
            has_newer={@fixtures.pager.has_newer}
          />
        </UI.Display.stack>
      </UI.Display.stack>
    </.threadline_preview>
    """
  end
end
