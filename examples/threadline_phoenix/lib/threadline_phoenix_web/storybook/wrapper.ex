defmodule ThreadlinePhoenixWeb.Storybook.Wrapper do
  @moduledoc false

  use Phoenix.Component

  @doc false
  attr(:theme, :string, default: "dark", values: ~w(dark light system))
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  def threadline_preview(assigns) do
    ~H"""
    <div class="threadline-ui" data-tl-theme={@theme} data-threadline-storybook-preview="true">
      <Threadline.OperatorSurface.Style.css />
      <div class={["tl-storybook-preview", @class]} data-threadline-preview-container="true" {@rest}>
        <%= render_slot(@inner_block) %>
      </div>
    </div>
    """
  end
end
