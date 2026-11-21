defmodule ThreadlinePhoenixWeb.Storybook.Wrapper do
  @moduledoc false

  use Phoenix.Component

  @doc false
  attr(:theme, :string, default: "dark", values: ~w(dark light system))
  attr(:theme_mode, :string, default: "fixed", values: ~w(fixed storybook))
  attr(:surface, :string, default: "theme", values: ~w(theme transparent))
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  def threadline_preview(assigns) do
    ~H"""
    <div
      class="threadline-ui"
      data-tl-theme={if @theme_mode == "storybook", do: "storybook", else: @theme}
      data-threadline-theme-mode={@theme_mode}
      data-threadline-preview-surface={@surface}
      data-threadline-storybook-preview="true"
    >
      <Threadline.OperatorSurface.Style.css />
      <div class={["tl-storybook-preview", @class]} data-threadline-preview-container="true" {@rest}>
        <%= render_slot(@inner_block) %>
      </div>
    </div>
    """
  end
end
