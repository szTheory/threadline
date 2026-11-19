defmodule ThreadlinePhoenixWeb.Storybook.Components.Overlays.ModalStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  @moduledoc """
  An inert destructive-confirmation example. It starts closed so reviewers can inspect the
  trigger, open state, and close behavior independently.
  No retention action is connected to this preview.
  """

  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper
  alias PhoenixStorybook.Rendering.MarkdownRenderer

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Destructive retention confirmation"),
      body:
        MarkdownRenderer.markdown_to_html("""
        This example uses the long_id audit reference from the Threadline sample fixtures.

        The mounted retention route owns authorization and deletion. The destructive button is
        intentionally unbound. Local open and close controls do not establish mounted focus or
        retention behavior.
        """)
    }
  end

  def function, do: &UI.Overlay.modal/1

  def aliases, do: [Threadline.OperatorSurface.UI]

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    modal_template(:default, "Review prune confirmation")
  end

  def variations do
    long_id = Fixtures.sample("long_id")
    long_text = Fixtures.sample("long_string")

    [
      %Variation{
        id: :default,
        description: "Open the modal to inspect the production confirmation and local controls.",
        note:
          "The destructive button is intentionally unbound. Escape, Cancel, and backdrop click are local preview controls; they do not establish mounted keyboard focus or retention behavior.",
        attributes: %{
          show: false,
          on_cancel: JS.push("psb-assign", value: %{variation_id: :default, show: false})
        },
        slots: [
          modal_slots(
            "default",
            long_id,
            "Permanently remove audit records older than the configured retention window.",
            "default"
          )
        ],
        template: modal_template(:default, "Review prune confirmation")
      },
      %Variation{
        id: :long_content,
        description:
          "Open the destructive confirmation with a complete long audit context example.",
        note:
          "The action remains inert. Escape, Cancel, and backdrop click stay local preview controls; mounted focus behavior is not represented.",
        attributes: %{
          show: false,
          on_cancel: JS.push("psb-assign", value: %{variation_id: :long_content, show: false})
        },
        slots: [modal_slots("long-content", long_id, long_text, "long_content")],
        template: modal_template(:long_content, "Review long prune confirmation")
      }
    ]
  end

  defp modal_template(variation_id, trigger_label) do
    """
    <.threadline_preview theme="dark">
      <button
        type="button"
        class="tl-button tl-button--primary"
        phx-click={JS.push("psb-assign", value: %{variation_id: :#{variation_id}, show: true})}
      >
        #{trigger_label}
      </button>
      <%= if @psb_variation_attrs[0][:show] do %>
        <.psb-variation/>
      <% end %>
    </.threadline_preview>
    """
  end

  defp modal_slots(prefix, long_id, consequence, variation_id) do
    confirm_id =
      if variation_id == "default",
        do: "storybook-prune-confirm",
        else: "storybook-prune-confirm-long"

    title =
      if variation_id == "default",
        do: "Prune retention window permanently?",
        else: "Review long audit context before pruning"

    """
    <UI.Display.stack>
      <h2 id="modal-story-single-#{prefix}-title" class="tl-detail-header__title">
        #{title}
      </h2>
      <p id="modal-story-single-#{prefix}-description" class="tl-page__lede">
        Permanently remove audit records older than the configured retention window.
      </p>
      <UI.Display.kv>
        <:item key="Audit Transaction">
          <UI.Display.ref value="#{long_id}" kind="correlation" copy_label="Copy audit transaction reference" />
        </:item>
        <:item key="Consequence">#{consequence}</:item>
      </UI.Display.kv>
      <label class="tl-label" for="#{confirm_id}">Confirmation text</label>
      <input id="#{confirm_id}" name="#{confirm_id}" value="default" class="tl-control" data-tl-initial-focus />
      <UI.Display.cluster justify="end">
        <button type="button" class="tl-button tl-button--secondary" phx-click={JS.push("psb-assign", value: %{variation_id: :#{variation_id}, show: false})}>
          Cancel
        </button>
        <button type="button" class="tl-button tl-button--danger">Prune records permanently</button>
      </UI.Display.cluster>
    </UI.Display.stack>
    """
  end
end
