defmodule ThreadlinePhoenixWeb.Storybook.Foundations.IndexStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.UI

  def doc do
    """
    Foundation rules

    Tokens, theme lanes, typography, density, radius, focus, and motion rules for component review.

    fixture provenance: representative values come from ThreadlinePhoenixWeb.Storybook.Fixtures,
    which samples Threadline.OperatorSurface.StressFixtures through an explicit allowlist.
    accessibility, theme support, and ugly-data coverage are noted per D-182-13, D-182-14,
    D-182-16, D-182-17, D-182-18, D-182-23, D-182-24, and D-182-25.

    Ugly cases covered: #{Enum.join(Fixtures.ugly_cases(), ", ")}.
    Preview contract: threadline_preview renders .threadline-ui with data-tl-theme.
    These static examples document visual contracts; they do not read active host settings.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :fixtures, Fixtures.component_assigns("foundations"))

    ~H"""
    <.threadline_preview theme="dark">
      <UI.Page.page_header title="Follow what happened">
      </UI.Page.page_header>

      <UI.Display.stack gap="section">
        <UI.Display.card>
          <:title>Recent audit activity</:title>
          <UI.Display.stack>
            <%= for theme <- @fixtures.themes do %>
              <.threadline_preview theme={theme}>
                <UI.Display.alert variant="info">
                  Audit history is available for this workspace.
                </UI.Display.alert>
              </.threadline_preview>
            <% end %>
          </UI.Display.stack>
        </UI.Display.card>

        <UI.Display.card>
          <:title>Audit change details</:title>
          <p data-testid="foundation-body-sample">
            A support operator reopened ticket:4521 after reviewing the history.
          </p>
          <UI.Display.cluster>
            <UI.Display.badge variant="success">Recorded</UI.Display.badge>
          </UI.Display.cluster>
          <UI.Display.kv>
            <:item key="Actor">Support operator</:item>
            <:item key="Action">ticket.reopened</:item>
            <:item key="Correlation"><code><%= @fixtures.typography_sample %></code></:item>
          </UI.Display.kv>
        </UI.Display.card>
      </UI.Display.stack>
    </.threadline_preview>
    """
  end
end
