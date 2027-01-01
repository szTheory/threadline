defmodule ThreadlinePhoenixWeb.Storybook.Components.Overlays.ToastStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc, do: nil

  def source_doc do
    """
    The two toasts the product raises, both after a copy. Each closes on its own, so neither
    has a title or a Close button.

    [Clipboard feedback](/dev/storybook/groups/clipboard_feedback) shows them pinned open and
    after copying a value.
    """
  end

  def function, do: &UI.Overlay.toast/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  # Storybook gives every preview an id. A toast with one draws a Close button, which the
  # clipboard toasts do not have, so the template takes the id away again.
  def template do
    """
    <.threadline_preview theme_mode="storybook" class="tl-storybook-toast">
      <.psb-variation id={nil} />
    </.threadline_preview>
    """
  end

  def variations do
    [
      %Variation{
        id: :success,
        description: "A value was copied",
        attributes: %{kind: "success", class: "tl-copy-toast"},
        slots: ["Copied to clipboard"]
      },
      %Variation{
        id: :error,
        description: "The browser refused the copy",
        attributes: %{kind: "error", class: "tl-copy-toast"},
        slots: ["Copy failed. Select the value and copy it manually."]
      }
    ]
  end
end
