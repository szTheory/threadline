if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.PolicyRedactionLive do
    @moduledoc false

    use Phoenix.LiveView

    # This page declares its own form capability because the redaction diff includes a
    # host-schema picker. Keeping that fact beside the page prevents a separate list
    # from silently treating the current interaction as formless.
    Module.register_attribute(__MODULE__, :ui_form_policy, persist: true)
    @ui_form_policy {:has_forms, "host-schema picker for the redaction diff view"}

    alias Threadline.Capture.TriggerCaptureConfig
    alias Threadline.Health.CoverageSchemas
    alias Threadline.OperatorSurface.DisclosureEvents
    alias Threadline.OperatorSurface.Presentation
    alias Threadline.OperatorSurface.UI
    alias Threadline.OperatorSurface.Unsupported
    alias Threadline.Policy.RedactionPresenter
    alias Threadline.StorageSchema

    @section_defs [
      {:drift_detected, "Drift detected"},
      {:could_not_introspect, "Could not inspect"},
      {:config_matches_deployed, "Config matches deployed"}
    ]

    def mount(_params, _session, socket) do
      {:ok,
       socket
       |> assign(:base_path, nil)
       |> assign(:schema_param, "public")
       |> assign(:available_schemas, [])
       |> assign(:form_error, nil)
       |> assign(:inspected_at, nil)
       |> assign(:report, nil)
       |> assign(:sections, [])
       # Open rows are held here so a patch does not close them.
       |> assign(:open_rows, MapSet.new())}
    end

    def handle_params(params, uri, socket) do
      uri_parsed = URI.parse(uri)
      base_path = (uri_parsed.path || "") |> String.replace_suffix("/policy/redaction", "")
      socket = assign(socket, :base_path, base_path)
      schema_param = Map.get(params, "schema", "public")

      if socket.assigns[:threadline_policy_enabled] do
        with {:ok, schemas} <- safe_available_schemas(socket),
             {:ok, schema} <- safe_validate_schema(socket, schema_param, schemas) do
          {:noreply,
           socket
           |> close_rows_on_new_schema(schema)
           |> assign(:schema_param, schema)
           |> assign(:available_schemas, schemas)
           |> assign(:form_error, nil)
           |> fetch_report_for_schema(schema)}
        else
          {:unavailable, schemas} ->
            {:noreply, policy_unavailable(socket, schema_param, schemas)}

          {:error, message, schemas} ->
            {:noreply,
             socket
             |> assign(:schema_param, schema_display(schema_param))
             |> assign(:available_schemas, schemas)
             |> assign(:form_error, message)
             |> assign(:inspected_at, nil)
             |> assign(:report, nil)
             |> assign(:sections, [])}
        end
      else
        {:noreply, socket}
      end
    end

    def handle_event("select-schema", %{"schema" => schema}, socket) when is_binary(schema) do
      schema =
        case String.trim(to_string(schema)) do
          "" -> "public"
          value -> value
        end

      {:noreply,
       push_patch(socket,
         to:
           "#{socket.assigns.base_path}/policy/redaction?#{URI.encode_query(%{"schema" => schema})}"
       )}
    end

    def handle_event("select-schema", _params, socket) do
      {:noreply,
       socket
       |> assign(:schema_param, "Invalid schema")
       |> assign(:form_error, "Choose a schema from the list.")
       |> assign(:inspected_at, nil)
       |> assign(:report, nil)
       |> assign(:sections, [])}
    end

    # Only a table listed on the page can be held open.
    def handle_event("toggle-policy-row", %{"table" => table}, socket) when is_binary(table) do
      if socket.assigns.report && Enum.any?(socket.assigns.report.tables, &(&1.table == table)) do
        {:noreply, update(socket, :open_rows, &toggle(&1, table))}
      else
        {:noreply, socket}
      end
    end

    def handle_event("toggle-policy-row", _params, socket), do: {:noreply, socket}

    def render(assigns) do
      ~H"""
      <UI.Page.shell
        theme={@threadline_theme}
        time={@threadline_time}
        coverage={@threadline_coverage || %{uncovered_count: 0}}
        base_path={@base_path}
        error={@threadline_coverage_error}
        coverage_enabled={@threadline_coverage_enabled}
        policy_enabled={@threadline_policy_enabled}
        evidence_enabled={@threadline_evidence_enabled}
        exports_enabled={@threadline_exports_enabled}
        current={:policy}
        main_class="tl-page"
      >
          <%= if @threadline_policy_enabled do %>
            <.inspection
              report={@report}
              schema={@schema_param}
              available_schemas={@available_schemas}
              form_error={@form_error}
              inspected_at={@inspected_at}
              base_path={@base_path}
              coverage_enabled={@threadline_coverage_enabled}
              evidence_enabled={@threadline_evidence_enabled}
              open_rows={@open_rows}
            />
          <% else %>
            <Threadline.OperatorSurface.Components.UnsupportedView.unsupported_view
              descriptor={Unsupported.descriptor(:policy_redaction_unavailable)}
            />
          <% end %>
      </UI.Page.shell>
      """
    end

    @doc false
    attr(:report, :map, default: nil)
    attr(:schema, :string, default: "public")
    attr(:available_schemas, :list, default: [])
    attr(:form_error, :string, default: nil)
    attr(:inspected_at, :any, default: nil)
    attr(:base_path, :string, default: nil)
    attr(:coverage_enabled, :boolean, default: false)
    attr(:evidence_enabled, :boolean, default: false)
    attr(:open_policy_details, :boolean, default: false)
    attr(:open_rows, :any, default: [])
    attr(:static_preview, :boolean, default: false)

    def inspection(assigns) do
      ~H"""
      <UI.Page.page_header title="Redaction policy">
        <:lede>Check whether installed database triggers match the redaction policy configured by your application.</:lede>
      </UI.Page.page_header>

      <.schema_form
        schema={@schema}
        available_schemas={@available_schemas}
        static_preview={@static_preview}
      />

      <.inspection_results
        report={@report}
        schema={@schema}
        form_error={@form_error}
        inspected_at={@inspected_at}
        base_path={@base_path}
        coverage_enabled={@coverage_enabled}
        evidence_enabled={@evidence_enabled}
        open_policy_details={@open_policy_details}
        open_rows={@open_rows}
        static_preview={@static_preview}
      />
      """
    end

    @doc false
    attr(:report, :map, default: nil)
    attr(:schema, :string, default: "public")
    attr(:form_error, :string, default: nil)
    attr(:inspected_at, :any, default: nil)
    attr(:base_path, :string, default: nil)
    attr(:coverage_enabled, :boolean, default: false)
    attr(:evidence_enabled, :boolean, default: false)
    attr(:open_policy_details, :boolean, default: false)
    attr(:open_rows, :any, default: [])
    attr(:static_preview, :boolean, default: false)

    def inspection_results(assigns) do
      sections = if assigns.report, do: build_sections(assigns.report), else: []
      assigns = assign(assigns, :sections, sections)

      ~H"""
      <UI.Display.stack gap="section">
      <%= if @form_error do %>
        <.render_invalid_schema
          schema={@schema}
          form_error={@form_error}
          base_path={@base_path}
          static_preview={@static_preview}
        />
      <% else %>
        <.redaction_policy_summary
          report={@report}
          schema={@schema}
          inspected_at={@inspected_at}
          base_path={@base_path}
          coverage_enabled={@coverage_enabled}
          evidence_enabled={@evidence_enabled}
          static_preview={@static_preview}
        />

        <%= for section <- @sections do %>
          <section class="tl-section tl-section--plain tl-policy__section" data-testid="policy-section">
            <div class="tl-section__header">
              <h3 class="tl-section__title"><%= section.title %> (<%= length(section.rows) %>)</h3>
            </div>

              <div class="tl-policy__rows">
                <%= for row <- section.rows do %>
                  <details
                    id={unless @static_preview, do: row_id(row.table)}
                    open={@open_policy_details or row.table in @open_rows}
                    class={["tl-policy__row", row_modifier(row.status)]}
                    data-tl-toggle={unless @static_preview, do: DisclosureEvents.toggle("toggle-policy-row", %{table: row.table})}
                  >
                    <summary
                      class="tl-policy__summary"
                      phx-click={unless @static_preview, do: DisclosureEvents.ask(row_id(row.table))}
                    >
                      <div class="tl-policy__row-main">
                        <span class="tl-policy__table"><%= row.table %></span>
                        <UI.Display.badge variant={status_variant(row.status)}>{status_label(row.status)}</UI.Display.badge>
                      </div>
                      <p class="tl-policy__hint"><%= row.hint %></p>
                      <%= if row.warning do %>
                        <p class="tl-policy__warning"><%= row.warning %></p>
                      <% end %>
                    </summary>

                    <div class="tl-policy__details">
                      <p class="tl-policy__hint">Left out fields are omitted. Redacted fields use the configured replacement.</p>
                      <div class="tl-table-wrap">
                        <table class="tl-table tl-table--policy tl-table--responsive">
                          <thead>
                            <tr>
                              <th scope="col">Policy</th>
                              <th scope="col">Configured</th>
                              <th scope="col">Deployed</th>
                            </tr>
                          </thead>
                          <tbody>
                            <tr>
                              <th scope="row" data-label="Field">Left out</th>
                              <td data-label="Configured" class={diff_cell_class(row, :config, :exclude)}><%= columns_label(row.configured.exclude) %></td>
                              <td data-label="Deployed" class={diff_cell_class(row, :deployed, :exclude)}><%= deployed_columns_label(row.deployed, :exclude) %></td>
                            </tr>
                            <tr>
                              <th scope="row" data-label="Field">Redacted</th>
                              <td data-label="Configured" class={diff_cell_class(row, :config, :mask)}><%= columns_label(row.configured.mask) %></td>
                              <td data-label="Deployed" class={diff_cell_class(row, :deployed, :mask)}><%= deployed_columns_label(row.deployed, :mask) %></td>
                            </tr>
                            <tr>
                              <th scope="row" data-label="Field">Replacement</th>
                              <td data-label="Configured" class={diff_cell_class(row, :config, :placeholder)}><%= placeholder_label(row.configured.mask_placeholder, row.configured.mask) %></td>
                              <td data-label="Deployed" class={diff_cell_class(row, :deployed, :placeholder)}><%= deployed_placeholder_label(row.deployed) %></td>
                            </tr>
                          </tbody>
                        </table>
                      </div>
                      <UI.Actions.link :if={@base_path} navigate={timeline_table_path(@base_path, row.table_name, row.table_schema)} inert={@static_preview}>
                        View activity
                      </UI.Actions.link>
                    </div>
                  </details>
                <% end %>
              </div>
          </section>
        <% end %>
      <% end %>
      </UI.Display.stack>
      """
    end

    defp toggle(open, table) do
      if MapSet.member?(open, table),
        do: MapSet.delete(open, table),
        else: MapSet.put(open, table)
    end

    # Another schema's rows start closed.
    defp close_rows_on_new_schema(socket, schema) do
      if socket.assigns.schema_param == schema,
        do: socket,
        else: assign(socket, :open_rows, MapSet.new())
    end

    defp build_sections(%{tables: []}), do: []

    defp build_sections(report) do
      grouped = Map.new(report.grouped)

      for {status, title} <- @section_defs, rows = Map.get(grouped, status, []), rows != [] do
        %{title: title, rows: rows}
      end
    end

    # RedactionPresenter.build_report/3 accepts only an identifier (the name
    # reaches SQL as a bind parameter), so the same rule applies here first.
    defp validate_schema(socket, schema) when is_binary(schema) do
      if identifier?(schema) do
        socket
        |> resolve_repo()
        |> CoverageSchemas.validate(schema)
      else
        {:error, :not_an_identifier}
      end
    end

    defp identifier?(schema) do
      _ = StorageSchema.validate_identifier!(schema, :host_schema)
      true
    rescue
      ArgumentError -> false
    end

    defp safe_available_schemas(socket) do
      {:ok, available_schemas(socket)}
    rescue
      DBConnection.ConnectionError -> {:unavailable, ["public"]}
      _ -> {:unavailable, ["public"]}
    end

    defp safe_validate_schema(socket, schema, schemas) when is_binary(schema) do
      case validate_schema(socket, schema) do
        {:ok, schema} -> {:ok, schema}
        {:error, reason} -> {:error, safe_policy_error(reason), schemas}
      end
    rescue
      DBConnection.ConnectionError -> {:unavailable, schemas}
      _ -> {:unavailable, schemas}
    end

    defp safe_validate_schema(_socket, _schema, schemas),
      do: {:error, "Choose a schema from the list.", schemas}

    defp safe_policy_error(_reason), do: "Choose a schema from the list."
    defp schema_display(schema) when is_binary(schema), do: schema
    defp schema_display(_schema), do: "Invalid schema"

    defp fetch_report_for_schema(socket, schema) do
      configured = configured_table_keys(schema)

      report =
        socket
        |> resolve_repo()
        |> then(&RedactionPresenter.build(repo: &1, schema: schema))
        |> configured_comparison(configured)

      socket
      |> assign(:inspected_at, DateTime.utc_now())
      |> assign(:report, report)
      |> assign(:sections, build_sections(report))
    rescue
      _ ->
        policy_unavailable(socket, schema, socket.assigns.available_schemas)
    end

    # The presenter also inventories deployed tables absent from host config.
    # Its default empty policy is useful for drift analysis, but is not evidence
    # that a host actually configured that policy. Compare only explicit keys.
    defp configured_table_keys(schema) do
      TriggerCaptureConfig.load()
      |> Enum.flat_map(fn {identifier, _policy} ->
        table = StorageSchema.parse_table_identifier(identifier)

        cond do
          table.schema != schema -> []
          schema == "public" -> [table.table]
          true -> [schema <> "." <> table.table]
        end
      end)
      |> MapSet.new()
    end

    defp configured_comparison(report, configured) do
      tables = Enum.filter(report.tables, &MapSet.member?(configured, &1.table))

      grouped =
        Enum.map(@section_defs, fn {status, _title} ->
          {status, Enum.filter(tables, &(&1.status == status))}
        end)

      summary = Map.new(grouped, fn {status, rows} -> {status, length(rows)} end)

      %{report | tables: tables, grouped: grouped, summary: summary}
      |> Map.put(:unconfigured_deployed_count, length(report.tables) - length(tables))
    end

    defp policy_unavailable(socket, schema, schemas) do
      socket
      |> assign(:schema_param, schema_display(schema))
      |> assign(:available_schemas, schemas)
      |> assign(:form_error, nil)
      |> assign(:inspected_at, nil)
      |> assign(:report, nil)
      |> assign(:sections, [])
    end

    defp resolve_repo(socket) do
      socket.assigns[:threadline_repo] ||
        Application.get_env(:threadline, :ecto_repos, []) |> List.first()
    end

    defp available_schemas(socket) do
      socket
      |> resolve_repo()
      |> CoverageSchemas.available()
    end

    defp schema_options(available_schemas, schema) do
      (["public", schema] ++ List.wrap(available_schemas))
      |> Enum.reject(&is_nil/1)
      |> Enum.map(&to_string/1)
      |> Enum.reject(&(&1 == ""))
      |> Enum.uniq()
      |> Enum.sort()
    end

    defp policy_path(base_path, schema) do
      "#{base_path}/policy/redaction?#{URI.encode_query(%{"schema" => schema})}"
    end

    defp coverage_path(base_path, schema) do
      "#{base_path}/coverage?#{URI.encode_query(%{"schema" => schema})}"
    end

    attr(:schema, :string, required: true)
    attr(:available_schemas, :list, default: [])
    attr(:static_preview, :boolean, default: false)

    defp schema_form(assigns) do
      # One schema is not a choice: show it. Several schemas change the
      # inspection on selection, so there is no separate Apply step. Count the
      # options, not the listed schemas: `public` stays offered when it has no
      # host tables, so one other listed schema is still a choice.
      options = schema_options(assigns.available_schemas, assigns.schema)

      assigns =
        assigns
        |> assign(:options, Enum.map(options, &{&1, &1}))
        |> assign(:choosable?, length(options) > 1)

      ~H"""
      <.dynamic_tag
        tag_name={if @choosable? and not @static_preview, do: "form", else: "div"}
        id={@choosable? && "policy-redaction-schema-form"}
        phx-change={if @choosable? and not @static_preview, do: "select-schema"}
        phx-submit={if @choosable? and not @static_preview, do: "select-schema"}
        class="tl-policy__controls"
        aria-label="Redaction host schema"
      >
        <div class="tl-policy__schema">
          <%= if @choosable? do %>
            <UI.Form.label for="policy-redaction-schema">Host schema</UI.Form.label>
            <UI.Form.input id="policy-redaction-schema" name="schema" type="select" options={@options} value={@schema} />
          <% else %>
            <span class="tl-policy__schema-label">Host schema</span>
            <p class="tl-policy__schema-value">{@schema}</p>
          <% end %>
        </div>
      </.dynamic_tag>
      """
    end

    attr(:schema, :string, required: true)
    attr(:form_error, :string, required: true)
    attr(:base_path, :string, required: true)
    attr(:static_preview, :boolean, default: false)

    defp render_invalid_schema(assigns) do
      ~H"""
      <UI.Display.alert variant="error">
        <p>Could not load redaction policy for <%= @schema %>: <%= @form_error %></p>
        <p>Choose a schema from the list or use public schema.</p>
        <.link navigate={policy_path(@base_path, "public")} inert={@static_preview} class="tl-button tl-button--secondary">
          Use public schema
        </.link>
      </UI.Display.alert>
      """
    end

    defp redaction_policy_summary(%{report: nil} = assigns) do
      ~H"""
      <UI.Display.alert variant="error" aria-label="Policy inspection unavailable">
        <h2>Policy inspection unavailable</h2>
        <p>Policy inspection is unavailable for schema <%= @schema %>. Retry the inspection before treating policy as matched.</p>
      </UI.Display.alert>
      """
    end

    defp redaction_policy_summary(assigns) do
      assigns =
        assigns
        |> assign(:all_clear?, redaction_all_clear?(assigns.report.summary))
        |> assign(:empty?, assigns.report.tables == [])
        |> assign(:actions, redaction_contextual_actions(assigns))

      ~H"""
      <section class="tl-section tl-section--plain tl-policy__posture" aria-label="Redaction policy posture">
        <header class="tl-section__header">
          <h2 class="tl-section__title">
            <%= cond do %>
              <% @empty? -> %> No configured policy to compare
              <% @all_clear? -> %> Configured policy matches deployed trigger policy
              <% @report.summary.drift_detected == 0 -> %> Deployed policy could not be inspected
              <% true -> %> Redaction drift detected
            <% end %>
          </h2>
        </header>

        <div class="tl-policy__overview">
          <p :if={@inspected_at} class="tl-policy__hint">
            Inspected <time datetime={Presentation.exact_time(@inspected_at)}><%= Presentation.human_time(@inspected_at) %></time>
          </p>

        <p :if={@report.tables == []} class="tl-policy__hint">
          No configured redaction policies were found for this inspection.
        </p>

        <p :if={@report.summary.could_not_introspect > 0} class="tl-policy__hint">
          Deployed policy could not be inspected. Retry before treating policy as matched.
        </p>

        <p :if={@report.unconfigured_deployed_count > 0} class="tl-policy__hint">
          <%= @report.unconfigured_deployed_count %> deployed <%= if @report.unconfigured_deployed_count == 1, do: "table has", else: "tables have" %> no configured policy to compare.
        </p>

        <p class="tl-policy__scope-note">
          This inspection compares current deployed trigger definitions only. It does not establish whether historical audit rows or downstream exports were redacted.
        </p>

        <dl :if={!@empty?} class="tl-policy__counts">
          <div>
            <dt>Tables with drift</dt>
            <dd><%= @report.summary.drift_detected %></dd>
          </div>
          <div>
            <dt>Could not inspect</dt>
            <dd><%= @report.summary.could_not_introspect %></dd>
          </div>
          <div>
            <dt>Match policy</dt>
            <dd><%= @report.summary.config_matches_deployed %></dd>
          </div>
        </dl>

        <div :if={@actions != []} class="tl-cluster tl-cluster--start">
          <UI.Actions.link :for={action <- @actions} navigate={action.path} inert={@static_preview}>
            <%= action.label %>
          </UI.Actions.link>
        </div>
        </div>
      </section>
      """
    end

    defp redaction_all_clear?(summary) do
      summary.config_matches_deployed > 0 and summary.drift_detected == 0 and
        summary.could_not_introspect == 0
    end

    defp redaction_contextual_actions(assigns) do
      [
        if(assigns.coverage_enabled and assigns.base_path,
          do: %{
            path: coverage_path(assigns.base_path, assigns.schema),
            label: "Check coverage"
          }
        ),
        if(assigns.evidence_enabled and assigns.base_path,
          do: %{
            path: "#{assigns.base_path}/evidence?subject=redaction_policy",
            label: "View results"
          }
        )
      ]
      |> Enum.reject(&is_nil/1)
    end

    defp status_variant(:config_matches_deployed), do: "success"
    defp status_variant(_status), do: "warning"

    # A table name can hold characters a selector can't.
    defp row_id(table), do: "tl-policy-row-" <> Base.encode16(table, case: :lower)

    defp row_modifier(:drift_detected), do: "tl-policy__row--drift"
    defp row_modifier(:could_not_introspect), do: "tl-policy__row--introspect"
    defp row_modifier(:config_matches_deployed), do: "tl-policy__row--match"

    defp status_label(:drift_detected), do: "Drift detected"
    defp status_label(:could_not_introspect), do: "Could not inspect"
    defp status_label(:config_matches_deployed), do: "Deployed matches config"

    defp columns_label([]), do: "none"
    defp columns_label(columns), do: Enum.join(columns, ", ")

    defp deployed_columns_label(nil, _field), do: "not available"
    defp deployed_columns_label(policy, field), do: columns_label(Map.get(policy, field, []))

    defp placeholder_label(_placeholder, []), do: "not used"
    defp placeholder_label(placeholder, _mask), do: placeholder

    defp deployed_placeholder_label(nil), do: "not available"
    defp deployed_placeholder_label(%{mask: []}), do: "not used"
    defp deployed_placeholder_label(%{mask_placeholder: placeholder}), do: placeholder

    defp timeline_table_path(base_path, table, "public") do
      "#{base_path}/timeline?#{URI.encode_query(%{"table" => table})}"
    end

    defp timeline_table_path(base_path, table, schema) do
      "#{base_path}/timeline?#{URI.encode_query([{"table_schema", schema}, {"table", table}])}"
    end

    # Tint only the cells that actually diverge, and only on a real drift row,
    # so the eye lands on the mismatch instead of scanning identical text.
    defp diff_cell_class(%{status: :drift_detected, diff: diff}, side, field) do
      if cell_drifted?(diff, side, field), do: "tl-policy__cell--drift"
    end

    defp diff_cell_class(_row, _side, _field), do: nil

    defp cell_drifted?(diff, :config, :exclude),
      do: Map.get(diff, :exclude_only_in_config, []) != []

    defp cell_drifted?(diff, :deployed, :exclude),
      do: Map.get(diff, :exclude_only_in_deployed, []) != []

    defp cell_drifted?(diff, :config, :mask), do: Map.get(diff, :mask_only_in_config, []) != []

    defp cell_drifted?(diff, :deployed, :mask),
      do: Map.get(diff, :mask_only_in_deployed, []) != []

    defp cell_drifted?(diff, _side, :placeholder), do: Map.get(diff, :placeholder_mismatch, false)
    defp cell_drifted?(_diff, _side, _field), do: false
  end
end
