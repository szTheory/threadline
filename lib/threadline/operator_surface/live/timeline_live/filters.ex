if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.TimelineLive.Filters do
    @moduledoc false

    use Phoenix.Component

    alias Phoenix.LiveView.JS
    alias Threadline.OperatorSurface.{DisclosureEvents, Script, UI}
    alias Threadline.OperatorSurface.Live.TimelineLive.Helpers
    alias Threadline.Semantics.ActorRef

    attr(:form_error, :any, required: true)
    attr(:query_error, :boolean, required: true)
    attr(:timeline_path, :string, required: true)
    attr(:filter_query, :string, required: true)
    attr(:empty_changes, :boolean, required: true)
    attr(:unknown_table_attempted, :boolean, required: true)
    attr(:filters_raw, :map, required: true)
    attr(:audited_tables, :list, required: true)
    attr(:match_count, :any, required: true)
    attr(:exports_enabled, :boolean, default: true)
    attr(:static_preview, :boolean, default: false)

    def results_feedback(assigns) do
      ~H"""
      <.results_validation :if={@form_error} error={@form_error} />

      <.results_error :if={@query_error} timeline_path={@timeline_path} filter_query={@filter_query} static_preview={@static_preview} />

      <%= if @empty_changes and @unknown_table_attempted do %>
        <UI.Display.alert variant="info">
          <%= Helpers.unknown_table_message(@filters_raw["table"], @audited_tables) %>
        </UI.Display.alert>
      <% end %>

      <%= if not is_nil(@match_count) and @match_count > 5_000 and @match_count < 10_001 do %>
        <UI.Display.alert variant="info">
          Large export — will stream in chunks.
        </UI.Display.alert>
      <% end %>

      <%= if @exports_enabled and not is_nil(@match_count) and @match_count >= 10_001 do %>
        <UI.Display.alert variant="warning" role="alert">
          CSV, JSON and NDJSON downloads stop at 10,000 rows. Narrow the filters to include everything.
        </UI.Display.alert>
      <% end %>
      """
    end

    attr(:error, :string, required: true)

    def results_validation(assigns) do
      ~H"""
      <UI.Form.error id="timeline-filter-error" class="tl-timeline-filter-error" role="alert">
        {Helpers.invalid_filter_message(@error)}
      </UI.Form.error>
      """
    end

    attr(:timeline_path, :string, required: true)
    attr(:filter_query, :string, default: "")
    attr(:static_preview, :boolean, default: false)

    def results_error(assigns) do
      assigns = assign(assigns, :action_label, "Retry search")

      ~H"""
      <UI.Data.empty_state role="alert" icon={:warning} focus_heading={!@static_preview} class="tl-timeline-results-error">
        <:title>Couldn’t load changes</:title>
        Your filters are still applied.
        <:actions>
          <UI.Actions.button :if={@static_preview} compact>{@action_label}</UI.Actions.button>
          <a :if={!@static_preview} href={"#{@timeline_path}?#{@filter_query}"} class="tl-button tl-button--secondary tl-button--compact">
            {@action_label}
          </a>
        </:actions>
      </UI.Data.empty_state>
      """
    end

    attr(:timeline_path, :string, required: true)
    attr(:filters_raw, :map, required: true)
    attr(:future_window_empty, :boolean, default: false)
    attr(:static_preview, :boolean, default: false)

    def results_empty(assigns) do
      assigns =
        assign(
          assigns,
          :action_label,
          Helpers.timeline_empty_action_label(assigns.filters_raw, assigns.future_window_empty)
        )

      ~H"""
      <UI.Data.empty_state
        variant={Helpers.timeline_empty_variant(@filters_raw, @future_window_empty)}
        role="status"
        icon={Helpers.timeline_empty_icon(@filters_raw, @future_window_empty)}
      >
        <:title>{Helpers.timeline_empty_title(@filters_raw, @future_window_empty)}</:title>
        {Helpers.timeline_empty_body(@filters_raw, @future_window_empty)}
        <:actions>
          <UI.Actions.button :if={@static_preview}>{@action_label}</UI.Actions.button>
          <.link :if={!@static_preview} patch={@timeline_path} class="tl-button tl-button--secondary">
            {@action_label}
          </.link>
        </:actions>
      </UI.Data.empty_state>
      """
    end

    attr(:filters_raw, :map, required: true)
    attr(:audited_tables, :list, required: true)
    attr(:static_preview, :boolean, default: false)
    attr(:timeline_path, :string, required: true)

    attr(:form_error, :any, default: nil)

    attr(:preview_prefix, :string, default: nil)
    attr(:more_filters_open, :boolean, default: nil)

    slot(:lookup)

    def timeline_command(assigns) do
      assigns =
        assigns
        |> assign(:heading_id, heading_id(assigns))
        |> assign(
          :window,
          if is_nil(assigns.form_error) do
            Helpers.filter_window_summary(assigns.filters_raw)
          else
            %{
              label: "Not applied",
              detail: "Correct the filters before querying.",
              title: "These filters have not been applied."
            }
          end
        )

      ~H"""
      <section class="tl-toolbar tl-timeline-command" aria-labelledby={@heading_id}>
        <header class="tl-timeline-command__heading">
          <h1 id={@heading_id} class="tl-timeline-command__title">Timeline</h1>
          {render_slot(@lookup)}
        </header>

        <.filter_form
          filters_raw={@filters_raw}
          audited_tables={@audited_tables}
          timeline_path={@timeline_path}
          static_preview={@static_preview}
          form_id={if @preview_prefix, do: "#{@preview_prefix}-filters", else: "timeline-filters"}
          field_prefix={@preview_prefix || "filter"}
          more_filters_open={@more_filters_open}
        />

        <.active_filter_summary
          window={@window}
          filters_raw={@filters_raw}
          timeline_path={@timeline_path}
          static_preview={@static_preview}
          query_invalid?={not is_nil(@form_error)}
        />
      </section>
      """
    end

    # A preview with a prefix names its own heading, so one page can hold several.
    defp heading_id(%{static_preview: true, preview_prefix: prefix}) when is_binary(prefix),
      do: "#{prefix}-title"

    defp heading_id(_assigns), do: "timeline-command-title"

    @doc false
    attr(:filters_raw, :map, required: true)
    attr(:audited_tables, :list, required: true)
    attr(:timeline_path, :string, required: true)
    attr(:static_preview, :boolean, default: false)

    attr(:form_id, :string, default: "timeline-filters")
    attr(:field_prefix, :string, default: "filter")

    attr(:more_filters_open, :boolean,
      default: nil,
      doc: "The open state the LiveView holds. Without it, an active advanced filter opens it"
    )

    def filter_form(assigns) do
      open? =
        if is_nil(assigns.more_filters_open),
          do: Helpers.advanced_filter_count(assigns.filters_raw) > 0,
          else: assigns.more_filters_open

      assigns = assign(assigns, :open?, open?)

      ~H"""
      <form id={@form_id} method={if @static_preview, do: "dialog"} phx-submit={unless @static_preview, do: "apply"} role="search" class="tl-toolbar__form">
        <UI.Form.field_group legend="Search Timeline" class="tl-filter-group--primary">
          <div class="tl-filter-grid tl-filter-grid--primary">
            <UI.Form.field
              id={"#{@field_prefix}-table"}
              type="text"
              name="filter[table]"
              label="Table"
              value={@filters_raw["table"] || ""}
              class="tl-toolbar__field"
              placeholder="Find a table"
              phx-debounce="blur"
              list={if @static_preview, do: "#{@field_prefix}-audited-tables", else: "audited-tables"}
            />
            <datalist id={if @static_preview, do: "#{@field_prefix}-audited-tables", else: "audited-tables"}>
              <option :for={name <- @audited_tables} value={name}></option>
            </datalist>
            <div class="tl-timeline-actor-fields">
              <UI.Form.field
                id={"#{@field_prefix}-actor-kind"}
                type="select"
                name="filter[actor_kind]"
                label="Actor kind"
                options={[{"Any kind", ""}, {"User", "user"}, {"Admin", "admin"}, {"Service account", "service_account"}, {"Job", "job"}, {"System", "system"}, {"Anonymous", "anonymous"}]}
                value={@filters_raw["actor_kind"] || ""}
                class="tl-toolbar__field"
              />
              <UI.Form.field
                id={"#{@field_prefix}-actor-id"}
                type="text"
                name="filter[actor_id]"
                label="Actor ID"
                value={@filters_raw["actor_id"] || ""}
                class="tl-toolbar__field"
                phx-debounce="blur"
              />
            </div>
            <UI.Form.field
              id={"#{@field_prefix}-from"}
              type="datetime-local"
              name="filter[from]"
              label="From (UTC)"
              value={@filters_raw["from"] || ""}
              max={window_bound(@filters_raw["to"])}
              data-tl-window-start
              class="tl-toolbar__field"
              phx-debounce="blur"
            />
            <UI.Form.field
              id={"#{@field_prefix}-to"}
              type="datetime-local"
              name="filter[to]"
              label="To (UTC)"
              value={@filters_raw["to"] || ""}
              min={window_bound(@filters_raw["from"])}
              data-tl-window-end
              class="tl-toolbar__field"
              phx-debounce="blur"
            />
          </div>
          <div class="tl-toolbar__actions tl-filter-actions">
            <details
              id={unless @static_preview, do: "#{@form_id}-more"}
              class="tl-filter-disclosure tl-timeline-more-filters"
              open={@open?}
              data-tl-toggle={unless @static_preview, do: DisclosureEvents.toggle("toggle-disclosure", %{name: "more-filters"})}
            >
              <summary
                class="tl-filter-disclosure__summary"
                phx-click={unless @static_preview, do: DisclosureEvents.ask("#{@form_id}-more")}
              >More filters</summary>
              <.advanced_filters filters_raw={@filters_raw} field_prefix={@field_prefix} />
            </details>
            <div class="tl-filter-actions__apply">
              <%!-- A preview renders no drawer, so it names none and opens none. --%>
              <UI.Actions.disclosure_button
                icon={:kebab}
                dialog
                controls={unless @static_preview, do: "timeline-filters-drawer"}
                phx-click={unless @static_preview, do: JS.push_focus() |> UI.Overlay.show_drawer("timeline-filters-drawer")}
              >
                Search tools
              </UI.Actions.disclosure_button>
              <.link patch={@timeline_path} inert={@static_preview} class="tl-button tl-button--ghost">
                Reset to last 24h
              </.link>
              <button
                type={if @static_preview, do: "button", else: "submit"}
                class="tl-button tl-button--primary"
                phx-disable-with="Applying filters…"
              >
                Apply
              </button>
            </div>
          </div>
        </UI.Form.field_group>
      </form>
      """
    end

    # Without the script, let the live server validate edits instead of keeping stale DOM bounds.
    defp window_bound(value) when is_binary(value) and value != "" do
      if Script.enabled?(), do: value
    end

    defp window_bound(_value), do: nil

    attr(:coverage_enabled, :boolean, required: true)
    attr(:evidence_enabled, :boolean, required: true)
    attr(:exports_enabled, :boolean, required: true)
    attr(:actor_ref, :any, default: nil)
    attr(:saved_views, :list, required: true)
    attr(:search_url, :string, required: true)
    attr(:form_error, :any, required: true)
    attr(:base_path, :string, required: true)
    attr(:filter_query, :string, required: true)
    attr(:export_ready, :boolean, required: true)
    attr(:background_export_ready, :boolean, required: true)

    attr(:saved_search_error, :any, default: nil)
    attr(:static_preview, :boolean, default: false)
    attr(:show, :boolean, default: false)
    attr(:id_prefix, :string, default: "", doc: "Keeps ids apart when one page draws several")

    def timeline_filter_drawer(assigns) do
      assigns =
        assigns
        |> assign(:drawer_id, prefixed(assigns.id_prefix, "timeline-filters-drawer"))
        |> assign(:share_hint_id, prefixed(assigns.id_prefix, "timeline-share-hint"))
        |> assign(:save_form_id, prefixed(assigns.id_prefix, "save-view-form"))

      ~H"""
      <UI.Overlay.drawer
        id={@drawer_id}
        class="tl-timeline-drawer"
        show={@show}
        static_preview={@static_preview}
      >
        <div class="tl-timeline-drawer__header">
          <div class="tl-timeline-drawer__heading">
            <h2 id={"#{@drawer_id}-title"} class="tl-modal__title">
              Search tools
            </h2>
            <p id={"#{@drawer_id}-description"} class="tl-modal__body">
              Save, share, or export the applied Timeline search.
            </p>
          </div>
          <button
            type="button"
            class="tl-button tl-button--secondary"
            phx-click={unless @static_preview, do: UI.Overlay.hide_drawer(@drawer_id)}
            data-tl-initial-focus
          >
            Close
          </button>
        </div>

        <div class="tl-timeline-command__utilities">
          <.check_links
            coverage_enabled={@coverage_enabled}
            evidence_enabled={@evidence_enabled}
            base_path={@base_path}
            static_preview={@static_preview}
          />

          <.export_actions
            exports_enabled={@exports_enabled}
            base_path={@base_path}
            filter_query={@filter_query}
            export_ready={@export_ready}
            background_export_ready={@background_export_ready}
            static_preview={@static_preview}
          />

          <section class="tl-utility-group tl-utility-group--share" aria-label="Share search">
            <span class="tl-utility-group__label">Share</span>
            <button
              type="button"
              class="tl-button tl-button--secondary"
              data-tl-copy={@search_url}
              disabled={not is_nil(@form_error)}
              aria-describedby={@share_hint_id}
              aria-label="Copy search URL"
            >
              <Threadline.OperatorSurface.Components.Icon.icon name={:copy} class="tl-button__icon" />
              Copy search URL
            </button>
            <span
              :if={Threadline.OperatorSurface.Script.enabled?()}
              class="tl-copy-status"
              data-tl-copy-status
              role="status"
              aria-live="polite"
              aria-atomic="true"
            ></span>
            <p id={@share_hint_id} class="tl-toolbar__hint">
              <%= if @form_error do %>
                Fix the Timeline filters before sharing this search.
              <% else %>
                This URL shares the applied filters. Results and access are determined by the receiving host.
              <% end %>
            </p>
          </section>

          <UI.Display.alert :if={@saved_search_error} variant="error">
            <%= @saved_search_error %>
          </UI.Display.alert>

          <.saved_views_group
            actor_ref={@actor_ref}
            saved_views={@saved_views}
            form_id={@save_form_id}
            static_preview={@static_preview}
          />
        </div>
      </UI.Overlay.drawer>
      """
    end

    defp prefixed("", id), do: id
    defp prefixed(prefix, id), do: prefix <> "-" <> id

    # Stands in for a link in a preview, which has nowhere to go.
    attr(:icon, :atom, required: true)
    attr(:class, :string, required: true)
    slot(:inner_block, required: true)

    defp inert_link(assigns) do
      ~H"""
      <button type="button" class={@class}>
        <Threadline.OperatorSurface.Components.Icon.icon name={@icon} class="tl-button__icon" />
        {render_slot(@inner_block)}
      </button>
      """
    end

    attr(:window, :map, required: true)
    attr(:filters_raw, :map, required: true)
    attr(:timeline_path, :string, required: true)
    attr(:static_preview, :boolean, default: false)
    attr(:query_invalid?, :boolean, default: false)

    def active_filter_summary(assigns) do
      assigns =
        assigns
        |> assign(:active_filters, Helpers.removable_filter_entries(assigns.filters_raw))
        |> assign(
          :has_explicit_window?,
          Enum.any?(["from", "to"], fn key ->
            value = Map.get(assigns.filters_raw, key)
            is_binary(value) and value != ""
          end)
        )

      ~H"""
      <section class="tl-filter-summary" aria-label={if @query_invalid?, do: "Requested Timeline filters", else: "Active Timeline filters"}>
        <strong><%= if @query_invalid?, do: "Requested filters", else: "Active filters" %></strong>
        <div class="tl-filter-summary__chips">
          <span :if={@query_invalid?} class="tl-chip tl-chip--warning">Not applied</span>
          <.filter_chip
            :if={!@query_invalid? and @has_explicit_window?}
            filter_key="window"
            label="Time window"
            value={@window.label}
            title={@window.detail}
            timeline_path={@timeline_path}
            filters_raw={@filters_raw}
            static_preview={@static_preview}
          />
          <span :if={!@query_invalid? and !@has_explicit_window? and @active_filters == []} class="tl-filter-summary__default-window" title={@window.title}>
            <%= if @filters_raw == %{}, do: "Last 24 hours (default)", else: "All dates" %>
          </span>
          <.filter_chip
            :for={{key, label, value} <- @active_filters}
            filter_key={key}
            label={label}
            value={value}
            title={value}
            timeline_path={@timeline_path}
            filters_raw={@filters_raw}
            static_preview={@static_preview}
          />
        </div>
      </section>
      """
    end

    attr(:filter_key, :string, required: true)
    attr(:label, :string, required: true)
    attr(:value, :string, required: true)
    attr(:title, :string, default: nil)
    attr(:timeline_path, :string, required: true)
    attr(:filters_raw, :map, required: true)
    attr(:static_preview, :boolean, default: false)

    defp filter_chip(assigns) do
      assigns =
        assign(
          assigns,
          :remove_label,
          case assigns.filter_key do
            "window" -> "Use the last 24 hours"
            "correlation_id" -> "Remove request or job ID filter"
            "actor" -> "Remove actor filter"
            "table_schema" -> "Remove schema filter"
            "table" -> "Remove table filter"
            _ -> "Remove filter"
          end
        )

      assigns =
        assign(
          assigns,
          :remove_path,
          Helpers.remove_filter_path(
            assigns.timeline_path,
            assigns.filters_raw,
            assigns.filter_key
          )
        )

      ~H"""
      <span class="tl-filter-chip" title={@title}>
        <span class="tl-filter-chip__text">
          <span class="tl-filter-chip__label"><%= @label %></span>
          <span class={["tl-filter-chip__value", @filter_key != "window" && "tl-filter-chip__value--identifier"]}><%= @value %></span>
        </span>
        <.link
          patch={@remove_path}
          inert={@static_preview}
          aria-label={@remove_label}
          class="tl-filter-chip__remove"
        >
          <Threadline.OperatorSurface.Components.Icon.icon name={:close} />
        </.link>
      </span>
      """
    end

    attr(:filters_raw, :map, required: true)
    attr(:field_prefix, :string, required: true)

    defp advanced_filters(assigns) do
      ~H"""
      <div class="tl-filter-grid tl-filter-grid--advanced">
        <UI.Form.field
          id={"#{@field_prefix}-table-schema"}
          type="text"
          name="filter[table_schema]"
          label="Schema"
          value={@filters_raw["table_schema"] || ""}
          class="tl-toolbar__field"
          phx-debounce="blur"
        />
        <UI.Form.field
          id={"#{@field_prefix}-correlation-id"}
          type="text"
          name="filter[correlation_id]"
          label="Request or job ID"
          value={@filters_raw["correlation_id"] || ""}
          class="tl-toolbar__field tl-toolbar__field--wide"
          maxlength="256"
          phx-debounce="300"
        />
      </div>
      """
    end

    attr(:coverage_enabled, :boolean, required: true)
    attr(:evidence_enabled, :boolean, required: true)
    attr(:base_path, :string, required: true)
    attr(:static_preview, :boolean, required: true)

    defp check_links(assigns) do
      ~H"""
      <section
        :if={@coverage_enabled or @evidence_enabled}
        class="tl-utility-group"
        aria-label="Investigation checks"
      >
        <span class="tl-utility-group__label">Check</span>
        <.inert_link :if={@static_preview and @coverage_enabled and @base_path} icon={:shield} class="tl-button tl-button--secondary">
          Coverage
        </.inert_link>
        <a
          :if={!@static_preview and @coverage_enabled and @base_path}
          href={"#{@base_path}/coverage"}
          class="tl-button tl-button--secondary"
        >
          <Threadline.OperatorSurface.Components.Icon.icon name={:shield} class="tl-button__icon" />
          Coverage
        </a>
        <.inert_link :if={@static_preview and @evidence_enabled and @base_path} icon={:evidence} class="tl-button tl-button--secondary">
          Results
        </.inert_link>
        <a
          :if={!@static_preview and @evidence_enabled and @base_path}
          href={"#{@base_path}/evidence"}
          class="tl-button tl-button--secondary"
        >
          <Threadline.OperatorSurface.Components.Icon.icon name={:evidence} class="tl-button__icon" />
          Results
        </a>
      </section>
      """
    end

    attr(:exports_enabled, :boolean, required: true)
    attr(:base_path, :string, required: true)
    attr(:filter_query, :string, required: true)
    attr(:export_ready, :boolean, required: true)
    attr(:background_export_ready, :boolean, required: true)
    attr(:static_preview, :boolean, required: true)

    defp export_actions(assigns) do
      ~H"""
      <section :if={@exports_enabled} class="tl-utility-group" aria-label="Export actions">
        <span class="tl-utility-group__label">Export</span>
        <.inert_link :if={@static_preview} icon={:arrow_right} class="tl-button tl-button--compact tl-button--secondary">
          Carry to Exports
        </.inert_link>
        <.link
          :if={!@static_preview}
          navigate={"#{@base_path}/exports?#{@filter_query}"}
          class="tl-button tl-button--compact tl-button--secondary"
        >
          <Threadline.OperatorSurface.Components.Icon.icon name={:arrow_right} class="tl-button__icon" />
          Carry to Exports
        </.link>
        <button
          :if={@background_export_ready}
          phx-click={unless @static_preview, do: "request_background_export"}
          type="button"
          class="tl-button tl-button--primary"
          data-tl-mutating
        >
          <Threadline.OperatorSurface.Components.Icon.icon name={:archive} class="tl-button__icon" />
          Export changes
        </button>
        <.inert_link :if={@static_preview and @export_ready} icon={:download} class="tl-button tl-button--compact tl-button--secondary">
          CSV
        </.inert_link>
        <.link
          :if={!@static_preview and @export_ready}
          href={"#{@base_path}/exports/changes.csv?#{@filter_query}"}
          download
          class="tl-button tl-button--compact tl-button--secondary"
        >
          <Threadline.OperatorSurface.Components.Icon.icon name={:download} class="tl-button__icon" />
          CSV
        </.link>
        <.inert_link :if={@static_preview and @export_ready} icon={:download} class="tl-button tl-button--compact tl-button--secondary">
          JSON
        </.inert_link>
        <.link
          :if={!@static_preview and @export_ready}
          href={"#{@base_path}/exports/changes.json?#{@filter_query}"}
          download
          class="tl-button tl-button--compact tl-button--secondary"
        >
          <Threadline.OperatorSurface.Components.Icon.icon name={:download} class="tl-button__icon" />
          JSON
        </.link>
        <.inert_link :if={@static_preview and @export_ready} icon={:download} class="tl-button tl-button--compact tl-button--secondary">
          NDJSON
        </.inert_link>
        <.link
          :if={!@static_preview and @export_ready}
          href={"#{@base_path}/exports/changes.ndjson?#{@filter_query}"}
          download
          class="tl-button tl-button--compact tl-button--secondary"
        >
          <Threadline.OperatorSurface.Components.Icon.icon name={:download} class="tl-button__icon" />
          NDJSON
        </.link>
      </section>
      """
    end

    attr(:actor_ref, :any, default: nil)
    attr(:saved_views, :list, required: true)
    attr(:form_id, :string, required: true)
    attr(:static_preview, :boolean, required: true)

    defp saved_views_group(assigns) do
      ~H"""
      <section
        :if={ActorRef.identifiable?(@actor_ref)}
        class="tl-utility-group tl-utility-group--views"
        aria-label="Saved searches"
      >
        <span class="tl-utility-group__label">Saved searches</span>
        <form
          id={@form_id}
          method={if @static_preview, do: "dialog"}
          phx-submit={unless @static_preview, do: "save-view"}
          class="tl-saved-view-form"
        >
          <input
            type="text"
            name="name"
            placeholder="Name this search…"
            aria-label="Saved search name"
            required
            class="tl-control"
          />
          <button type={if @static_preview, do: "button", else: "submit"} class="tl-button tl-button--secondary" data-tl-mutating>
            <Threadline.OperatorSurface.Components.Icon.icon name={:archive} class="tl-button__icon" />
            Save search
          </button>
        </form>
        <UI.Display.alert :if={@saved_views == []} variant="info" class="tl-saved-search-empty">
          <h3 class="tl-saved-search-empty__title">No saved searches</h3>
          <p>Save the applied Timeline filters to return to this search.</p>
        </UI.Display.alert>
        <ul :if={@saved_views != []} class="tl-toolbar__saved-list" aria-label="Saved searches">
          <li :for={view <- @saved_views} class="tl-toolbar__saved-item">
            <button
              phx-click={unless @static_preview, do: "apply-view"}
              phx-value-id={unless @static_preview, do: view.id}
              type="button"
              class="tl-button tl-button--secondary tl-saved-search__apply"
              aria-label={"Apply saved search " <> view.name}
            >
              <Threadline.OperatorSurface.Components.Icon.icon name={:search} class="tl-button__icon" />
              <span class="tl-saved-search__content">
                <strong class="tl-saved-search__name"><%= view.name %></strong>
                <span class="tl-saved-search__summary"><%= Helpers.saved_search_summary(view.filters) %></span>
              </span>
            </button>
            <UI.Actions.icon_button
              phx-click={unless @static_preview, do: "delete-view"}
              phx-value-id={unless @static_preview, do: view.id}
              class="tl-button--ghost tl-button--danger"
              aria-label={"Delete " <> view.name}
              data-tl-mutating
            >
              <Threadline.OperatorSurface.Components.Icon.icon name={:trash} />
            </UI.Actions.icon_button>
          </li>
        </ul>
      </section>
      """
    end
  end
end
