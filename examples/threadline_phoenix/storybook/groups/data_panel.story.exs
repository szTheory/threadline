defmodule ThreadlinePhoenixWeb.Storybook.Groups.DataPanelStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.UI

  def doc do
    sample = Fixtures.group_sample("data_panel")

    """
    Data Panel group

    The production Data Panel combines a populated table, the existing pager, and a
    separately labeled empty boundary. These examples were previously shown in both
    the Groups and Patterns galleries.

    Fixture identity: `#{sample.story_id}`; fixture key: `#{sample.fixture_key}`.
    No mounted product route or operator job is claimed. This static Storybook page
    does not query, paginate, refresh, or authorize host data.
    Accessibility: table headers and pager labels stay visible in each example.
    Theme support: Threadline's light and dark previews.
    """
  end

  def render(assigns) do
    assigns =
      assigns
      |> assign(:stale, Fixtures.sample("stale"))
      |> assign(:pager, Fixtures.sample("pagination_boundary"))

    ~H"""
    <.threadline_preview theme="light">
      <UI.Display.stack gap="section">
        <UI.Display.card>
          <UI.Data.data_panel state={:ok} id="group-data-panel" as_of={@stale.as_of}>
            <:data>
              <UI.Data.data_table
                rows={[
                  %{subject: "ticket:4521", action: "ticket.reopened", status: "warning"}
                ]}
              >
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
        </UI.Display.card>

        <UI.Display.card>
          <UI.Data.data_panel state={:empty} id="group-data-panel-empty" />
        </UI.Display.card>
      </UI.Display.stack>
    </.threadline_preview>
    """
  end
end
