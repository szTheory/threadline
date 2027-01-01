if Code.ensure_loaded?(Phoenix.Component) do
  defmodule Threadline.OperatorSurface.UI.Page do
    @moduledoc false
    use Phoenix.Component
    alias Threadline.OperatorSurface.Script
    alias Threadline.OperatorSurface.UI.Actions
    alias Threadline.OperatorSurface.UI.Display
    alias Threadline.OperatorSurface.UI.Overlay

    @doc false
    attr(:title, :string, default: nil)
    attr(:id, :string, default: nil)
    attr(:variant, :string, default: "heading", values: ~w(heading display))

    attr(:breadcrumbs, :list,
      default: [],
      doc:
        "Ordered location trail; each item is a map %{label: ..., href: nil | binary, inert: boolean}"
    )

    attr(:class, :any, default: nil)
    attr(:rest, :global)

    slot(:heading,
      doc: "Rich heading content rendered inside the single <h1> (overrides title attr)"
    )

    slot(:lede)

    slot(:meta,
      doc: "Optional supporting meta line rendered under the lede (e.g. last-checked time)"
    )

    slot(:actions)
    slot(:inner_block)

    def page_header(assigns) do
      ~H"""
      <header class={["tl-page__header"] ++ if(@variant == "display", do: ["tl-home__hero"], else: []) ++ List.wrap(@class)} {@rest}>
        <div>
          <.breadcrumbs :if={@breadcrumbs != []} crumbs={@breadcrumbs} />
          <h1 id={@id} class={if @variant == "display", do: "tl-home__headline", else: "tl-page__title"}>
            <%= if @heading != [], do: render_slot(@heading), else: @title %>
          </h1>
          <p :if={@lede != []} class={if @variant == "display", do: "tl-home__lede", else: "tl-page__lede"}>
            <%= render_slot(@lede) %>
          </p>
          <p :if={@meta != []} class="tl-page__meta"><%= render_slot(@meta) %></p>
          <%= render_slot(@inner_block) %>
        </div>
        <div :if={@actions != []} class="tl-page__actions"><%= render_slot(@actions) %></div>
      </header>
      """
    end

    @doc false
    attr(:crumbs, :list, required: true)

    def breadcrumbs(assigns) do
      assigns = assign(assigns, :last_index, length(assigns.crumbs) - 1)

      ~H"""
      <nav aria-label="Breadcrumb" class="tl-transaction__breadcrumbs">
        <%= for {crumb, idx} <- Enum.with_index(@crumbs) do %>
          <%= if crumb[:href] && idx < @last_index do %>
            <a
              href={crumb[:href]}
              inert={crumb[:inert]}
              class="tl-link tl-link--back"
            ><%= crumb[:label] %></a>
          <% else %>
            <span class={idx == @last_index && "tl-transaction__breadcrumbs-current"}><%= crumb[:label] %></span>
          <% end %>
        <% end %>
      </nav>
      """
    end

    @doc false
    # De-emphasized, accessible pager over the existing keyset engine.
    # Infinite scroll stays the primary interaction; this gives keyboard/SR users explicit
    # "Older"/"Newer" (time-axis) controls plus an honest end-of-stream signal. No engine
    # change — the controls emit the host page's existing next-page/prev-page events.
    #
    # Contract (locked by pager_test.exs):
    #   * hide-at-zero: renders nothing when match_count == 0 (no tl-pager markup).
    #   * disable-not-hide: a boundary control stays in the DOM but `disabled`,
    #     never dropped (a Newer/Older control is only omitted when its event is nil,
    #     e.g. Timeline is next-only).
    #   * range caption is a role="status" aria-live="polite" "Showing N of … matching
    #     changes" live region.
    #   * deep-total cap: match_count >= 10_001 renders "10,000+", never an exact
    #     deep total (mirrors timeline_live format_count/1).
    attr(:shown, :integer, required: true, doc: "Count currently rendered on the page")

    attr(:match_count, :any,
      default: nil,
      doc:
        "Total matching count (integer, capped at 10,000+). nil renders an honest count-free caption for surfaces (e.g. the actor sliding window) that have no cheap real total."
    )

    attr(:has_older, :boolean, default: false, doc: "Whether an older keyset page exists")
    attr(:has_newer, :boolean, default: false, doc: "Whether a newer keyset page exists")

    attr(:older_event, :any,
      default: "next-page",
      doc: "phx-click event for the Older control; nil omits the control"
    )

    attr(:newer_event, :any,
      default: "prev-page",
      doc:
        "phx-click event for the Newer control; nil omits the control entirely (next-only pages)"
    )

    attr(:label, :string,
      default: "Timeline pagination",
      doc:
        "aria-label for the pager <nav> landmark; callers on non-timeline surfaces (e.g. the actor page) should pass an accurate label."
    )

    attr(:static_preview, :boolean,
      default: false,
      doc: "Draws the controls as they look, sending no event"
    )

    attr(:class, :any, default: nil)
    attr(:rest, :global)

    def pager(assigns) do
      ~H"""
      <nav
        :if={is_nil(@match_count) or @match_count > 0}
        class={["tl-pager", @class]}
        aria-label={@label}
        {@rest}
      >
        <span class="tl-pager__range" role="status" aria-live="polite">
          <%= if is_nil(@match_count) do %>
            Showing <%= @shown %> matching changes
          <% else %>
            Showing <%= @shown %> of <%= pager_total(@match_count) %> matching changes
          <% end %>
        </span>
        <div :if={@newer_event || @older_event} class="tl-pager__controls">
          <Actions.button
            :if={@newer_event}
            variant="ghost"
            compact
            icon={:arrow_left}
            class="tl-pager__control"
            phx-click={unless @static_preview, do: @newer_event}
            disabled={!@has_newer}
          >
            Newer
          </Actions.button>
          <Actions.button
            :if={@older_event}
            variant="ghost"
            compact
            icon={:arrow_right}
            class="tl-pager__control tl-pager__control--older"
            phx-click={unless @static_preview, do: @older_event}
            disabled={!@has_older}
          >
            Older
          </Actions.button>
        </div>
      </nav>
      """
    end

    # Honest range total: at/above the keyset cap (10_001) show "10,000+" (never an exact
    # deep total); below the cap show the exact integer with separators.
    defp pager_total(count) when is_integer(count) and count >= 10_001, do: "10,000+"

    defp pager_total(count) when is_integer(count) do
      count
      |> Integer.to_string()
      |> String.replace(~r/\B(?=(\d{3})+(?!\d))/, ",")
    end

    @doc false
    # Filter/search/sort toolbar. A `cluster`-style row that carries cross-child disabled
    # coordination: when the data region is loading or in a hard error, the page derives
    # `disabled` from the same state assign (`state in [:loading, :error]`) and passes it
    # here. The container then gets
    # The caller disables its actual form controls from the same assign.
    # The wrapper only describes the state and blocks pointer events.
    attr(:disabled, :boolean,
      default: false,
      doc: "true while the data region is loading or in a hard error"
    )

    attr(:class, :any, default: nil)
    attr(:rest, :global)
    slot(:inner_block, required: true)
    slot(:actions)

    def toolbar(assigns) do
      ~H"""
      <div
        class={["tl-toolbar", "tl-cluster", @disabled && "is-disabled", @class]}
        role="search"
        aria-disabled={to_string(@disabled)}
        {@rest}
      >
        <%= render_slot(@inner_block) %>
        <div :if={@actions != []} class="tl-toolbar__actions">
          {render_slot(@actions)}
        </div>
      </div>
      """
    end

    @doc false
    # Supporting detail metadata, with a section title when the page title
    # does not already identify the record.
    attr(:title, :string, default: nil)
    attr(:class, :any, default: nil)
    attr(:rest, :global)

    slot :metadata, doc: "kv rows: <:metadata key=\"...\">value</:metadata>" do
      attr(:key, :string, required: true)
    end

    slot(:actions)

    def detail_header(assigns) do
      ~H"""
      <header class={["tl-detail-header", @class]} {@rest}>
        <div :if={@title || @actions != []} class="tl-detail-header__top">
          <h2 :if={@title} class="tl-detail-header__title"><%= @title %></h2>
          <Display.cluster :if={@actions != []} justify="end" class="tl-detail-header__actions">
            <%= render_slot(@actions) %>
          </Display.cluster>
        </div>
        <Display.kv :if={@metadata != []} class="tl-detail-header__meta">
          <:item :for={m <- @metadata} key={m.key}><%= render_slot(m) %></:item>
        </Display.kv>
      </header>
      """
    end

    @doc false
    # This is the single shared shell and chrome for all operator
    # LiveViews. Before this component existed, every LiveView hand-duplicated
    # the threadline-ui root + the inner #tl-main wrapper, which is exactly why
    # the reconnect strip had no home and nothing mounted it. Routing every page
    # through `shell/1` gives that strip a single mount
    # point — rendered exactly ONCE by the banner component below, directly
    # above the #tl-main element and inside the threadline-ui root — and kills
    # the 11-way drift.
    #
    # Phoenix LiveView applies `.phx-loading`,
    # `.phx-error`, and `.phx-client-error` to the `[data-phx-main]` container in
    # this app; the threadline-ui element is the scoped descendant shell. The strip
    # + `[data-tl-mutating]` dimming is pure CSS keyed off that ancestor/container
    # relationship — never the document body, never the legacy pre-1.0 disconnected
    # class.
    #
    # Stays `@doc false` and private: there is no public host-facing component API.
    # Pages keep their own `<main>` class via `:main_class` so the
    # per-page centering wrappers (e.g. `tl-container`, `tl-home`) survive, and any
    # page-specific `<main>` attributes ride the `:main_rest` global.
    # `:base_path` is nilable: four LiveViews (evidence, policy_redaction,
    # retention_history, export_status) only render `surface_header` when a
    # `base_path` is present — when nil the chrome nav is suppressed but the
    # shell, reconnect banner, and `#tl-main` body still render. Gating the
    # header on `@base_path` here preserves that per-page behavior byte-for-byte
    # while still mounting the banner exactly once.
    # `:header_theme` lets the stress lab preview a `:theme`-driven root
    # (`data-tl-theme`) while keeping the chrome nav on the host's own theme —
    # the one place where the root and nav themes intentionally diverge. It
    # defaults to `:theme` so the other 10 pages render identically.
    attr(:theme, :string, default: "dark")
    attr(:header_theme, :string, default: nil)
    attr(:current, :atom, default: nil)
    attr(:coverage, :map, default: %{uncovered_count: 0})
    attr(:coverage_schema, :string, default: "public")
    attr(:base_path, :string, default: nil)
    attr(:error, :string, default: nil)
    attr(:coverage_enabled, :boolean, default: false)
    attr(:policy_enabled, :boolean, default: false)
    attr(:evidence_enabled, :boolean, default: false)
    attr(:exports_enabled, :boolean, default: false)
    attr(:display_preferences_enabled, :boolean, default: true)
    attr(:time, :string, default: "utc", values: ~w(utc local))
    attr(:theme_mode, :string, default: "fixed", values: ~w(fixed storybook))
    attr(:static_preview, :boolean, default: false)
    attr(:id_prefix, :string, default: "tl")
    attr(:scoped, :boolean, default: false)
    attr(:scope, :any, default: nil)
    attr(:script, :boolean, default: false)
    attr(:main_class, :any, default: "tl-page")
    attr(:main_rest, :global, include: ~w(data-testid))
    slot(:inner_block, required: true)

    def shell(assigns) do
      assigns = assign_new(assigns, :header_theme, fn -> assigns[:theme] end)

      ~H"""
      <div
        class="threadline-ui"
        data-tl-theme={if @theme_mode == "storybook", do: "storybook", else: @theme}
        data-tl-time={@time}
      >
        <Threadline.OperatorSurface.Style.css />
        <Script.js :if={@script} />
        <Overlay.clipboard_toast_templates :if={Script.enabled?()} />
        <Threadline.OperatorSurface.Components.SurfaceHeader.surface_header
          :if={@base_path}
          theme={@header_theme || @theme}
          coverage={@coverage}
          coverage_schema={@coverage_schema}
          base_path={@base_path}
          error={@error}
          coverage_enabled={@coverage_enabled}
          policy_enabled={@policy_enabled}
          evidence_enabled={@evidence_enabled}
          exports_enabled={@exports_enabled}
          display_preferences_enabled={@display_preferences_enabled}
          time={@time}
          static_preview={@static_preview}
          id_prefix={@id_prefix}
          current={@current}
          scoped={@scoped}
          scope={@scope}
        />
        <Overlay.reconnect_banner />
        <main id={"#{@id_prefix}-main"} class={@main_class} tabindex="-1" {@main_rest}>
          <%= render_slot(@inner_block) %>
        </main>
      </div>
      """
    end

    @doc false
    attr(:class, :any, default: nil)
    attr(:rest, :global)

    slot :tab, required: true do
      attr(:active, :boolean)
      attr(:id, :string)
      attr(:controls, :string)
    end

    def tabs(assigns) do
      tab_ids = Enum.map(assigns.tab, & &1[:id])
      panel_ids = Enum.map(assigns.tab, & &1[:controls])

      interactive_tabs? =
        Script.enabled?() and
          Enum.all?(tab_ids, &(is_binary(&1) and &1 != "")) and
          Enum.all?(panel_ids, &(is_binary(&1) and &1 != "")) and
          length(Enum.uniq(tab_ids)) == length(tab_ids) and
          length(Enum.uniq(panel_ids)) == length(panel_ids)

      active_index = Enum.find_index(assigns.tab, & &1[:active]) || 0

      assigns =
        assigns
        |> assign(:interactive_tabs, interactive_tabs?)
        |> assign(:active_index, active_index)

      ~H"""
      <div
        class={["tl-tabs", @class]}
        role={if @interactive_tabs, do: "tablist", else: "group"}
        data-tl-tabs={@interactive_tabs && "true"}
        {@rest}
      >
        <%= for {tab, index} <- Enum.with_index(@tab) do %>
          <%= if @interactive_tabs do %>
            <button
              type="button"
              id={tab[:id]}
              role="tab"
              aria-selected={to_string(index == @active_index)}
              aria-controls={tab[:controls]}
              tabindex={if index == @active_index, do: "0", else: "-1"}
              class={["tl-tab", index == @active_index && "tl-tab--active"]}
            >
              <%= render_slot(tab) %>
            </button>
          <% else %>
            <span
              class={["tl-tab", index == @active_index && "tl-tab--active"]}
              aria-current={if index == @active_index, do: "true", else: nil}
            >
              <%= render_slot(tab) %>
            </span>
          <% end %>
        <% end %>
      </div>
      """
    end

    @doc false
    attr(:class, :any, default: nil)
    attr(:rest, :global)

    slot :segment, required: true do
      attr(:active, :boolean)
      attr(:"phx-click", :string)
      attr(:"phx-value-hours", :string)
    end

    def segmented_control(assigns) do
      ~H"""
      <div class={["tl-segmented-control", @class]} role="group" {@rest}>
        <button
          :for={seg <- @segment}
          type="button"
          aria-pressed={if seg[:active], do: "true", else: "false"}
          class={["tl-segment", seg[:active] && "tl-segment--active"]}
          phx-click={seg[:"phx-click"]}
          phx-value-hours={seg[:"phx-value-hours"]}
        >
          <%= render_slot(seg) %>
        </button>
      </div>
      """
    end
  end
end
