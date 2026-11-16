defmodule ThreadlinePhoenixWeb.Storybook.Overlays.ModalStory do
  use PhoenixStorybook.Story, :component

  @moduledoc """
  An inert destructive-confirmation example. It starts closed so reviewers can inspect the
  trigger, open state, and close behavior independently.
  No retention action is connected to this preview.
  """

  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def function, do: &UI.Overlay.modal/1

  def aliases, do: [Threadline.OperatorSurface.UI]

  def imports do
    [{Wrapper, [threadline_preview: 1, preview_section: 1]}]
  end

  def template do
    """
    <.threadline_preview theme="dark">
      <.preview_section
        title="Destructive confirmation modal"
        description="An isolated, inert example of the permanent retention-prune confirmation."
      >
        <button
          type="button"
          class="tl-button tl-button--primary"
          phx-click={JS.push("psb-assign", value: %{variation_id: :default, show: true})}
        >
          Review prune confirmation
        </button>
      </.preview_section>
      <%= if @psb_variation_attrs[0][:show] do %>
        <.psb-variation/>
      <% end %>
    </.threadline_preview>
    """
  end

  def variations do
    long_id = Fixtures.sample("long_id")

    [
      %Variation{
        id: :default,
        description: "Open the modal to inspect its keyboard and focus behavior.",
        attributes: %{
          show: false,
          on_cancel: JS.push("psb-assign", value: %{variation_id: :default, show: false})
        },
        slots: [
          """
          <UI.Display.stack>
            <h2 id="modal-story-single-default-title" class="tl-detail-header__title">
              Prune retention window permanently?
            </h2>
            <p id="modal-story-single-default-description" class="tl-page__lede">
              Type default exactly. This static preview documents focus and keyboard expectations only.
            </p>
            <UI.Display.kv>
              <:item key="Audit Transaction">
                <UI.Display.ref value="#{long_id}" kind="correlation" copy_label="Copy inert modal reference" />
              </:item>
              <:item key="Consequence">Permanently deletes audit records older than the retention window.</:item>
            </UI.Display.kv>
            <label class="tl-label" for="storybook-prune-confirm">Confirmation text</label>
            <input
              id="storybook-prune-confirm"
              name="storybook_prune_confirm"
              value="default"
              class="tl-control"
              data-tl-initial-focus
            />
            <UI.Display.cluster justify="end">
              <button
                type="button"
                class="tl-button tl-button--secondary"
                phx-click={JS.push("psb-assign", value: %{variation_id: :default, show: false})}
              >
                Cancel
              </button>
              <button type="button" class="tl-button tl-button--danger">Prune records permanently</button>
            </UI.Display.cluster>
          </UI.Display.stack>
          """
        ]
      }
    ]
  end
end
