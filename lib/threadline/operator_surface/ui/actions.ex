if Code.ensure_loaded?(Phoenix.Component) do
  defmodule Threadline.OperatorSurface.UI.Actions do
    @moduledoc false
    use Phoenix.Component
    import Phoenix.Component, except: [link: 1]
    alias Threadline.OperatorSurface.Components.Icon

    @doc false
    attr(:type, :string, default: "button")
    attr(:class, :any, default: nil)

    attr(:variant, :string,
      default: "secondary",
      values: ~w(primary secondary danger ghost icon)
    )

    attr(:compact, :boolean, default: false)
    attr(:icon, :atom, default: nil)
    attr(:rest, :global, include: ~w(id disabled form name value phx-disable-with))
    slot(:inner_block, required: true)

    def button(assigns) do
      ~H"""
      <button
        type={@type}
        class={[
          "tl-button",
          "tl-button--#{@variant}",
          @compact && "tl-button--compact",
          @class
        ]}
        {@rest}
      >
        <%= if @icon do %>
          <Icon.icon name={@icon} class="tl-button__icon" />
          <span class="tl-button__label">{render_slot(@inner_block)}</span>
        <% else %>
          {render_slot(@inner_block)}
        <% end %>
      </button>
      """
    end

    @doc false
    attr(:icon, :atom, default: nil)
    attr(:controls, :string, default: nil)
    attr(:expanded, :boolean, default: nil)
    attr(:dialog, :boolean, default: false)
    attr(:class, :any, default: nil)
    attr(:rest, :global, include: ~w(id disabled))
    slot(:inner_block, required: true)

    def disclosure_button(assigns) do
      ~H"""
      <.button
        variant="ghost"
        icon={if is_boolean(@expanded), do: :chevron_down, else: @icon}
        class={["tl-disclosure-button", @class]}
        aria-controls={@controls}
        aria-expanded={if is_boolean(@expanded), do: to_string(@expanded)}
        aria-haspopup={if @dialog, do: "dialog"}
        {@rest}
      >
        {render_slot(@inner_block)}
      </.button>
      """
    end

    @doc false
    attr(:class, :any, default: nil)
    attr(:rest, :global, include: ~w(id disabled form name value phx-disable-with))
    slot(:inner_block, required: true)

    def icon_button(assigns) do
      ~H"""
      <button
        type="button"
        class={[
          "tl-button",
          "tl-button--icon",
          @class
        ]}
        {@rest}
      >
        <%= render_slot(@inner_block) %>
      </button>
      """
    end

    @doc false
    attr(:navigate, :string, default: nil)
    attr(:patch, :string, default: nil)
    attr(:href, :string, default: nil)
    attr(:class, :any, default: nil)
    attr(:variant, :string, default: "deep", values: ~w(back deep))
    attr(:rest, :global)
    slot(:inner_block, required: true)

    def link(assigns) do
      ~H"""
      <Phoenix.Component.link
        navigate={@navigate}
        patch={@patch}
        href={@href}
        class={[
          "tl-link",
          @variant && "tl-link--#{@variant}",
          @class
        ]}
        {@rest}
      >
        <%= render_slot(@inner_block) %>
      </Phoenix.Component.link>
      """
    end
  end
end
