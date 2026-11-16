defmodule ThreadlinePhoenixWeb.Storybook.Overlays.DrawerStory do
  use PhoenixStorybook.Story, :component

  @moduledoc """
  A static audit-filter drawer. It starts closed and opens from its own trigger, so its overlay
  and focus behavior can be reviewed without competing with another fixed layer.
  """

  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def function, do: &UI.Overlay.drawer/1

  def aliases, do: [Threadline.OperatorSurface.UI]

  def imports do
    [{Wrapper, [threadline_preview: 1, preview_section: 1]}]
  end

  def template do
    """
    <.threadline_preview theme="dark">
      <.preview_section
        title="Audit filter drawer"
        description="An isolated filter panel with its own trigger and dismissal controls."
      >
        <button
          type="button"
          class="tl-button tl-button--primary"
          phx-click={JS.push("psb-assign", value: %{show: true})}
        >
          Open audit filters
        </button>
      </.preview_section>
      <%= if @psb_variation_attrs[0][:show] do %>
        <.psb-variation/>
      <% end %>
    </.threadline_preview>
    """
  end

  def variations do
    [
      %Variation{
        id: :default,
        description: "Open the drawer to inspect focus entry and dismissal behavior.",
        attributes: %{
          show: false,
          on_cancel: JS.push("psb-assign", value: %{variation_id: :default, show: false})
        },
        slots: [
          """
          <UI.Display.stack>
            <h2 id="drawer-story-single-default-title" class="tl-detail-header__title">
              Audit filter drawer
            </h2>
            <p id="drawer-story-single-default-description" class="tl-page__lede">
              Review focus and dismissal behavior in this isolated drawer preview.
            </p>
            <UI.Form.field
              id="drawer-action"
              name="drawer_action"
              label="Audit Action"
              value="ticket.reopened"
              help_text="Use Apply filters or Cancel to close this preview."
            />
            <UI.Display.cluster justify="end">
              <button
                type="button"
                class="tl-button tl-button--secondary"
                phx-click={JS.push("psb-assign", value: %{variation_id: :default, show: false})}
              >
                Cancel
              </button>
              <button
                type="button"
                class="tl-button tl-button--primary"
                phx-click={JS.push("psb-assign", value: %{variation_id: :default, show: false})}
              >
                Apply filters
              </button>
            </UI.Display.cluster>
          </UI.Display.stack>
          """
        ]
      }
    ]
  end
end
