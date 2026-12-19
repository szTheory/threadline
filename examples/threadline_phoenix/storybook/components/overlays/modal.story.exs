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
        MarkdownRenderer.markdown_to_html(
          "A modal primitive: a standard dialog, a long-content boundary, and a confirmation error."
        )
    }
  end

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Destructive retention confirmation"),
      body:
        MarkdownRenderer.markdown_to_html("""
        States: happy path, long-content boundary, and confirmation error.

        This example uses the long_id audit reference from the Threadline sample fixtures.

        The mounted retention route owns authorization and deletion. The destructive button is
        intentionally unbound. The production dialog manages focus while open; these local controls
        do not invoke the mounted retention action.
        """)
    }
  end

  def function, do: &UI.Overlay.modal/1
  def layout, do: :two_columns

  def aliases, do: [Threadline.OperatorSurface.UI]

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    modal_template(:default, "Open standard dialog")
  end

  def variations do
    long_id = Fixtures.sample("long_id")
    long_text = Fixtures.sample("long_string")

    [
      %Variation{
        id: :default,
        description: "Happy path: standard dialog",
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
        template: modal_template(:default, "Open standard dialog")
      },
      %Variation{
        id: :long_content,
        description: "Boundary: long content",
        attributes: %{
          show: false,
          on_cancel: JS.push("psb-assign", value: %{variation_id: :long_content, show: false})
        },
        slots: [modal_slots("long-content", long_id, long_text, "long_content")],
        template: modal_template(:long_content, "Open long dialog")
      },
      %Variation{
        id: :confirmation_error,
        description: "Error: confirmation mismatch",
        attributes: %{
          show: false,
          on_cancel:
            JS.push("psb-assign", value: %{variation_id: :confirmation_error, show: false})
        },
        slots: [
          modal_slots(
            "error",
            long_id,
            "This action cannot be undone.",
            "confirmation_error"
          )
        ],
        template: modal_template(:confirmation_error, "Open dialog with error")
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
      case variation_id do
        "default" -> "storybook-prune-confirm"
        "long_content" -> "storybook-prune-confirm-long"
        "confirmation_error" -> "storybook-prune-confirm-error"
      end

    title =
      if variation_id == "long_content",
        do: "Review long audit context before pruning",
        else: "Prune retention window permanently?"

    input_attrs =
      if variation_id == "confirmation_error",
        do: ~s(aria-invalid="true" value="wrong" aria-describedby="#{confirm_id}-error"),
        else: ""

    error_alert =
      if variation_id == "confirmation_error",
        do:
          ~s(<UI.Display.alert variant="error" id="#{confirm_id}-error">The confirmation does not match. Type default to continue.</UI.Display.alert>),
        else: ""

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
      <input id="#{confirm_id}" name="#{confirm_id}" type="text" placeholder="default" autocomplete="off" class="tl-control" #{input_attrs} />
      #{error_alert}
      <UI.Display.cluster justify="end">
        <button type="button" class="tl-button tl-button--secondary" phx-click={JS.push("psb-assign", value: %{variation_id: :#{variation_id}, show: false})}>
          Cancel
        </button>
        <button type="button" class="tl-button tl-button--danger">Prune records permanently</button>
      </UI.Display.cluster>
    </UI.Display.stack>
    """
  end

  defp modal_context(variation_id, _reference, consequence)
       when variation_id in ["default", "confirmation_error"] do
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
