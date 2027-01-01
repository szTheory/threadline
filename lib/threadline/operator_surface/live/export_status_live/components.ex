if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.ExportStatusLive.Components do
    @moduledoc false

    # The export job list for the Exports page, with the display helpers that only
    # this markup reads.

    use Phoenix.Component

    alias Threadline.OperatorSurface.Components.Icon
    alias Threadline.OperatorSurface.Presentation
    alias Threadline.OperatorSurface.Script
    alias Threadline.OperatorSurface.UI
    alias Threadline.Query.FilterParams

    attr(:base_path, :string, required: true)
    attr(:static_preview, :boolean, default: false)

    def scoped_history_unavailable(assigns) do
      ~H"""
      <UI.Display.alert variant="info">
        Export job history isn’t available for this scoped view.
        <.link navigate={"#{@base_path}/timeline"} inert={@static_preview} class="tl-button tl-button--secondary">
          Return to Timeline
        </.link>
        Download scoped data as CSV, JSON, or NDJSON from Timeline.
      </UI.Display.alert>
      """
    end

    def history_loading(assigns) do
      ~H"""
      <p class="tl-status" role="status" aria-live="polite">Loading export jobs…</p>
      """
    end

    attr(:base_path, :string, required: true)
    attr(:static_preview, :boolean, default: false)

    def history_empty(assigns) do
      ~H"""
      <UI.Data.empty_state variant="never" role="status" icon={:history}>
        <:title>No export jobs</:title>
        Start an export from Timeline to see its status here.
        <:actions>
          <UI.Actions.link navigate={"#{@base_path}/timeline"} inert={@static_preview}>
            Open Timeline
          </UI.Actions.link>
        </:actions>
      </UI.Data.empty_state>
      """
    end

    attr(:actor_unavailable, :boolean, default: false)
    attr(:static_preview, :boolean, default: false)

    def history_error(assigns) do
      ~H"""
      <UI.Display.alert variant="error">
        <%= if @actor_unavailable do %>
          Export history isn’t available because Threadline can’t tell who you are. Ask your developers to identify signed-in users.
        <% else %>
          Export history could not be loaded. Your saved jobs are unchanged; try refreshing this page.
          <button
            type="button"
            class="tl-button tl-button--secondary"
            phx-click="refresh_jobs"
            inert={@static_preview}
          >
            Refresh export history
          </button>
        <% end %>
      </UI.Display.alert>
      """
    end

    attr(:id, :string, default: "export-jobs")
    attr(:job_groups, :list, required: true)
    attr(:base_path, :string, default: nil)
    attr(:static_preview, :boolean, default: false)

    attr(:preview_search, :string, default: nil)

    def job_history(assigns) do
      assigns =
        assign(assigns, :search_value, if(assigns.static_preview, do: assigns.preview_search))

      ~H"""
      <section id={@id} class="tl-export-history" aria-label="Recent exports" data-testid="export-jobs">
        <div :if={@search_value || Script.enabled?()} id={"#{@id}-search"} class="tl-export-history__search" phx-update="ignore" hidden={is_nil(@search_value) and not @static_preview} data-tl-export-search-control>
          <UI.Form.field
            id={"#{@id}-query"}
            name="export_search"
            type="search"
            label="Search recent exports"
            value={@search_value}
            readonly={is_binary(@search_value)}
            placeholder="Search by request ID or table"
            autocomplete="off"
            data-tl-export-search
          />
        </div>
        <p class="tl-status" role="status" hidden data-tl-export-empty>No recent exports match your search.</p>

        <section :for={group <- @job_groups} class="tl-job-group" data-testid="export-readiness-group" data-tl-export-group>
          <header class="tl-job-group__header">
            <h2 class="tl-job-group__title">{group.title}</h2>
          </header>

          <div class="tl-export-history__rows">
            <.export_job
              :for={job <- group.jobs}
              id={if @id == "export-jobs", do: "export-job-#{job.id}", else: "#{@id}-job-#{job.id}"}
              job={job}
              base_path={@base_path}
              static_preview={@static_preview}
            />
          </div>
        </section>
      </section>
      """
    end

    attr(:id, :string, required: true)
    attr(:job, :map, required: true)
    attr(:base_path, :string, required: true)
    attr(:static_preview, :boolean, required: true)

    attr(:detail, :boolean, default: false)

    defp export_job(assigns) do
      query_params = safe_query_params(assigns.job.query_params)
      readiness = Presentation.export_readiness(assigns.job)
      status = Presentation.export_status_label(assigns.job)

      assigns =
        assign(assigns,
          title: Presentation.export_summary(query_params),
          query_params: query_params,
          filters: visible_filters(query_params, assigns.detail),
          readiness: readiness,
          status: status,
          badge_label:
            if(readiness == :preparing,
              do: status,
              else: Presentation.status_label(assigns.job.status)
            ),
          badge_variant:
            assigns.job.status
            |> Presentation.status_modifier()
            |> String.replace_prefix("tl-chip--", "")
        )

      ~H"""
      <article
        id={@id}
        class="tl-export-job"
        data-testid="export-job"
        data-tl-export-match={Enum.join([@title, @job.id, @status | Map.values(@query_params)], " ")}
        aria-label={if @detail, do: "Export details"}
        aria-labelledby={unless @detail, do: "#{@id}-title"}
      >
        <div class="tl-export-job__body">
          <header class="tl-export-job__header">
            <h3 :if={!@detail} id={"#{@id}-title"}>
              <.link href={"#{@base_path}/exports?job=#{URI.encode_www_form(@job.id)}"} class="tl-link" inert={@static_preview}>
                {@title}
              </.link>
            </h3>
            <UI.Display.badge variant={@badge_variant} role="status">{@badge_label}</UI.Display.badge>
            <span :if={@readiness == :unavailable and @status != @badge_label} role="status">{@status}</span>
          </header>

          <dl class="tl-export-job__details" aria-label="Export dates">
            <div>
              <dt>Requested</dt>
              <dd><.time_label value={@job.inserted_at} empty="Time unavailable" /></dd>
            </div>
            <div :if={@detail && @job.expires_at}>
              <dt>Expires</dt>
              <dd><.time_label value={@job.expires_at} empty="No expiration" /></dd>
            </div>
          </dl>

          <dl :if={@filters != []} class="tl-export-job__details" aria-label="Export filters">
            <div :for={{key, value} <- @filters}>
              <dt>{filter_label(key)}</dt>
              <dd><UI.Display.ref value={value} inline copy_label={"Copy #{filter_label(key)}"} /></dd>
            </div>
          </dl>

          <p :if={@detail && @readiness == :needs_attention} class="tl-export-job__failure">
            <strong>Export failed.</strong> Return to Timeline to try again with the same filters.
          </p>
          <p :if={@detail} class="tl-export-job__failure">
            <UI.Actions.link href={timeline_search_path(@base_path, @query_params)} inert={@static_preview}>
              View in Timeline
            </UI.Actions.link>
          </p>
        </div>

        <div :if={@readiness == :ready} class="tl-export-job__actions">
          <.link
            {download_link_attrs(%{base_path: @base_path, job: @job})}
            inert={@static_preview}
            target="_blank"
            rel="noopener"
          >
            <Icon.icon name={:download} class="tl-button__icon" />
            Download export
          </.link>
        </div>
      </article>
      """
    end

    attr(:id, :string, default: "export-detail")
    attr(:job, :map, required: true)
    attr(:base_path, :string, required: true)
    attr(:back_href, :string, default: nil)
    attr(:static_preview, :boolean, default: false)

    def job_detail(assigns) do
      ~H"""
      <UI.Page.page_header
        title={Presentation.export_summary(safe_query_params(@job.query_params))}
        breadcrumbs={[
          %{label: "Exports", href: @back_href || "#{@base_path}/exports", inert: @static_preview and is_nil(@back_href)},
          %{label: "Export details"}
        ]}
      />
      <.export_job id={@id} job={@job} base_path={@base_path} static_preview={@static_preview} detail />
      """
    end

    attr(:base_path, :string, required: true)
    attr(:static_preview, :boolean, default: false)

    # Fixed words only: a job id that is unknown, or another actor's, reveals nothing.
    def job_unavailable(assigns) do
      ~H"""
      <UI.Page.page_header
        title="Export unavailable"
        breadcrumbs={[
          %{label: "Exports", href: "#{@base_path}/exports", inert: @static_preview},
          %{label: "Export details"}
        ]}
      >
        <:lede>Choose another export from the list.</:lede>
      </UI.Page.page_header>
      """
    end

    defp visible_filters(params, true), do: Presentation.query_pairs(params)

    defp visible_filters(%{"correlation_id" => id} = params, false) do
      if Map.has_key?(params, "table") || String.length(id) > 36,
        do: [{"correlation_id", id}],
        else: []
    end

    defp visible_filters(_params, false), do: []

    defp filter_label("correlation_id"), do: "Request or job ID"
    defp filter_label("actor_id"), do: "Actor ID"
    defp filter_label("subject_id"), do: "Subject ID"
    defp filter_label(key), do: key |> String.replace("_", " ") |> String.capitalize()

    attr(:value, :any, required: true)
    attr(:empty, :string, required: true)

    defp time_label(assigns) do
      ~H"""
      <%= if @value do %>
        <time datetime={Presentation.exact_time(@value)} title={Presentation.exact_time(@value)}>
          <%= Presentation.human_time(@value, empty: @empty) %>
        </time>
      <% else %>
        <span class="tl-muted"><%= @empty %></span>
      <% end %>
      """
    end

    defp timeline_search_path(base_path, params) when is_map(params) do
      case safe_timeline_query(params) do
        "" -> "#{base_path}/timeline"
        query -> "#{base_path}/timeline?#{query}"
      end
    end

    defp safe_timeline_query(params) do
      with {:ok, filters} <- FilterParams.parse(params),
           :ok <- safe_validate(filters) do
        params
        |> FilterParams.filters_raw_from_params()
        |> FilterParams.canonical_query()
      else
        _error -> ""
      end
    end

    defp safe_query_params(params) do
      case safe_timeline_query(params) do
        "" -> %{}
        query -> URI.decode_query(query)
      end
    end

    defp safe_validate(filters) do
      Threadline.Query.validate_timeline_filters!(filters)
      :ok
    rescue
      ArgumentError -> {:error, :invalid_filters}
    end

    defp download_link_attrs(%{base_path: base_path, job: job}) do
      [
        href: "#{base_path}/exports/download/#{job.id}",
        class: "tl-button tl-button--primary tl-button--compact"
      ]
    end
  end
end
