if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.EvidenceLive do
    @moduledoc false

    use Phoenix.LiveView

    # This page declares its own form capability. Adding a form control must update
    # this declaration so the form-policy contract fails in the same diff. See
    # test/threadline/operator_surface/ui_form_policy_contract_test.exs.
    Module.register_attribute(__MODULE__, :ui_form_policy, persist: true)
    @ui_form_policy :formless

    alias Threadline.Evidence
    alias Threadline.Evidence.Proof
    alias Threadline.Evidence.Subject
    alias Threadline.OperatorSurface.Presentation
    alias Threadline.OperatorSurface.UI
    alias Threadline.OperatorSurface.Unsupported
    alias Threadline.StorageSchema

    @evidence_source_query "source=evidence"

    def mount(_params, _session, socket) do
      {:ok,
       socket
       |> assign(:base_path, nil)
       |> assign(:request, %{subject: nil, subject_ref: nil, mode: :latest})
       |> assign(:groups, [])
       |> assign(:read_unavailable, false)
       |> assign(:form_error, nil)}
    end

    def handle_params(params, uri, socket) do
      uri_parsed = URI.parse(uri)
      base_path = (uri_parsed.path || "") |> String.replace_suffix("/evidence", "")
      socket = assign(socket, :base_path, base_path)

      if socket.assigns[:threadline_evidence_enabled] do
        case parse_request(params) do
          {:ok, request} ->
            socket =
              socket
              |> assign(:request, request)
              |> assign(:form_error, nil)

            {:noreply, load_records(socket, request)}

          {:error, message} ->
            {:noreply,
             socket
             |> assign(:request, %{subject: nil, subject_ref: nil, mode: :latest})
             |> assign(:groups, [])
             |> assign(:read_unavailable, false)
             |> assign(:form_error, message)}
        end
      else
        {:noreply, socket}
      end
    end

    def handle_event("retry", _params, %{assigns: %{threadline_evidence_enabled: true}} = socket) do
      {:noreply, load_records(socket, socket.assigns.request)}
    end

    def handle_event("retry", _params, socket), do: {:noreply, socket}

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
        current={nav_current(@request)}
        main_class="tl-page"
        script
      >
        <.presentation
          evidence_enabled={@threadline_evidence_enabled}
          base_path={@base_path}
          request={@request}
          groups={@groups}
          read_unavailable={@read_unavailable}
          form_error={@form_error}
          exports_enabled={@threadline_exports_enabled}
          coverage_enabled={@threadline_coverage_enabled}
        />
      </UI.Page.shell>
      """
    end

    # Cleanup evidence belongs to Audit cleanup: the sidebar stays on it and a
    # breadcrumb leads back. Evidence for other subjects keeps its own place.
    @doc false
    def nav_current(%{subject: "retention_run"}), do: :retention
    def nav_current(_request), do: :evidence

    defp evidence_breadcrumbs(%{subject: "retention_run", mode: mode}, base_path, static_preview) do
      [
        %{label: "Audit cleanup", href: "#{base_path}/policy/retention", inert: static_preview},
        %{label: if(mode == :history, do: "All cleanup results", else: "Cleanup results")}
      ]
    end

    defp evidence_breadcrumbs(_request, _base_path, _static_preview), do: []

    defp evidence_title(%{subject: "retention_run", mode: :history}), do: "All cleanup results"
    defp evidence_title(%{subject: "retention_run"}), do: "Cleanup results"
    defp evidence_title(%{mode: :history}), do: "All results"
    defp evidence_title(_request), do: "Results"

    defp show_group_title?(%{subject: "retention_run"}), do: false
    defp show_group_title?(_request), do: true

    @doc false
    attr(:evidence_enabled, :boolean, default: true)
    attr(:base_path, :string, default: nil)
    attr(:request, :map, required: true)
    attr(:groups, :list, default: [])
    attr(:read_unavailable, :boolean, default: false)
    attr(:form_error, :string, default: nil)
    attr(:exports_enabled, :boolean, default: false)
    attr(:coverage_enabled, :boolean, default: false)
    attr(:static_preview, :boolean, default: false)

    def presentation(assigns) do
      ~H"""
      <%= if @evidence_enabled do %>
        <div class="tl-evidence">
          <%= if not_found_detail?(@request, @groups, @read_unavailable, @form_error) do %>
            <UI.Page.breadcrumbs
              :if={evidence_breadcrumbs(@request, @base_path, @static_preview) != []}
              crumbs={evidence_breadcrumbs(@request, @base_path, @static_preview)}
            />
            <.not_found request={@request} body={@form_error} />
          <% else %>
            <%= if @read_unavailable do %>
              <UI.Page.breadcrumbs
                :if={evidence_breadcrumbs(@request, @base_path, @static_preview) != []}
                crumbs={evidence_breadcrumbs(@request, @base_path, @static_preview)}
              />
              <.read_failure static_preview={@static_preview} />
            <% else %>
              <UI.Page.page_header
                title={evidence_title(@request)}
                breadcrumbs={evidence_breadcrumbs(@request, @base_path, @static_preview)}
              />

              <.evidence_navigation
                base_path={@base_path}
                request={@request}
                exports_enabled={@exports_enabled}
                static_preview={@static_preview}
              />

              <div :if={is_map(@request.subject_ref) and @request.mode == :history and @groups != []} class="tl-evidence__selection">
                <strong>{selection_label(@request)}</strong>
                <UI.Display.ref value={@request.subject_ref} display_value={reference_label(@request.subject_ref)} copy_label="Copy reference" title={Jason.encode!(@request.subject_ref)} inline />
              </div>

              <.evidence_results
                request={@request}
                base_path={@base_path}
                groups={@groups}
                coverage_enabled={@coverage_enabled}
                static_preview={@static_preview}
              />
            <% end %>
          <% end %>
        </div>
      <% else %>
        <Threadline.OperatorSurface.Components.UnsupportedView.unsupported_view
          descriptor={Unsupported.descriptor(:evidence_unavailable)}
        />
      <% end %>
      """
    end

    attr(:request, :map, required: true)
    attr(:body, :string, default: nil)

    defp not_found(assigns) do
      ~H"""
      <div class="tl-page-state">
        <Threadline.OperatorSurface.Components.Icon.icon
          name={:evidence}
          class="tl-page-state__icon"
        />
        <h1 class="tl-page-state__title">{no_match_title(@request)}</h1>
        <p class="tl-page-state__body">{@body || no_match_copy(@request)}</p>
      </div>
      """
    end

    attr(:static_preview, :boolean, default: false)

    defp read_failure(assigns) do
      ~H"""
      <div class="tl-page-state" role="alert" data-testid="evidence-unavailable">
        <Threadline.OperatorSurface.Components.Icon.icon
          name={:cloud_off}
          class="tl-page-state__icon"
        />
        <h1 class="tl-page-state__title">Results unavailable</h1>
        <p class="tl-page-state__body">
          <%= if @static_preview do %>
            Threadline couldn’t load the saved results.
          <% else %>
            Threadline couldn’t load the saved results. Try again.
          <% end %>
        </p>
        <div :if={!@static_preview} class="tl-page-state__actions">
          <button
            type="button"
            class="tl-button tl-button--compact tl-button--secondary"
            phx-click="retry"
          >
            Retry
          </button>
        </div>
      </div>
      """
    end

    defp evidence_results(assigns) do
      ~H"""
      <%= if @groups == [] do %>
        <UI.Data.empty_state variant="no_data" role="status" icon={:funnel} class="tl-empty--flush">
          <:title>{no_match_title(@request)}</:title>
          <%= no_match_copy(@request) %>
        </UI.Data.empty_state>
      <% else %>
        <section :for={group <- @groups} class="tl-evidence__group">
          <h2 :if={show_group_title?(@request)} class="tl-evidence__group-title">{evidence_subject_label(group.title)}</h2>
          <div class="tl-record-list" data-testid="evidence-table">
            <.saved_evidence
              :for={row <- group.rows}
              row={row}
              show_reference={@request.mode != :history}
              static_preview={@static_preview}
            />
          </div>
          <footer
            :if={show_subject_link?(@request) or group_action(@base_path, @request, group.title, @coverage_enabled)}
            class="tl-cluster tl-cluster--start tl-evidence__group-footer"
          >
            <.link
              :if={show_subject_link?(@request)}
              patch={subject_path(@base_path, group.title)}
              inert={@static_preview}
              class="tl-link tl-link--deep"
            >
              See only {evidence_subject_label(group.title)}
            </.link>
            <%= if action = group_action(@base_path, @request, group.title, @coverage_enabled) do %>
              <UI.Actions.link href={action.path} inert={@static_preview}>{action.label}</UI.Actions.link>
            <% end %>
          </footer>
        </section>
      <% end %>
      """
    end

    @doc false
    attr(:row, :map, required: true)
    attr(:show_reference, :boolean, default: true)

    attr(:static_preview, :boolean, default: false)

    def saved_evidence(assigns) do
      assigns = assign(assigns, :identity, record_identity(assigns.row.subject_ref))

      ~H"""
      <article class="tl-record-card tl-evidence__record">
        <header class="tl-evidence__record-header">
          <p class="tl-evidence__record-status">
            <span class={["tl-chip", Presentation.status_modifier(@row.summary_status)]}>
              {@row.proof_label}
            </span>
            <span
              :if={@row.verdict_status != "proven"}
              class={["tl-chip", Presentation.status_modifier(@row.verdict_status)]}
            >
              {Presentation.status_label(@row.verdict_status)}
            </span>
            <span :if={@identity.context} class="tl-evidence__record-org">{@identity.context}</span>
          </p>
          <h3 :if={@show_reference} class="tl-record-card__title tl-evidence__record-title">
            <UI.Display.inline_copy
              value={@row.subject_ref_json}
              label="Copy reference"
              hint={@identity.title}
            >
              <code
                class="tl-secondary-ref"
                data-tl-copy={@row.subject_ref_json}
                title={@row.subject_ref_json}
              >
                {@identity.title || @row.proof_label}
              </code>
            </UI.Display.inline_copy>
          </h3>
        </header>
        <dl class="tl-evidence__facts">
          <div>
            <dt>Recorded</dt>
            <dd>
              <time datetime={Presentation.exact_time(@row.recorded_at)} title={Presentation.exact_time(@row.recorded_at)}>{Presentation.human_time(@row.recorded_at)}</time>
            </dd>
          </div>
          <div>
            <dt>Recorded by</dt>
            <dd>{@row.recorded_provenance}</dd>
          </div>
        </dl>
      </article>
      """
    end

    defp parse_request(params) do
      with {:ok, subject} <- parse_subject(Map.get(params, "subject")),
           {:ok, subject_ref} <- parse_subject_ref(Map.get(params, "subject_ref_json")),
           {:ok, mode} <- parse_mode(Map.get(params, "mode", "latest")),
           :ok <- validate_request_shape(subject, subject_ref, mode) do
        {:ok, %{subject: subject, subject_ref: subject_ref, mode: mode}}
      end
    end

    defp parse_subject(nil), do: {:ok, nil}
    defp parse_subject(""), do: {:ok, nil}

    defp parse_subject(subject) do
      case Subject.validate(subject) do
        :ok ->
          {:ok, subject}

        {:error, {:unsupported_subject, value}} ->
          {:error, "Unsupported evidence subject: #{inspect(value)}"}
      end
    end

    defp parse_subject_ref(nil), do: {:ok, nil}
    defp parse_subject_ref(""), do: {:ok, nil}

    defp parse_subject_ref(payload) do
      case Jason.decode(payload) do
        {:ok, value} when is_map(value) -> {:ok, value}
        {:ok, _other} -> {:error, "subject_ref_json must decode to a JSON object."}
        {:error, error} -> {:error, "Invalid subject_ref_json: #{Exception.message(error)}"}
      end
    end

    defp parse_mode("latest"), do: {:ok, :latest}
    defp parse_mode("history"), do: {:ok, :history}
    defp parse_mode(mode), do: {:error, "Unsupported evidence mode: #{inspect(mode)}"}

    defp validate_request_shape(nil, nil, :latest), do: :ok
    defp validate_request_shape(subject, nil, :latest) when is_binary(subject), do: :ok

    defp validate_request_shape(subject, subject_ref, :latest)
         when is_binary(subject) and is_map(subject_ref),
         do: :ok

    defp validate_request_shape(subject, subject_ref, :history)
         when is_binary(subject) and is_map(subject_ref),
         do: :ok

    defp validate_request_shape(nil, subject_ref, _mode) when is_map(subject_ref) do
      {:error, "subject_ref_json requires a subject filter."}
    end

    defp validate_request_shape(subject, nil, :history) when is_binary(subject) do
      {:error, "This link doesn’t point to a saved result."}
    end

    defp validate_request_shape(nil, nil, :history) do
      {:error, "History drill-down requires a subject filter."}
    end

    defp fetch_records(
           %{subject: nil, subject_ref: nil, mode: :latest},
           repo,
           storage_schema_opts
         ) do
      Evidence.list_overview([], evidence_opts(repo, storage_schema_opts))
    end

    defp fetch_records(
           %{subject: subject, subject_ref: nil, mode: :latest},
           repo,
           storage_schema_opts
         ) do
      Evidence.list_latest_subject_refs(subject, evidence_opts(repo, storage_schema_opts))
    end

    defp fetch_records(
           %{subject: subject, subject_ref: subject_ref, mode: :latest},
           repo,
           storage_schema_opts
         ) do
      case Evidence.get_latest_subject_ref(
             subject,
             subject_ref,
             evidence_opts(repo, storage_schema_opts)
           ) do
        nil -> []
        record -> [record]
      end
    end

    defp fetch_records(
           %{subject: subject, subject_ref: subject_ref, mode: :history},
           repo,
           storage_schema_opts
         ) do
      Evidence.list_subject_ref_history(
        subject,
        subject_ref,
        evidence_opts(repo, storage_schema_opts)
      )
    end

    defp build_groups(records) do
      records
      |> Enum.map(&presentation_row/1)
      |> Enum.group_by(& &1.subject)
      |> Enum.sort_by(fn {subject, _rows} -> subject end)
      |> Enum.map(fn {subject, rows} ->
        %{title: subject, rows: rows}
      end)
    end

    defp load_records(socket, request) do
      case read_records(request, resolve_repo(socket), storage_schema_opts(socket)) do
        {:ok, records} ->
          socket
          |> assign(:groups, build_groups(records))
          |> assign(:read_unavailable, false)

        {:error, :unavailable} ->
          socket
          |> assign(:groups, [])
          |> assign(:read_unavailable, true)
      end
    end

    defp read_records(request, repo, storage_schema_opts) do
      {:ok, fetch_records(request, repo, storage_schema_opts)}
    rescue
      DBConnection.ConnectionError -> {:error, :unavailable}
    end

    defp no_match_title(%{subject: "retention_run", subject_ref: subject_ref})
         when is_map(subject_ref),
         do: "Cleanup result not found"

    defp no_match_title(%{subject: "retention_run"}), do: "No cleanup results yet"

    defp no_match_title(%{subject_ref: subject_ref}) when is_map(subject_ref),
      do: "Result not found"

    defp no_match_title(_request), do: "No results yet"

    defp no_match_copy(%{subject_ref: subject_ref}) when is_map(subject_ref) do
      "This result doesn’t exist or may have been removed."
    end

    defp no_match_copy(_request), do: "Saved results will appear here when your app records them."

    @doc false
    def presentation_row(record) when is_map(record) do
      presented = Proof.present_record(record)

      %{
        id: record.id,
        subject: presented.subject,
        subject_ref: presented.subject_ref,
        subject_ref_json: Jason.encode!(presented.subject_ref),
        summary_status: presented.summary_status,
        proof_label: proof_label(presented),
        recorded_at: record.recorded_at,
        recorded_provenance: recorded_provenance_summary(record),
        verdict_status: presented.verdict_status
      }
    end

    defp recorded_provenance_summary(%{provenance: metadata})
         when metadata == nil or metadata == %{},
         do: "No recorded provenance metadata."

    defp recorded_provenance_summary(%{subject: subject, provenance: metadata})
         when subject in ~w(redaction_policy trigger_coverage retention_run retention_policy export_delivery support_scope_posture) and
                is_map(metadata) do
      entrypoint = "record_" <> subject

      if metadata["writer"] == "threadline" and metadata["entrypoint"] == entrypoint do
        "Threadline"
      else
        "Custom or unrecognized recorded metadata (values hidden)."
      end
    end

    defp recorded_provenance_summary(_record),
      do: "Custom or unrecognized recorded metadata (values hidden)."

    defp proof_label(%{subject: "export_delivery", summary_status: status})
         when status in ["failed", "error", "unsupported"] do
      "Failed export evidence"
    end

    defp proof_label(%{summary_status: status}), do: Presentation.status_label(status)

    defp resolve_repo(socket) do
      socket.assigns[:threadline_repo] ||
        Application.get_env(:threadline, :ecto_repos, []) |> List.first() || Threadline.Repo
    end

    defp storage_schema_opts(_socket), do: [storage_schema: StorageSchema.get()]

    defp evidence_opts(repo, storage_schema_opts),
      do: Keyword.put(storage_schema_opts, :repo, repo)

    defp show_subject_link?(%{subject: nil, mode: :latest}), do: true
    defp show_subject_link?(_request), do: false

    defp evidence_navigation(assigns) do
      assigns =
        assign(
          assigns,
          :carry_path,
          carry_to_exports_path(assigns.base_path, assigns.request, assigns.exports_enabled)
        )

      ~H"""
      <nav :if={@request.mode == :history or @carry_path} class="tl-cluster tl-cluster--start" aria-label="Results actions">
        <.link
          :if={@request.mode == :history and @request.subject}
          patch={latest_path(@base_path, @request.subject, @request.subject_ref)}
          inert={@static_preview}
          class="tl-link tl-link--deep"
        >
          Back to latest results
        </.link>
        <.link :if={@carry_path} navigate={@carry_path} inert={@static_preview} class="tl-link tl-link--deep">
          Carry to Exports
        </.link>
      </nav>
      """
    end

    @doc false
    def reference_label(%{"org_slug" => slug}) when is_binary(slug), do: slug
    def reference_label(_ref), do: nil

    # The saved result's own name: the run (or policy) it records, with the
    # organization as context. Subjects without either fall back to the
    # reference the copy control already carries.
    defp record_identity(ref) when is_map(ref) do
      title = Map.get(ref, "run_id") || Map.get(ref, "policy") || Map.get(ref, "org_slug")
      org = Map.get(ref, "org_slug")

      %{title: title, context: if(org && org != title, do: org)}
    end

    defp record_identity(_ref), do: %{title: nil, context: nil}

    defp not_found_detail?(request, groups, read_unavailable, form_error) do
      (is_map(request.subject_ref) or not is_nil(form_error)) and groups == [] and
        not read_unavailable
    end

    defp selection_label(%{subject: "retention_run"}), do: "Reference"
    defp selection_label(%{subject: subject}), do: evidence_subject_label(subject)

    defp evidence_subject_label("retention_run"), do: "Audit cleanup"
    defp evidence_subject_label("retention_policy"), do: "Retention policy"
    defp evidence_subject_label("redaction_policy"), do: "Redaction rules"
    defp evidence_subject_label("trigger_coverage"), do: "Audit coverage"
    defp evidence_subject_label("export_delivery"), do: "Export delivery"
    defp evidence_subject_label("support_scope_posture"), do: "Support access"
    defp evidence_subject_label(subject), do: subject

    defp group_action(_base_path, %{subject_ref: ref}, "retention_run", _coverage_enabled)
         when is_map(ref),
         do: nil

    # The saved result is readable without coverage permission; its link is not.
    defp group_action(_base_path, _request, "trigger_coverage", false), do: nil

    defp group_action(base_path, _request, subject, _coverage_enabled),
      do: support_action(base_path, subject)

    defp support_action(base_path, "retention_run") when is_binary(base_path),
      do: %{path: "#{base_path}/policy/retention", label: "Open Audit cleanup"}

    defp support_action(base_path, "redaction_policy") when is_binary(base_path),
      do: %{path: "#{base_path}/policy/redaction", label: "Check redaction"}

    defp support_action(base_path, "trigger_coverage") when is_binary(base_path),
      do: %{path: "#{base_path}/coverage", label: "Check coverage"}

    defp support_action(base_path, "export_job") when is_binary(base_path),
      do: %{path: "#{base_path}/exports", label: "Open exports"}

    defp support_action(base_path, "export_delivery") when is_binary(base_path),
      do: %{path: "#{base_path}/exports", label: "Open exports"}

    defp support_action(_base_path, _subject), do: nil

    defp subject_path(base_path, subject), do: "#{base_path}/evidence?subject=#{subject}"

    defp latest_path(base_path, subject, subject_ref) do
      params = %{
        "subject" => subject,
        "subject_ref_json" => Jason.encode!(subject_ref),
        "mode" => "latest"
      }

      "#{base_path}/evidence?#{URI.encode_query(params)}"
    end

    defp carry_to_exports_path(base_path, %{subject: nil}, true) when is_binary(base_path),
      do: nil

    defp carry_to_exports_path(base_path, request, true) when is_binary(base_path) do
      params =
        URI.decode_query(@evidence_source_query)
        |> maybe_put("subject", request.subject)
        |> maybe_put_subject_ref(request.subject_ref)
        |> maybe_put_mode(request.mode)

      "#{base_path}/exports?#{URI.encode_query(params)}"
    end

    defp carry_to_exports_path(_base_path, _request, _exports_enabled), do: nil

    defp maybe_put(params, _key, ""), do: params
    defp maybe_put(params, key, value), do: Map.put(params, key, value)

    defp maybe_put_subject_ref(params, nil), do: params

    defp maybe_put_subject_ref(params, subject_ref),
      do: Map.put(params, "subject_ref_json", Jason.encode!(subject_ref))

    defp maybe_put_mode(params, :history), do: Map.put(params, "mode", "history")
    defp maybe_put_mode(params, _mode), do: params
  end
end
