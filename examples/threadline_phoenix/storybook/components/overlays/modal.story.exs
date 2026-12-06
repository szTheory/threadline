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
      header:
        MarkdownRenderer.markdown_to_html("Open the confirmation to review a retention action.")
    }
  end

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Destructive retention confirmation"),
      body:
        MarkdownRenderer.markdown_to_html("""
        This example uses the long_id audit reference from the Threadline sample fixtures.

        The mounted retention route owns authorization and deletion. The destructive button is
        intentionally unbound. The production dialog manages focus while open; these local controls
        do not invoke the mounted retention action.
        """)
    }
  end

  def function, do: &UI.Overlay.modal/1
  def layout, do: :one_column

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
        description: "Open the retention confirmation",
        attributes: %{
          show: false,
          on_cancel: JS.push("psb-assign", value: %{variation_id: :default, show: false})
        },
        slots: [
          modal_slots(
            "default",
            long_id,
            "This action cannot be undone.",
            "default"
          )
        ],
        template: modal_template(:default, "Review prune confirmation")
      },
      %Variation{
        id: :long_content,
        description:
          "Open the destructive confirmation with a complete long audit context example.",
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
    slug = variation_id |> to_string() |> String.replace("_", "-")

    """
    <.threadline_preview theme_mode="storybook" class="tl-storybook-contained-dialog">
      <button
        type="button"
        class="tl-button tl-button--primary"
        aria-haspopup="dialog"
        aria-controls="modal-story-single-#{slug}"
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
      <h2
        id="modal-story-single-#{prefix}-title"
        class="tl-detail-header__title"
        tabindex="-1"
        data-tl-initial-focus
      >
        #{title}
      </h2>
      <p id="modal-story-single-#{prefix}-description" class="tl-page__lede">
        Permanently remove audit records older than the configured retention window.
      </p>
      #{modal_context(variation_id, long_id, consequence)}
      <label class="tl-label" for="#{confirm_id}">Type default to confirm</label>
      <input id="#{confirm_id}" name="#{confirm_id}" type="text" placeholder="default" autocomplete="off" class="tl-control" />
      <UI.Display.cluster justify="end">
        <button type="button" class="tl-button tl-button--secondary" phx-click={JS.push("psb-assign", value: %{variation_id: :#{variation_id}, show: false})}>
          Cancel
        </button>
        <button type="button" class="tl-button tl-button--danger">Prune records permanently</button>
      </UI.Display.cluster>
    </UI.Display.stack>
    """
  end

  defp modal_context("default", _reference, consequence) do
    """
    <p class="tl-page__lede">#{consequence}</p>
    """
  end

  defp modal_context(_variation, reference, consequence) do
    """
    <UI.Display.stack>
      <UI.Display.ref value="#{reference}" kind="correlation" copy_label="Copy audit transaction reference" />
      <p class="tl-page__lede">#{consequence}</p>
    </UI.Display.stack>
    """
  end
end
