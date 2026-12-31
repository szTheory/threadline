if Code.ensure_loaded?(Phoenix.Component) do
  defmodule Threadline.OperatorSurface.UI.Display do
    @moduledoc false
    use Phoenix.Component
    alias Threadline.OperatorSurface.Components.Icon
    alias Threadline.OperatorSurface.Presentation
    alias Threadline.OperatorSurface.Script

    @doc false
    attr(:variant, :string,
      default: "neutral",
      values: ~w(info warning danger success accent muted neutral)
    )

    attr(:class, :any, default: nil)
    attr(:rest, :global)
    slot(:inner_block, required: true)

    def badge(assigns) do
      ~H"""
      <span class={["tl-chip", "tl-chip--#{@variant}", @class]} {@rest}>
        <%= render_slot(@inner_block) %>
      </span>
      """
    end

    @doc false
    attr(:variant, :string, default: "info", values: ~w(info warning success error))
    attr(:icon, :atom, default: nil)
    attr(:title, :string, default: nil, doc: "A short bold first line: what happened.")
    attr(:role, :string, default: nil)
    attr(:class, :any, default: nil)
    attr(:rest, :global)
    slot(:inner_block, required: true)

    slot(:action,
      doc:
        "One next step as a button or link-button. Sits beside the message, below it on narrow screens."
    )

    def alert(assigns) do
      ~H"""
      <div
        class={["tl-alert", "tl-alert--#{@variant}", @action != [] && "tl-alert--with-action", @class]}
        role={@role || if(@variant == "error", do: "alert", else: "status")}
        {@rest}
      >
        <Icon.icon name={@icon || alert_icon(@variant)} class="tl-alert__icon" />
        <div class="tl-alert__body">
          <p :if={@title} class="tl-alert__title">{@title}</p>
          {render_slot(@inner_block)}
        </div>
        <div :if={@action != []} class="tl-alert__action">{render_slot(@action)}</div>
      </div>
      """
    end

    defp alert_icon("error"), do: :error
    defp alert_icon("warning"), do: :warning
    defp alert_icon("success"), do: :success
    defp alert_icon(_), do: :info

    @doc false
    attr(:class, :any, default: nil)
    attr(:rest, :global)

    def divider(assigns) do
      ~H"""
      <hr class={["tl-divider", @class]} {@rest} />
      """
    end

    @doc false
    attr(:class, :any, default: nil)
    attr(:rest, :global)

    def spinner(assigns) do
      ~H"""
      <svg class={["tl-spinner", @class]} viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.25" stroke-linecap="round" aria-hidden="true" focusable="false" {@rest}>
        <circle cx="12" cy="12" r="9" stroke-opacity="0.24" />
        <path d="M12 3a9 9 0 0 1 9 9" />
      </svg>
      """
    end

    @doc false
    attr(:src, :string, required: true)
    attr(:alt, :string, default: "")
    attr(:tooltip_id, :string, default: nil)
    attr(:class, :any, default: nil)
    attr(:rest, :global)

    def avatar(assigns) do
      ~H"""
      <%= if @tooltip_id && @alt != "" do %>
        <Threadline.OperatorSurface.UI.Overlay.tooltip id={@tooltip_id} class="tl-avatar-tooltip">
          <:trigger>
            <img src={@src} alt={@alt} class={["tl-avatar", @class]} tabindex="0" {@rest} />
          </:trigger>
          {@alt}
        </Threadline.OperatorSurface.UI.Overlay.tooltip>
      <% else %>
        <img src={@src} alt={@alt} class={["tl-avatar", @class]} {@rest} />
      <% end %>
      """
    end

    @doc false
    attr(:class, :any, default: nil)
    attr(:rest, :global)
    slot(:title)
    slot(:meta)
    slot(:actions)
    slot(:inner_block, required: true)

    def card(assigns) do
      ~H"""
      <div class={["tl-card", @class]} {@rest}>
        <div :if={@title != [] || @meta != []} class="tl-card__header">
          <h3 :if={@title != []} class="tl-card__title"><%= render_slot(@title) %></h3>
          <div :if={@meta != []} class="tl-card__meta"><%= render_slot(@meta) %></div>
        </div>
        <div class="tl-card__body">
          <%= render_slot(@inner_block) %>
        </div>
        <div :if={@actions != []} class="tl-card__actions"><%= render_slot(@actions) %></div>
      </div>
      """
    end

    @doc false
    attr(:gap, :string, default: "stack", values: ~w(stack section inline tight))
    attr(:class, :any, default: nil)
    attr(:rest, :global)
    slot(:inner_block, required: true)

    def stack(assigns) do
      ~H"""
      <div class={["tl-stack", "tl-stack--#{@gap}", @class]} {@rest}>
        <%= render_slot(@inner_block) %>
      </div>
      """
    end

    @doc false
    attr(:justify, :string, default: "start", values: ~w(start end))
    attr(:class, :any, default: nil)
    attr(:rest, :global)
    slot(:inner_block, required: true)

    def cluster(assigns) do
      ~H"""
      <div class={["tl-cluster", "tl-cluster--#{@justify}", @class]} {@rest}>
        <%= render_slot(@inner_block) %>
      </div>
      """
    end

    @doc false
    attr(:class, :any, default: nil)

    attr(:status, :string,
      default: nil,
      values: [nil, "danger", "warning", "success", "info", "signal"]
    )

    attr(:label, :string, required: true)
    attr(:value, :any, default: nil)
    attr(:numeric, :boolean, default: false)
    attr(:rest, :global)
    slot(:value_content)
    slot(:inner_block)

    def stat_tile(assigns) do
      ~H"""
      <div class={["tl-card--metric", @class]} data-status={@status} {@rest}>
        <span class="tl-card__metric-label">{@label}</span>
        <strong class={["tl-card__metric", (@numeric || is_number(@value)) && "tl-card__metric--number"]}>
          {format_stat_value(@value) || render_slot(@value_content)}
        </strong>
        {render_slot(@inner_block)}
      </div>
      """
    end

    defp format_stat_value(value) when is_integer(value) do
      value |> Integer.to_string() |> String.replace(~r/\B(?=(?:\d{3})+(?!\d))/, ",")
    end

    defp format_stat_value(value), do: value

    @doc false
    # Forensic copy affordance. The single call-site API that
    # retires the ad-hoc inline copy wirings: renders the truncated value while binding
    # the EXACT complete value to data-tl-copy on BOTH the <code> and the gated copy
    # button — never .title, never .visible. When the delegated copy script is disabled
    # (CSP-strict), the <code> renders the full value for zero-JS select-all.
    attr(:value, :any, required: true)

    attr(:kind, :string,
      default: nil,
      doc:
        "uuid|correlation|arn|actor|hash|path|email|url|timestamp|table — drives per-kind truncation"
    )

    attr(:copy_label, :string, required: true, doc: "Specific aria-label; no default")
    attr(:inline, :boolean, default: false)

    attr(:display_value, :string,
      default: nil,
      doc: "Optional shorter visible label for inline copy"
    )

    attr(:class, :any, default: nil)
    attr(:rest, :global)

    def ref(assigns) do
      kind = Presentation.kind_from_string(assigns.kind)
      r = Presentation.ref(assigns.value, kind: kind)

      full_label = String.replace_prefix(assigns.copy_label, "Copy ", "")
      full_label = if assigns.inline, do: full_label, else: String.downcase(full_label)

      visible =
        if assigns.inline && assigns.display_value,
          do: Presentation.ref(assigns.display_value, kind: kind).visible,
          else: r.visible

      assigns = assign(assigns, r: r, full_label: full_label, visible: visible)

      ~H"""
      <%= if @inline do %>
        <.inline_copy :if={Script.enabled?() and @r.full != ""} value={@r.full} label={@copy_label} class={@class} {@rest}>
          <code class="tl-secondary-ref" data-tl-copy={@r.full}><%= @visible %></code>
        </.inline_copy>
        <code :if={!Script.enabled?() or @r.full == ""} class={["tl-secondary-ref", @class]} {@rest}><%= if is_nil(@value), do: "null", else: @r.full %></code>
      <% else %>
      <span class={["tl-ref", @class]} {@rest}>
        <code class="tl-secondary-ref" title={@r.full} data-tl-copy={@r.full}><%= if Script.enabled?(), do: @visible, else: @r.full %></code>
        <button
          :if={Script.enabled?()}
          type="button"
          class="tl-copy tl-button tl-button--compact tl-button--secondary"
          data-tl-copy={@r.full}
          aria-label={@copy_label}
        >
          <Icon.icon name={:copy} class="tl-button__icon" />
          Copy
        </button>
        <span
          :if={Script.enabled?()}
          class="tl-copy-status"
          data-tl-copy-status
          role="status"
          aria-live="polite"
          aria-atomic="true"
        ></span>
      </span>
      <% end %>
      <.full_value
        :if={Script.enabled?() && !@inline && @r.full != "" && @visible != @r.full}
        value={@r.full}
        label={@full_label}
        class="tl-ref__disclosure"
      />
      """
    end

    @doc false
    attr(:value, :string, required: true)
    attr(:label, :string, required: true)
    attr(:hint, :string, default: nil)
    attr(:class, :any, default: nil)
    attr(:rest, :global)
    slot(:inner_block, required: true)

    def inline_copy(assigns) do
      ~H"""
      <button
        :if={Script.enabled?() && @value not in [nil, ""]}
        type="button"
        class={["tl-ref__inline", @class]}
        data-tl-copy={@value}
        data-tl-copy-toast
        aria-label={@label}
        title={@hint || @value}
        {@rest}
      >
        {render_slot(@inner_block)}
      </button>
      <%= if !Script.enabled?() || @value in [nil, ""] do %>
        {render_slot(@inner_block)}
      <% end %>
      """
    end

    @doc false
    attr(:value, :string, required: true)
    attr(:label, :string, required: true)

    attr(:id_scope, :string,
      default: nil,
      doc: "Tells apart two equal values with one label on the same page"
    )

    attr(:class, :any, default: nil)
    attr(:rest, :global)

    # The content never changes under one id, so the element ignores patches and
    # stays as the operator left it. A different value gets a different id, so it
    # replaces the element. Nothing ties a caller's own id to the value, so that
    # element takes patches: keeping it could keep a value that has changed.
    def full_value(assigns) do
      {caller_id, rest} = Map.pop(assigns.rest, :id)

      assigns =
        assign(assigns,
          rest: rest,
          id: caller_id || full_value_id(assigns.id_scope, assigns.label, assigns.value),
          held?: is_nil(caller_id)
        )

      ~H"""
      <details id={@id} class={["tl-full-value", @class]} phx-update={if @held?, do: "ignore"} {@rest}>
        <summary class="tl-button tl-button--ghost tl-disclosure-button">
          <Icon.icon name={:chevron_down} class="tl-button__icon" />
          <span>Show full {@label}</span>
        </summary>
        <code class="tl-value__full"><%= @value %></code>
      </details>
      """
    end

    # A hash, so the value is never written into an attribute.
    defp full_value_id(scope, label, value) do
      digest = :crypto.hash(:sha256, :erlang.term_to_binary({scope, label, value}))

      "tl-full-value-" <> Base.encode16(binary_part(digest, 0, 12), case: :lower)
    end

    @doc false
    attr(:token, :map, required: true)
    attr(:label, :string, required: true)
    attr(:tooltip_id, :string, default: nil)
    attr(:copy_value, :string, default: nil)
    attr(:id_scope, :string, default: nil)

    def value(assigns) do
      redacted = assigns.token.modifier == "tl-value--redacted"
      safe_title = if redacted, do: nil, else: Map.get(assigns.token, :title)
      assigns = assign(assigns, :safe_title, safe_title)

      ~H"""
      <%= if @tooltip_id && @safe_title do %>
        <%= if Script.enabled?() do %>
          <Threadline.OperatorSurface.UI.Overlay.tooltip id={@tooltip_id} class="tl-value-tooltip">
            <:trigger :let={tooltip_id}>
              <.inline_copy
                value={@safe_title}
                label={"Copy " <> @label}
                hint=""
                aria-describedby={tooltip_id}
              >
                <span class={["tl-value", @token.modifier]}>{@token.text}</span>
              </.inline_copy>
            </:trigger>
            <code class="tl-value__full">{@safe_title}</code>
          </Threadline.OperatorSurface.UI.Overlay.tooltip>
        <% else %>
          <span class={["tl-value tl-value__full", @token.modifier]}>{@safe_title}</span>
        <% end %>
      <% else %>
        <.inline_copy
          value={if @token.modifier != "tl-value--redacted", do: @copy_value}
          label={"Copy " <> @label}
          hint="Copy to clipboard"
          aria-description={@token.text}
        >
          <span class={["tl-value", @token.modifier]} title={@safe_title}><%= @token.text %></span>
        </.inline_copy>
        <.full_value :if={@safe_title} value={@safe_title} label={@label} id_scope={@id_scope} />
      <% end %>
      """
    end

    @doc false
    # Single-record key/value display. Lifts the canonical tl-kv <dl> body; the
    # :item slot carries a REQUIRED key attr so callers drop a ref/1 or value span inside
    # the <dd> (path of least resistance for "single record -> <dl>").
    attr(:class, :any, default: nil)
    attr(:rest, :global)

    slot :item, required: true do
      attr(:key, :string, required: true)
    end

    def kv(assigns) do
      ~H"""
      <dl class={["tl-kv", @class]} {@rest}>
        <div :for={item <- @item} class="tl-kv__row">
          <dt class="tl-kv__key"><%= item.key %></dt>
          <dd class="tl-kv__value"><%= render_slot(item) %></dd>
        </div>
      </dl>
      """
    end

    @doc false
    attr(:class, :any, default: nil)
    attr(:text, :string, default: nil)
    attr(:rest, :global)
    slot(:inner_block)

    def code_block(assigns) do
      ~H"""
      <pre class={["tl-code", @class]} {@rest}><code>{@text || render_slot(@inner_block)}</code></pre>
      """
    end
  end
end
