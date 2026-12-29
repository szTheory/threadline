if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Components.SurfaceHeader do
    @moduledoc false

    use Phoenix.Component

    attr(:coverage, :map, required: true)
    attr(:coverage_schema, :string, default: "public")
    attr(:base_path, :string, required: true)
    attr(:error, :string, default: nil)
    attr(:coverage_enabled, :boolean, default: false)
    attr(:policy_enabled, :boolean, default: false)
    attr(:evidence_enabled, :boolean, default: false)
    attr(:exports_enabled, :boolean, default: false)
    attr(:display_preferences_enabled, :boolean, default: true)
    attr(:time, :string, default: "utc")
    attr(:static_preview, :boolean, default: false)
    attr(:id_prefix, :string, default: "tl")
    attr(:current, :atom, default: nil)
    attr(:scoped, :boolean, default: false)
    attr(:scope, :any, default: nil)
    attr(:theme, :string, default: "dark")

    def surface_header(assigns) do
      {scope_label, scope_description} = scope_copy(assigns[:scope])

      state = coverage_state(assigns.coverage, assigns.error, assigns.coverage_schema)

      assigns =
        assigns
        |> assign(:scope_label, scope_label)
        |> assign(:scope_description, scope_description)
        |> assign(:coverage_state, state)

      ~H"""
      <a class="tl-skip-link" href={"##{@id_prefix}-main"}>Skip to main content</a>
      <header class="tl-topbar" data-testid="operator-header">
        <a class="tl-topbar__brand" href={timeline_path(@base_path)} inert={@static_preview} aria-label="Threadline Admin home">
          <Threadline.OperatorSurface.Components.Logo.compact />
        </a>
        <div class="tl-topbar__status">
        <span
          :if={@scoped}
          class="tl-topbar__scope"
          data-testid="operator-scope"
          title={@scope_description}
        ><%= @scope_label %></span>
        <%= if @coverage_enabled do %>
          <a
            class={["tl-chip", if(@coverage_state == :ready, do: "tl-chip--muted", else: "tl-chip--warning")]}
            href={coverage_href(@base_path, @coverage_schema)}
            inert={@static_preview}
            data-testid="coverage-status"
            data-coverage-schema={@coverage_schema}
            title={if @coverage_schema, do: "Coverage scope: schema #{@coverage_schema}. Other schemas were not inspected.", else: "No selected-schema coverage inspection is confirmed."}
          >
            <%= coverage_label(@coverage_state, @coverage, @coverage_schema) %>
          </a>
        <% end %>
        <%= if @error && last_checked?(@coverage) do %>
          <span class="tl-topbar__stale">stale (last checked <%= seconds_ago(@coverage) %>s ago)</span>
        <% end %>
        </div>
      </header>
      <nav class="tl-shell-nav" data-testid="operator-nav-shell" aria-label="Audit navigation">
        <details class="tl-shell-nav__disclosure">
          <summary class="tl-shell-nav__toggle" aria-controls={"#{@id_prefix}-shell-nav-panel"}>Audit navigation</summary>
        </details>
        <div id={"#{@id_prefix}-shell-nav-panel"} class="tl-shell-nav__panel">
          <section
            class="tl-shell-nav__group"
            aria-labelledby={"#{@id_prefix}-shell-nav-find"}
            data-testid="operator-nav-group-investigate"
          >
            <h2 id={"#{@id_prefix}-shell-nav-find"} class="tl-shell-nav__label">Investigate</h2>
            <.nav_link href={timeline_path(@base_path)} inert={@static_preview} current={@current} page={:timeline}>Timeline</.nav_link>
          </section>
          <section
            :if={@coverage_enabled}
            class="tl-shell-nav__group"
            aria-labelledby={"#{@id_prefix}-shell-nav-verify"}
            data-testid="operator-nav-group-readiness"
          >
            <h2 id={"#{@id_prefix}-shell-nav-verify"} class="tl-shell-nav__label">Audit readiness</h2>
            <.nav_link href={"#{@base_path}/coverage"} inert={@static_preview} current={@current} page={:coverage}>Coverage</.nav_link>
          </section>
          <section
            :if={@evidence_enabled or @policy_enabled or @exports_enabled}
            class="tl-shell-nav__group"
            aria-labelledby={"#{@id_prefix}-shell-nav-prove"}
            data-testid="operator-nav-group-evidence"
          >
            <h2 id={"#{@id_prefix}-shell-nav-prove"} class="tl-shell-nav__label">Results & exports</h2>
            <.nav_link :if={@evidence_enabled} href={"#{@base_path}/evidence"} inert={@static_preview} current={@current} page={:evidence}>Results</.nav_link>
            <.nav_link :if={@policy_enabled} href={"#{@base_path}/policy/redaction"} inert={@static_preview} current={@current} page={:policy}>Redaction</.nav_link>
            <.nav_link :if={@policy_enabled} href={"#{@base_path}/policy/retention"} inert={@static_preview} current={@current} page={:retention}>Audit cleanup</.nav_link>
            <.nav_link :if={@exports_enabled} href={"#{@base_path}/exports"} inert={@static_preview} current={@current} page={:exports}>Exports</.nav_link>
          </section>
          <.display_preferences :if={@display_preferences_enabled} base_path={@base_path} theme={@theme} time={@time} id_prefix={@id_prefix} static_preview={@static_preview} />
        </div>
      </nav>
      """
    end

    attr(:base_path, :string, required: true)
    attr(:theme, :string, required: true)
    attr(:time, :string, default: "utc")
    attr(:id_prefix, :string, default: "tl")
    attr(:static_preview, :boolean, default: false)

    # Display preferences: theme lane and time display. Two quiet segmented
    # rows at the foot of the sidebar, one selected each, session-backed.
    defp display_preferences(assigns) do
      ~H"""
      <section
        class="tl-shell-nav__group tl-display-preferences"
        aria-labelledby={"#{@id_prefix}-shell-nav-display"}
        data-testid="operator-nav-group-display"
      >
        <h2 id={"#{@id_prefix}-shell-nav-display"} class="tl-shell-nav__label">Display</h2>
        <form
          action={"#{@base_path}/theme"}
          method="post"
          class="tl-display-preferences__form"
          inert={@static_preview}
        >
          <input type="hidden" name="_csrf_token" value={Plug.CSRFProtection.get_csrf_token()} />

          <div class="tl-display-preferences__row">
            <div class="tl-theme-picker__options" role="group" aria-label="Theme">
              <button
                :for={{value, label, icon} <- [{"system", "System", :monitor}, {"light", "Light", :sun}, {"dark", "Dark", :moon}]}
                class="tl-theme-picker__option"
                type="submit"
                name="theme"
                value={value}
                aria-label={label}
                title={label}
                aria-pressed={if(@theme == value, do: "true", else: "false")}
              >
                <Threadline.OperatorSurface.Components.Icon.icon name={icon} class="tl-theme-picker__icon" />
                <span>{label}</span>
                <span class="tl-theme-picker__selected" aria-hidden="true"></span>
              </button>
            </div>
          </div>

          <div class="tl-display-preferences__row">
            <div class="tl-theme-picker__options" role="group" aria-label="Time">
              <button
                :for={{value, label, icon} <- [{"local", "Local", :globe}, {"utc", "UTC", :clock}]}
                class="tl-theme-picker__option"
                type="submit"
                name="time"
                value={value}
                aria-label={label}
                title={label}
                aria-pressed={if(@time == value, do: "true", else: "false")}
              >
                <Threadline.OperatorSurface.Components.Icon.icon name={icon} class="tl-theme-picker__icon" />
                <span>{label}</span>
                <span class="tl-theme-picker__selected" aria-hidden="true"></span>
              </button>
            </div>
          </div>
        </form>
      </section>
      """
    end

    attr(:href, :string, required: true)
    attr(:current, :atom, default: nil)
    attr(:page, :atom, required: true)
    attr(:test_id, :string, default: nil)
    attr(:inert, :boolean, default: false)
    slot(:inner_block, required: true)

    defp nav_link(assigns) do
      ~H"""
      <a
        href={@href || "#"}
        inert={@inert}
        class={["tl-shell-nav__item", @current == @page && "tl-shell-nav__item--active"]}
        aria-current={if @current == @page, do: "page", else: nil}
        data-testid={@test_id || "operator-nav-#{@page}"}
      >
        <%= render_slot(@inner_block) %>
      </a>
      """
    end

    defp timeline_path(base_path) when is_binary(base_path), do: "#{base_path}/timeline"
    defp timeline_path(_), do: "#"

    defp seconds_ago(%{last_checked_at: %DateTime{} = ts}) do
      DateTime.diff(DateTime.utc_now(), ts, :second)
    end

    # The chip states the result of one schema's inspection. Anything without a
    # known status reads as not inspected, never as Ready.
    defp coverage_state(coverage, error, schema) do
      cond do
        not is_binary(schema) or schema == "" -> :not_inspected
        # Coverage is nil when the account may not see it.
        not is_map(coverage) -> :not_inspected
        error || Map.get(coverage, :error) -> :failed
        not last_checked?(coverage) -> :not_inspected
        true -> Map.get(coverage, :status, :not_inspected)
      end
    end

    defp coverage_label(:not_inspected, _coverage, _schema), do: "Coverage not inspected"
    defp coverage_label(:failed, _coverage, schema), do: "#{schema}: Couldn't check"
    defp coverage_label(:empty, _coverage, schema), do: "#{schema}: No tables found"
    defp coverage_label(:ready, _coverage, schema), do: "#{schema}: Ready"

    defp coverage_label(:not_ready, coverage, schema) do
      count = coverage.needs_fix_count + coverage.uncovered_count
      tables = if count == 1, do: "1 table", else: "#{count} tables"

      "#{schema}: Not ready (#{tables})"
    end

    defp coverage_href(base_path, schema) when is_binary(schema) and schema not in ["", "public"],
      do: "#{base_path}/coverage?" <> URI.encode_query(%{"schema" => schema})

    defp coverage_href(base_path, _schema), do: "#{base_path}/coverage"

    defp last_checked?(%{last_checked_at: %DateTime{}}), do: true
    defp last_checked?(_), do: false

    defp scope_copy(%{access: :support_read_only}) do
      {
        "Read-only support access",
        "You can view audit history for records in your organization. Admin-only areas such as Coverage, Results, Redaction, Retention, and Exports are hidden for this account."
      }
    end

    defp scope_copy(%{"access" => "support_read_only"}),
      do: scope_copy(%{access: :support_read_only})

    defp scope_copy(_scope) do
      {
        "Scoped access",
        "Your host application restricts which audit records this account can view."
      }
    end
  end
end
