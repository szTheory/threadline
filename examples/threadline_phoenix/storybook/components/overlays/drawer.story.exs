defmodule ThreadlinePhoenixWeb.Storybook.Components.Overlays.DrawerStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  @moduledoc """
  A local audit-filter preview. It starts closed and opens from its own trigger, so its production
  composition and local close controls can be reviewed without competing with another fixed layer.
  """

  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper
  alias PhoenixStorybook.Rendering.MarkdownRenderer

  def doc do
    %Doc{header: MarkdownRenderer.markdown_to_html("Open the drawer to refine the search.")}
  end

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Audit action filter drawer"),
      body:
        MarkdownRenderer.markdown_to_html("""
        This example uses the representative audit action value ticket.reopened.

        Mounted route filtering remains with the host activity screen. Apply filters and Cancel
        only close this preview; they do not filter host activity data.

        The last example opens without the slide-in animation.
        """)
    }
  end

  def function, do: &UI.Overlay.drawer/1

  def aliases, do: [Threadline.OperatorSurface.UI]

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    drawer_template(:default, "Open audit filters")
  end

  def variations do
    long_text = Fixtures.sample("long_string")

    [
      %Variation{
        id: :default,
        description:
          "Open the drawer to inspect the production filter field and local close controls.",
        attributes: %{
          show: false,
          on_cancel: JS.push("psb-assign", value: %{variation_id: :default, show: false})
        },
        slots: [
          drawer_slots(
            "default",
            "ticket.reopened",
            "Use the full dot-separated action name.",
            :default
          )
        ],
        template: drawer_template(:default, "Open audit filters")
      },
      %Variation{
        id: :long_content,
        description: "Open the filter drawer with a complete long Audit Action context example.",
        attributes: %{
          show: false,
          on_cancel: JS.push("psb-assign", value: %{variation_id: :long_content, show: false})
        },
        slots: [drawer_slots("long-content", "ticket.reopened", long_text, :long_content)],
        template: drawer_template(:long_content, "Open long audit filters")
      },
      %Variation{
        id: :immediate_motion,
        description: "Open a filter drawer that closes without the slide-out animation.",
        attributes: %{
          show: false,
          motion: :immediate,
          on_cancel: JS.push("psb-assign", value: %{variation_id: :immediate_motion, show: false})
        },
        slots: [
          drawer_slots(
            "immediate-motion",
            "ticket.reopened",
            "Use the full dot-separated action name.",
            :immediate_motion
          )
        ],
        template: drawer_template(:immediate_motion, "Open filters that close instantly")
      }
    ]
  end

  defp drawer_template(variation_id, trigger_label) do
    slug = variation_id |> to_string() |> String.replace("_", "-")

    """
    <.threadline_preview theme_mode="storybook" class="tl-storybook-contained-dialog tl-storybook-drawer-preview">
      <button
        type="button"
        class="tl-button tl-button--primary"
        aria-haspopup="dialog"
        aria-controls="drawer-story-single-#{slug}"
        phx-click={JS.push_focus() |> JS.push("psb-assign", value: %{variation_id: :#{variation_id}, show: true})}
      >
        #{trigger_label}
      </button>
      <%= if @psb_variation_attrs[0][:show] do %>
        <.psb-variation/>
      <% end %>
    </.threadline_preview>
    """
  end

  defp drawer_slots(prefix, value, help_text, variation_id) do
    action_id =
      case prefix do
        "default" -> "drawer-action"
        "long-content" -> "drawer-action-long"
        "immediate-motion" -> "drawer-action-immediate"
      end

    """
    <UI.Display.stack>
      <h2 id="drawer-story-single-#{prefix}-title" class="tl-detail-header__title">
        Audit filter drawer
      </h2>
      <p id="drawer-story-single-#{prefix}-description" class="tl-page__lede">
        Filter the activity list to matching audit actions.
      </p>
      <UI.Form.field
        id="#{action_id}"
        name="#{action_id}"
        label="Audit Action"
        value="#{value}"
        help_text="#{help_text}"
        data-tl-initial-focus
      />
      <UI.Display.cluster justify="end">
        <button type="button" class="tl-button tl-button--secondary" phx-click={JS.push("psb-assign", value: %{variation_id: :#{variation_id}, show: false})}>
          Cancel
        </button>
        <button type="button" class="tl-button tl-button--primary" phx-click={JS.push("psb-assign", value: %{variation_id: :#{variation_id}, show: false})}>
          Apply filters
        </button>
      </UI.Display.cluster>
    </UI.Display.stack>
    """
  end
end
