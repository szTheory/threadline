if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.TimelineLive.Filters do
    @moduledoc false

    use Phoenix.Component

    alias Phoenix.LiveView.JS
    alias Threadline.OperatorSurface.Live.TimelineLive.Helpers
    alias Threadline.OperatorSurface.{Script, UI}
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

    def results_feedback(assigns) do
      ~H"""
      <.results_validation :if={@form_error} error={@form_error} />

      <.results_error :if={@query_error} timeline_path={@timeline_path} filter_query={@filter_query} />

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

      <%= if not is_nil(@match_count) and @match_count >= 10_001 do %>
        <UI.Display.alert variant="warning" role="alert">
          Truncated to first 10,000 rows. Use `mix threadline.export --max-rows N` for the full window.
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

    slot(:lookup)

    def timeline_command(assigns) do
      assigns =
        assigns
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
        |> assign(:active_filters, Helpers.active_filter_pairs(assigns.filters_raw))

      ~H"""
      <section class="tl-toolbar tl-timeline-command" aria-labelledby="timeline-command-title">
        <header class="tl-timeline-command__heading">
          <h1 id="timeline-command-title" class="tl-timeline-command__title">Timeline</h1>
          {render_slot(@lookup)}
        </header>

        <.filter_form
          filters_raw={@filters_raw}
          audited_tables={@audited_tables}
          timeline_path={@timeline_path}
          static_preview={@static_preview}
          form_id={if @preview_prefix, do: "#{@preview_prefix}-filters", else: "timeline-filters"}
          field_prefix={@preview_prefix || "filter"}
          preview_advanced_id={if @preview_prefix, do: "#{@preview_prefix}-advanced"}
        />

        <div :if={@preview_prefix} id={"#{@preview_prefix}-advanced"} hidden>
          <.advanced_filters
            filters_raw={@filters_raw}
            form_id={"#{@preview_prefix}-filters"}
            field_prefix={@preview_prefix}
            static_preview
          />
        </div>

        <.active_filter_summary window={@window} active_filters={@active_filters} query_invalid?={not is_nil(@form_error)} />
      </section>
      """
    end

    @doc false
    attr(:filters_raw, :map, required: true)
    attr(:audited_tables, :list, required: true)
    attr(:timeline_path, :string, required: true)
    attr(:static_preview, :boolean, default: false)

    attr(:form_id, :string, default: "timeline-filters")
    attr(:field_prefix, :string, default: "filter")
    attr(:preview_advanced_id, :string, default: nil)

    def filter_form(assigns) do
      assigns =
        assign(
          assigns,
          :open_filters,
          if assigns.preview_advanced_id do
            JS.toggle_attribute({"aria-expanded", "true", "false"})
            |> JS.toggle_attribute({"hidden", ""}, to: "##{assigns.preview_advanced_id}")
          else
            JS.push_focus() |> UI.Overlay.show_drawer("timeline-filters-drawer")
          end
        )

      ~H"""
      <form id={@form_id} method={if @static_preview, do: "dialog"} phx-submit={unless @static_preview, do: "apply"} role="search" class="tl-toolbar__form" inert={@static_preview and is_nil(@preview_advanced_id)}>
        <UI.Form.field_group legend="Search Timeline (dates in UTC)" class="tl-filter-group--primary">
          <div class="tl-filter-grid tl-filter-grid--primary">
            <UI.Form.field
              id={"#{@field_prefix}-correlation-id"}
              type="text"
              name="filter[correlation_id]"
              label="Correlation ID"
              value={@filters_raw["correlation_id"] || ""}
              class="tl-toolbar__field tl-toolbar__field--wide"
              maxlength="256"
              phx-debounce="300"
              placeholder="request, job, or integration id"
            />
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
            <UI.Form.field
              id={"#{@field_prefix}-from"}
              type="datetime-local"
              name="filter[from]"
              label="From"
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
              label="To"
              value={@filters_raw["to"] || ""}
              min={window_bound(@filters_raw["from"])}
              data-tl-window-end
              class="tl-toolbar__field"
              phx-debounce="blur"
            />
            <div class="tl-toolbar__actions tl-filter-actions">
              <UI.Actions.disclosure_button
                icon={:funnel}
                dialog={is_nil(@preview_advanced_id)}
                expanded={if @preview_advanced_id, do: false}
                controls={@preview_advanced_id || unless(@static_preview, do: "timeline-filters-drawer")}
                phx-click={@open_filters}
              >
                More filters
              </UI.Actions.disclosure_button>
              <div class="tl-filter-actions__apply">
              <.link patch={@timeline_path} inert={@static_preview} class="tl-button tl-button--ghost">
                Reset to last 24h
              </.link>
              <button type={if @static_preview, do: "button", else: "submit"} class="tl-button tl-button--primary" phx-disable-with="Applying filters…">
                Apply
              </button>
              </div>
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

    attr(:filters_raw, :map, required: true)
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

    def timeline_filter_drawer(assigns) do
      ~H"""
      <UI.Overlay.drawer
        id="timeline-filters-drawer"
        class="tl-timeline-drawer"
      >
        <div class="tl-timeline-drawer__header">
          <div class="tl-timeline-drawer__heading">
            <h2 id="timeline-filters-drawer-title" class="tl-modal__title">
              Filters and handoff
            </h2>
            <p id="timeline-filters-drawer-description" class="tl-modal__body">
              Refine the current Timeline query, save a reusable search, or package this result set for a handoff.
            </p>
          </div>
          <button
            type="button"
            class="tl-button tl-button--secondary"
            phx-click={UI.Overlay.hide_drawer("timeline-filters-drawer")}
            data-tl-initial-focus
          >
            Close
          </button>
        </div>

        <.advanced_filters filters_raw={@filters_raw} />

        <div class="tl-timeline-command__utilities">
          <.check_links
            coverage_enabled={@coverage_enabled}
            evidence_enabled={@evidence_enabled}
            base_path={@base_path}
          />

          <.export_actions
            exports_enabled={@exports_enabled}
            base_path={@base_path}
            filter_query={@filter_query}
            export_ready={@export_ready}
            background_export_ready={@background_export_ready}
          />

          <section class="tl-utility-group tl-utility-group--share" aria-label="Share search">
            <span class="tl-utility-group__label">Share</span>
            <button
              type="button"
              class="tl-button tl-button--secondary"
              data-tl-copy={@search_url}
              disabled={not is_nil(@form_error)}
              aria-describedby="timeline-share-hint"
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
            <p id="timeline-share-hint" class="tl-toolbar__hint">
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

          <.saved_views_group actor_ref={@actor_ref} saved_views={@saved_views} />
        </div>
      </UI.Overlay.drawer>
      """
    end

    attr(:window, :map, required: true)
    attr(:active_filters, :list, required: true)

    attr(:query_invalid?, :boolean, default: false)

    defp active_filter_summary(assigns) do
      ~H"""
      <section class="tl-filter-summary" aria-label={if @query_invalid?, do: "Requested Timeline filters", else: "Active Timeline filters"}>
        <strong><%= if @query_invalid?, do: "Requested filters", else: "Active filters" %></strong>
        <span class="tl-filter-summary__window" title={@window.title}>Window: <%= @window.label %></span>
        <span :for={{label, value} <- @active_filters} class="tl-filter-summary__filter">
          <%= label %>: <%= value %>
        </span>
      </section>
      """
    end

    attr(:filters_raw, :map, required: true)
    attr(:form_id, :string, default: "timeline-filters")
    attr(:field_prefix, :string, default: "filter")
    attr(:static_preview, :boolean, default: false)

    def advanced_filters(assigns) do
      assigns =
        assign(
          assigns,
          :advanced_filter_count,
          Helpers.advanced_filter_count(assigns.filters_raw)
        )

      ~H"""
      <section class="tl-timeline-drawer__section" aria-labelledby={"#{@field_prefix}-advanced-title"}>
        <div class="tl-timeline-drawer__section-heading">
          <h3 id={"#{@field_prefix}-advanced-title"} class="tl-utility-group__label">
            Advanced filters
          </h3>
          <span :if={@advanced_filter_count > 0} class="tl-chip tl-chip--neutral">
            <%= @advanced_filter_count %> active
          </span>
        </div>
        <div class="tl-filter-grid tl-filter-grid--advanced">
          <UI.Form.field
            id={"#{@field_prefix}-table-schema"}
            type="text"
            name="filter[table_schema]"
            label="Schema"
            value={@filters_raw["table_schema"] || ""}
            class="tl-toolbar__field"
            form={@form_id}
            phx-debounce="blur"
          />
          <UI.Form.field
            id={"#{@field_prefix}-actor-kind"}
            type="select"
            name="filter[actor_kind]"
            label="Actor kind"
            options={[{"Any kind", ""} | Enum.map(~w(user admin service_account job system anonymous), &{&1, &1})]}
            value={@filters_raw["actor_kind"] || ""}
            class="tl-toolbar__field"
            form={@form_id}
          />
          <UI.Form.field
            id={"#{@field_prefix}-actor-id"}
            type="text"
            name="filter[actor_id]"
            label="Actor id"
            value={@filters_raw["actor_id"] || ""}
            class="tl-toolbar__field"
            disabled={@filters_raw["actor_kind"] == "anonymous"}
            form={@form_id}
            phx-debounce="blur"
            help_text={if @filters_raw["actor_kind"] == "anonymous", do: "n/a for anonymous", else: nil}
          />
        </div>
        <div class="tl-toolbar__actions tl-timeline-drawer__actions">
          <button type={if @static_preview, do: "button", else: "submit"} form={@form_id} class="tl-button tl-button--primary" phx-disable-with="Applying filters…">
            <Threadline.OperatorSurface.Components.Icon.icon name={:search} class="tl-button__icon" />
            Apply filters
          </button>
        </div>
      </section>
      """
    end

    attr(:coverage_enabled, :boolean, required: true)
    attr(:evidence_enabled, :boolean, required: true)
    attr(:base_path, :string, required: true)

    defp check_links(assigns) do
      ~H"""
      <section
        :if={@coverage_enabled or @evidence_enabled}
        class="tl-utility-group"
        aria-label="Investigation checks"
      >
        <span class="tl-utility-group__label">Check</span>
        <a
          :if={@coverage_enabled and @base_path}
          href={"#{@base_path}/coverage"}
          class="tl-button tl-button--secondary"
        >
          <Threadline.OperatorSurface.Components.Icon.icon name={:shield} class="tl-button__icon" />
          Coverage
        </a>
        <a
          :if={@evidence_enabled and @base_path}
          href={"#{@base_path}/evidence"}
          class="tl-button tl-button--secondary"
        >
          <Threadline.OperatorSurface.Components.Icon.icon name={:evidence} class="tl-button__icon" />
          Evidence
        </a>
      </section>
      """
    end

    attr(:exports_enabled, :boolean, required: true)
    attr(:base_path, :string, required: true)
    attr(:filter_query, :string, required: true)
    attr(:export_ready, :boolean, required: true)
    attr(:background_export_ready, :boolean, required: true)

    defp export_actions(assigns) do
      ~H"""
      <section :if={@exports_enabled} class="tl-utility-group" aria-label="Export actions">
        <span class="tl-utility-group__label">Export</span>
        <.link
          navigate={"#{@base_path}/exports?#{@filter_query}"}
          class="tl-button tl-button--compact tl-button--secondary"
        >
          <Threadline.OperatorSurface.Components.Icon.icon name={:arrow_right} class="tl-button__icon" />
          Carry to Exports
        </.link>
        <button
          :if={@background_export_ready}
          phx-click="request_background_export"
          type="button"
          class="tl-button tl-button--primary"
          data-tl-mutating
        >
          <Threadline.OperatorSurface.Components.Icon.icon name={:archive} class="tl-button__icon" />
          Export changes
        </button>
        <.link
          :if={@export_ready}
          href={"#{@base_path}/exports/changes.csv?#{@filter_query}"}
          download
          class="tl-button tl-button--compact tl-button--secondary"
        >
          <Threadline.OperatorSurface.Components.Icon.icon name={:download} class="tl-button__icon" />
          CSV
        </.link>
        <.link
          :if={@export_ready}
          href={"#{@base_path}/exports/changes.json?#{@filter_query}"}
          download
          class="tl-button tl-button--compact tl-button--secondary"
        >
          <Threadline.OperatorSurface.Components.Icon.icon name={:download} class="tl-button__icon" />
          JSON
        </.link>
        <.link
          :if={@export_ready}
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

    defp saved_views_group(assigns) do
      ~H"""
      <section
        :if={ActorRef.identifiable?(@actor_ref)}
        class="tl-utility-group tl-utility-group--views"
        aria-label="Saved searches"
      >
        <span class="tl-utility-group__label">Saved searches</span>
        <form id="save-view-form" phx-submit="save-view" class="tl-saved-view-form">
          <input
            type="text"
            name="name"
            placeholder="Name this search…"
            aria-label="Saved search name"
            required
            class="tl-control"
          />
          <button type="submit" class="tl-button tl-button--secondary" data-tl-mutating>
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
              phx-click="apply-view"
              phx-value-id={view.id}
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
              phx-click="delete-view"
              phx-value-id={view.id}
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
