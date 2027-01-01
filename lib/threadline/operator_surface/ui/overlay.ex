if Code.ensure_loaded?(Phoenix.Component) do
  defmodule Threadline.OperatorSurface.UI.Overlay do
    @moduledoc false
    use Phoenix.Component
    alias Phoenix.LiveView.JS
    alias Threadline.OperatorSurface.Components.Icon
    alias Threadline.OperatorSurface.UI.Actions

    @doc false
    attr(:id, :string, required: true)
    attr(:show, :boolean, default: false)
    attr(:on_cancel, JS, default: %JS{})
    attr(:static_preview, :boolean, default: false)
    attr(:class, :any, default: nil)
    attr(:rest, :global)
    slot(:inner_block, required: true)

    def modal(assigns) do
      ~H"""
      <div
      id={@id}
      phx-mounted={@show && !@static_preview && show_modal(@id)}
      phx-remove={unless @static_preview, do: JS.exec("data-tl-hide", to: "##{@id}")}
      data-tl-hide={unless @static_preview, do: hide_modal(@id)}
      data-tl-cancel={unless @static_preview, do: hide_modal(@on_cancel, @id)}
      class={[
        "tl-modal-container",
        if(!@show, do: "hidden"),
        if(@show, do: "tl-overlay-visible")
      ]}
      {@rest}
      >
      <div
        id={"#{@id}-bg"}
        class="tl-modal-scrim"
        aria-hidden="true"
        phx-click={unless @static_preview, do: JS.exec("data-tl-cancel", to: "##{@id}.tl-overlay-visible")}
      />
      <.modal_frame id={@id} static_preview={@static_preview}>
        <div
          id={"#{@id}-content"}
          class={["tl-modal", @class, if(@show, do: "tl-overlay-visible")]}
          tabindex={unless @static_preview, do: "-1"}
          phx-window-keydown={unless @static_preview, do: JS.exec("data-tl-cancel", to: "##{@id}.tl-overlay-visible:focus-within:not(:has([role=menu]:focus-within))")}
          phx-key={unless @static_preview, do: "escape"}
        >
          <%= render_slot(@inner_block) %>
        </div>
      </.modal_frame>
      </div>
      """
    end

    attr(:id, :string, required: true)
    attr(:static_preview, :boolean, required: true)
    slot(:inner_block, required: true)

    defp modal_frame(assigns) do
      ~H"""
      <%= if @static_preview do %>
        <div id={"#{@id}-focus"} class="tl-modal-wrapper" role="dialog" aria-labelledby={"#{@id}-title"} aria-describedby={"#{@id}-description"}>
          {render_slot(@inner_block)}
        </div>
      <% else %>
        <.focus_wrap id={"#{@id}-focus"} class="tl-modal-wrapper" aria-labelledby={"#{@id}-title"} aria-describedby={"#{@id}-description"} role="dialog" aria-modal="true">
          {render_slot(@inner_block)}
        </.focus_wrap>
      <% end %>
      """
    end

    @doc false
    def show_modal(js \\ %JS{}, id) do
      js
      |> JS.add_class("tl-overlay-visible", to: "##{id}")
      |> JS.add_class("tl-overlay-visible", to: "##{id}-content")
      |> JS.show(
        to: "##{id}",
        time: 180,
        transition: {"tl-fade-in", "opacity-0", "opacity-100"}
      )
      |> JS.show(
        to: "##{id}-content",
        time: 180,
        transition: {"tl-rise-in", "opacity-0 translate-y-4", "opacity-100 translate-y-0"}
      )
      |> JS.add_class("overflow-hidden", to: "body")
      |> JS.focus(to: "##{id}-content")
      |> JS.focus_first(to: "##{id}-content")
      |> JS.focus(to: "##{id} [data-tl-initial-focus]")
    end

    @doc false
    def hide_modal(js \\ %JS{}, id) do
      js
      |> JS.hide(
        to: "##{id}-content",
        time: 180,
        transition: {"tl-rise-out", "opacity-100 translate-y-0", "opacity-0 translate-y-4"}
      )
      |> JS.hide(
        to: "##{id}",
        time: 180,
        transition: {"tl-fade-out", "opacity-100", "opacity-0"}
      )
      |> JS.remove_class("overflow-hidden", to: "body")
      |> JS.remove_class("tl-overlay-visible", to: "##{id}")
      |> JS.remove_class("tl-overlay-visible", to: "##{id}-content")
      |> JS.focus(to: "#tl-main")
      |> JS.pop_focus()
    end

    @doc false
    attr(:id, :string, required: true)
    attr(:show, :boolean, default: false)
    attr(:on_cancel, JS, default: %JS{})
    attr(:motion, :atom, values: [:standard, :immediate], default: :standard)
    attr(:static_preview, :boolean, default: false)
    attr(:class, :any, default: nil)
    attr(:rest, :global)
    slot(:inner_block, required: true)

    def drawer(assigns) do
      ~H"""
      <div
      id={@id}
      phx-mounted={@show && !@static_preview && show_drawer_for_motion(@id, @motion)}
      phx-remove={unless @static_preview, do: JS.exec("data-tl-hide", to: "##{@id}")}
      data-tl-hide={unless @static_preview, do: hide_drawer_for_motion(@id, @motion)}
      data-tl-cancel={unless @static_preview, do: cancel_drawer_for_motion(@on_cancel, @id, @motion)}
      class={[
        "tl-drawer-container",
        if(!@show, do: "hidden"),
        if(@show, do: "tl-overlay-visible")
      ]}
      {@rest}
      >
      <div
        id={"#{@id}-bg"}
        class="tl-drawer-scrim"
        aria-hidden="true"
        phx-click={unless @static_preview, do: JS.exec("data-tl-cancel", to: "##{@id}.tl-overlay-visible")}
      />
      <.drawer_frame id={@id} static_preview={@static_preview}>
        <div
          id={"#{@id}-content"}
          class={["tl-drawer", @class, if(@show, do: "tl-overlay-visible")]}
          tabindex={unless @static_preview, do: "-1"}
          phx-window-keydown={unless @static_preview, do: JS.exec("data-tl-cancel", to: "##{@id}.tl-overlay-visible:focus-within:not(:has([role=menu]:focus-within))")}
          phx-key={unless @static_preview, do: "escape"}
        >
          <%= render_slot(@inner_block) %>
        </div>
      </.drawer_frame>
      </div>
      """
    end

    attr(:id, :string, required: true)
    attr(:static_preview, :boolean, required: true)
    slot(:inner_block, required: true)

    defp drawer_frame(assigns) do
      ~H"""
      <%= if @static_preview do %>
        <div id={"#{@id}-focus"} class="tl-drawer-wrapper" role="dialog" aria-labelledby={"#{@id}-title"} aria-describedby={"#{@id}-description"}>
          {render_slot(@inner_block)}
        </div>
      <% else %>
        <.focus_wrap id={"#{@id}-focus"} class="tl-drawer-wrapper" role="dialog" aria-modal="true" aria-labelledby={"#{@id}-title"} aria-describedby={"#{@id}-description"}>
          {render_slot(@inner_block)}
        </.focus_wrap>
      <% end %>
      """
    end

    @doc false
    def show_drawer(js \\ %JS{}, id) do
      js
      |> JS.add_class("tl-overlay-visible", to: "##{id}")
      |> JS.add_class("tl-overlay-visible", to: "##{id}-content")
      |> JS.show(
        to: "##{id}",
        time: 180,
        transition: {"tl-fade-in", "opacity-0", "opacity-100"}
      )
      |> JS.show(
        to: "##{id}-content",
        time: 180,
        transition: {"tl-slide-in-right", "translate-x-full", "translate-x-0"}
      )
      |> JS.add_class("overflow-hidden", to: "body")
      |> JS.focus(to: "##{id}-content")
      |> JS.focus_first(to: "##{id}-content")
      |> JS.focus(to: "##{id} [data-tl-initial-focus]")
    end

    defp show_drawer_for_motion(id, :immediate), do: show_drawer_immediately(id)
    defp show_drawer_for_motion(id, _motion), do: show_drawer(id)

    defp show_drawer_immediately(js \\ %JS{}, id) do
      js
      |> JS.add_class("tl-overlay-visible", to: "##{id}")
      |> JS.add_class("tl-overlay-visible", to: "##{id}-content")
      |> JS.show(to: "##{id}")
      |> JS.show(to: "##{id}-content")
      |> JS.add_class("overflow-hidden", to: "body")
      |> JS.focus(to: "##{id}-content")
      |> JS.focus_first(to: "##{id}-content")
      |> JS.focus(to: "##{id} [data-tl-initial-focus]")
    end

    defp hide_drawer_for_motion(id, :immediate), do: hide_drawer_immediately(id)
    defp hide_drawer_for_motion(id, _motion), do: hide_drawer(id)

    defp cancel_drawer_for_motion(js, _id, :immediate), do: js
    defp cancel_drawer_for_motion(js, id, _motion), do: hide_drawer(js, id)

    defp hide_drawer_immediately(id) do
      %JS{}
      |> JS.hide(to: "##{id}-content")
      |> JS.hide(to: "##{id}")
      |> JS.remove_class("overflow-hidden", to: "body")
      |> JS.remove_class("tl-overlay-visible", to: "##{id}")
      |> JS.remove_class("tl-overlay-visible", to: "##{id}-content")
      |> JS.focus(to: "#tl-main")
      |> JS.pop_focus()
    end

    @doc false
    def hide_drawer(js \\ %JS{}, id) do
      js
      |> JS.hide(
        to: "##{id}-content",
        time: 180,
        transition: {"tl-slide-out-right", "translate-x-0", "translate-x-full"}
      )
      |> JS.hide(
        to: "##{id}",
        time: 180,
        transition: {"tl-fade-out", "opacity-100", "opacity-0"}
      )
      |> JS.remove_class("overflow-hidden", to: "body")
      |> JS.remove_class("tl-overlay-visible", to: "##{id}")
      |> JS.remove_class("tl-overlay-visible", to: "##{id}-content")
      |> JS.focus(to: "#tl-main")
      |> JS.pop_focus()
    end

    @doc false
    attr(:id, :string,
      default: nil,
      doc: "LiveView toast ID. Omit for clipboard feedback templates."
    )

    attr(:kind, :string, default: "info", values: ~w(info success warning error))
    attr(:title, :string, default: nil)
    attr(:show_on_mount, :boolean, default: true)
    attr(:class, :any, default: nil)
    attr(:rest, :global)
    slot(:inner_block, required: true)

    def toast(assigns) do
      {icon, label, role} = toast_semantics(assigns.kind)
      assigns = assign(assigns, icon: icon, severity_label: label, message_role: role)

      ~H"""
      <div
      id={@id}
      class={["tl-toast", "tl-toast--#{@kind}", @class]}
      phx-mounted={@id && @show_on_mount && show_toast(@id)}
      style={if !@show_on_mount, do: "display: none"}
      data-tl-dismiss={@id && hide_toast(@id)}
      phx-window-keydown={@id && JS.exec("data-tl-dismiss", to: "##{@id}.tl-overlay-visible:focus-within")}
      phx-key={@id && "escape"}
      {@rest}
      >
      <Icon.icon name={@icon} class="tl-toast__icon" />
      <div class="tl-toast__message" role={@message_role}>
        <span class="tl-sr-only">{@severity_label}:</span>
        <div :if={@title} class="tl-toast__title">{@title}</div>
        <div class="tl-toast__body">{render_slot(@inner_block)}</div>
      </div>
      <Actions.icon_button :if={@id} class="tl-button--ghost tl-toast__close" aria-label="Close" phx-click={hide_toast(@id)}>
        <Icon.icon name={:close} />
      </Actions.icon_button>
      </div>
      """
    end

    @doc false
    def clipboard_toast_templates(assigns) do
      ~H"""
      <template :for={kind <- ~w(success error)} data-tl-copy-toast-template={kind}>
        <.toast kind={kind} class="tl-copy-toast">
          <span data-tl-copy-message></span>
        </.toast>
      </template>
      """
    end

    defp toast_semantics("success"), do: {:success, "Success", "status"}
    defp toast_semantics("warning"), do: {:warning, "Warning", "alert"}
    defp toast_semantics("error"), do: {:error, "Error", "alert"}
    defp toast_semantics(_), do: {:info, "Information", "status"}

    @doc false
    # Toast fade-up entrance (Open Question 3): the same rise utility classes the
    # modal uses, token-synced via explicit time:. Manual/phx-click dismiss only —
    # no auto-dismiss (out of scope).
    def show_toast(js \\ %JS{}, id) do
      js
      |> JS.add_class("tl-overlay-visible", to: "##{id}")
      |> JS.show(
        to: "##{id}",
        display: "flex",
        time: 180,
        transition: {"tl-rise-in", "opacity-0 translate-y-4", "opacity-100 translate-y-0"}
      )
    end

    @doc false
    def hide_toast(js \\ %JS{}, id) do
      js
      |> JS.hide(
        to: "##{id}",
        time: 180,
        transition: {"tl-fade-out", "opacity-100", "opacity-0"}
      )
      |> JS.remove_class("tl-overlay-visible", to: "##{id}")
      |> JS.focus(
        to:
          ".tl-drawer.tl-overlay-visible [data-tl-initial-focus], .tl-modal.tl-overlay-visible [data-tl-initial-focus]"
      )
    end

    @doc false
    # Reconnect / offline banner verified against LiveView's real lifecycle classes. A
    # calm, transient `role="status"` strip rendered at the shell level. It is
    # hidden by default and revealed PURELY in CSS while the `[data-phx-main]`
    # container carries LiveView lifecycle classes; `.threadline-ui` is the scoped
    # descendant shell the selector enters. Zero new JS, zero new deps, CSP-clean —
    # it rides phoenix_live_view's own client-applied connection classes, so it
    # catches a dropped socket mid-session (unlike a mount-time `connected?/1`
    # assign).
    #
    # Mutating controls elsewhere in the shell carry `data-tl-mutating` so the paired
    # CSS disables them (pointer-events + dimming) while disconnected. Because
    # `pointer-events:none` is an affordance, not enforcement, so mutating
    # LINKS (which cannot take HTML `disabled`) must ALSO set `aria-disabled="true"`
    # and `tabindex="-1"` so keyboard/SR users are not stranded on a dead control,
    # e.g.:
    #
    #     <.button data-tl-mutating>Permanently delete</.button>
    #     <a href={~p"/..."} data-tl-mutating aria-disabled="true" tabindex="-1">Re-run</a>
    attr(:class, :any, default: nil)
    attr(:rest, :global)

    def reconnect_banner(assigns) do
      ~H"""
      <div class={["tl-reconnect-banner", @class]} role="status" {@rest}>
        <div class="tl-reconnect-banner__lost">
          <Icon.icon name={:cloud_off} class="tl-reconnect-banner__icon" />
          <p><strong>Connection lost.</strong> Data may be out of date. Actions are paused.</p>
        </div>
        <div class="tl-reconnect-banner__reconnecting">
          <Icon.icon name={:refresh} class="tl-reconnect-banner__icon" />
          <p><strong>Reconnecting.</strong> Actions resume after the data refreshes.</p>
        </div>
      </div>
      """
    end

    @doc false
    attr(:id, :string, required: true)
    attr(:class, :any, default: nil)
    attr(:rest, :global)
    slot(:trigger, required: true)
    slot(:inner_block, required: true)

    def tooltip(assigns) do
      ~H"""
      <div class={["tl-tooltip-wrapper", @class]} {@rest}>
        <div class="tl-tooltip-trigger">
          {render_slot(@trigger, @id)}
        </div>
        <div id={@id} role="tooltip" class="tl-tooltip">
          <%= render_slot(@inner_block) %>
        </div>
      </div>
      """
    end

    @doc false
    attr(:id, :string, required: true)
    attr(:class, :any, default: nil)
    attr(:rest, :global)
    slot(:trigger, required: true)
    slot(:inner_block, required: true)

    def popover(assigns) do
      trigger = "##{assigns.id}-trigger"
      assigns = assign(assigns, trigger_selector: trigger, close: close_overlay(trigger))

      ~H"""
      <div class={["tl-overlay-anchor", @class]} phx-click-away={@close} {@rest}>
        <Actions.button
          id={"#{@id}-trigger"}
          variant="secondary"
          aria-expanded="false"
          aria-controls={@id}
          aria-haspopup="dialog"
          phx-click={
            JS.toggle_attribute({"aria-expanded", "true", "false"}, to: @trigger_selector)
            |> JS.focus(to: ~s(#{@trigger_selector}[aria-expanded="true"] + .tl-popover))
          }
        >
          <%= render_slot(@trigger) %>
        </Actions.button>
        <div
          id={@id}
          class="tl-popover"
          role="dialog"
          tabindex="-1"
          aria-labelledby={"#{@id}-trigger"}
          data-tl-close={JS.focus(@close, to: @trigger_selector)}
          phx-window-keydown={JS.exec("data-tl-close", to: "##{@id}:focus-within")}
          phx-key="escape"
        >
          <%= render_slot(@inner_block) %>
        </div>
      </div>
      """
    end

    @doc false
    attr(:id, :string, required: true)
    attr(:class, :any, default: nil)
    attr(:disabled, :boolean, default: false)
    attr(:rest, :global)
    slot(:trigger, required: true)
    slot(:inner_block, required: true)

    def dropdown(assigns) do
      trigger = "##{assigns.id}-button"
      assigns = assign(assigns, trigger_selector: trigger, close: close_overlay(trigger))

      ~H"""
      <div class={["tl-overlay-anchor", @class]} phx-click-away={@close} {@rest}>
        <Actions.button
          id={"#{@id}-button"}
          variant="secondary"
          aria-expanded="false"
          aria-controls={"#{@id}-menu"}
          aria-haspopup="menu"
          disabled={@disabled}
          phx-click={
            JS.toggle_attribute({"aria-expanded", "true", "false"}, to: @trigger_selector)
            |> JS.focus(to: ~s(#{@trigger_selector}[aria-expanded="true"] + .tl-shadow-popover))
            |> JS.focus(to: ~s(#{@trigger_selector}[aria-expanded="true"] + .tl-shadow-popover > [role="menuitem"]:first-child))
          }
        >
          <%= render_slot(@trigger) %>
          <Icon.icon name={:chevron_down} class="tl-overlay-anchor__caret" />
        </Actions.button>
        <div
          id={"#{@id}-menu"}
          class="tl-shadow-popover"
          role="menu"
          tabindex="-1"
          aria-labelledby={"#{@id}-button"}
          data-tl-close={JS.focus(@close, to: @trigger_selector)}
          phx-window-keydown={JS.exec("data-tl-close", to: "##{@id}-menu:focus-within")}
          phx-key="escape"
        >
          {render_slot(@inner_block)}
        </div>
      </div>
      """
    end

    defp close_overlay(trigger), do: JS.set_attribute({"aria-expanded", "false"}, to: trigger)

    @doc false
    attr(:id, :string, required: true)
    attr(:title, :string, required: true)
    attr(:class, :any, default: nil)
    attr(:rest, :global)
    slot(:inner_block, required: true)

    def accordion(assigns) do
      ~H"""
      <div class={["tl-accordion", @class]} {@rest}>
        <h3 class="tl-accordion__header">
          <button
            type="button"
            id={"#{@id}-button"}
            aria-expanded="false"
            aria-controls={"#{@id}-content"}
            class="tl-accordion__trigger"
            phx-click={JS.toggle_attribute({"aria-expanded", "true", "false"}, to: "##{@id}-button")}
          >
            <Icon.icon name={:chevron_down} class="tl-accordion__icon" />
            <span>{@title}</span>
          </button>
        </h3>
        <div
          id={"#{@id}-content"}
          class="tl-accordion__panel"
          role="region"
          aria-labelledby={"#{@id}-button"}
        >
          <%= render_slot(@inner_block) %>
        </div>
      </div>
      """
    end
  end
end
