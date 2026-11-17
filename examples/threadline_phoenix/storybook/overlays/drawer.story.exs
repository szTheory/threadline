defmodule ThreadlinePhoenixWeb.Storybook.Overlays.DrawerStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  @moduledoc """
  A local audit-filter preview. It starts closed and opens from its own trigger, so its production
  composition and local close controls can be reviewed without competing with another fixed layer.
  """

  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper
  alias PhoenixStorybook.Rendering.MarkdownRenderer

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Audit action filter drawer"),
      body:
        MarkdownRenderer.markdown_to_html("""
        This example uses the representative audit action value ticket.reopened.

        Mounted route filtering remains with the host activity screen. Apply filters and Cancel
        only close this preview; they do not filter host data or establish mounted focus behavior.
        """)
    }
  end

  def function, do: &UI.Overlay.drawer/1

  def aliases, do: [Threadline.OperatorSurface.UI]

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme="dark">
      <button
        type="button"
        class="tl-button tl-button--primary"
        phx-click={JS.push("psb-assign", value: %{show: true})}
      >
        Open audit filters
      </button>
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
        description:
          "Open the drawer to inspect the production filter field and local close controls.",
        note:
          "Apply filters and Cancel only close this preview; they do not filter host data or establish mounted focus behavior.",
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
              Filter the activity list to matching audit actions.
            </p>
            <UI.Form.field
              id="drawer-action"
              name="drawer_action"
              label="Audit Action"
              value="ticket.reopened"
              help_text="Filter the activity list to matching audit actions."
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
