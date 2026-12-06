if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.ExportStatusLive.Components do
    @moduledoc false

    # The export job list for the Exports page, with the display helpers that only
    # this markup reads.

    use Phoenix.Component

    alias Threadline.OperatorSurface.Components.Icon
    alias Threadline.OperatorSurface.Presentation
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
          Export history is unavailable because this session has no identifiable actor.
        <% else %>
          Export history could not be loaded. Your saved jobs are unchanged; try refreshing this page.
        <% end %>
        <button
          type="button"
          class="tl-button tl-button--secondary"
          phx-click="refresh_jobs"
          inert={@static_preview}
        >
          Refresh export history
        </button>
      </UI.Display.alert>
      """
    end

    attr(:id, :string, default: "export-jobs")
    attr(:job_groups, :list, required: true)
    attr(:base_path, :string, default: nil)
    attr(:static_preview, :boolean, default: false)

    def job_history(assigns) do
      ~H"""
      <section id={@id} class="tl-export-history" aria-label="Recent export jobs" data-testid="export-jobs">
        <section :for={group <- @job_groups} class="tl-job-group" data-testid="export-readiness-group">
          <header class="tl-job-group__header">
            <h2 class="tl-job-group__title">{group.title}</h2>
            <span>{length(group.jobs)} {if length(group.jobs) == 1, do: "job", else: "jobs"}</span>
          </header>

          <UI.Display.stack gap="inline">
            <.export_job
              :for={job <- group.jobs}
              id={if @id == "export-jobs", do: "export-job-#{job.id}", else: "#{@id}-job-#{job.id}"}
              job={job}
              base_path={@base_path}
              static_preview={@static_preview}
            />
          </UI.Display.stack>
        </section>
      </section>
      """
    end

    attr(:id, :string, required: true)
    attr(:job, :map, required: true)
    attr(:base_path, :string, required: true)
    attr(:static_preview, :boolean, required: true)

    defp export_job(assigns) do
      query_params = safe_query_params(assigns.job.query_params)
      readiness = Presentation.export_readiness(assigns.job)
      status = Presentation.export_status_label(assigns.job)

      assigns =
        assign(assigns,
          query_params: query_params,
          filters: Presentation.query_pairs(query_params),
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
            |> String.replace_prefix("tl-chip--", ""),
          actor_path: actor_path(assigns.base_path, assigns.job.actor_ref)
        )

      ~H"""
      <UI.Display.card id={@id} class="tl-export-job" role="article" data-testid="export-job">
        <:title>{Presentation.export_summary(@query_params)}</:title>
        <:meta>
          <UI.Display.badge variant={@badge_variant} role="status">{@badge_label}</UI.Display.badge>
          <span :if={@readiness == :unavailable and @status != @badge_label} role="status">{@status}</span>
        </:meta>

        <UI.Display.stack gap="inline">
          <dl class="tl-job__meta" aria-label="Export job timestamps">
            <div>
              <dt>Started</dt>
              <dd><.time_label value={@job.started_at} empty="Not started" /></dd>
            </div>
            <div :if={@job.completed_at}>
              <dt>{if @readiness == :needs_attention, do: "Finished", else: "Completed"}</dt>
              <dd><.time_label value={@job.completed_at} empty="Not completed" /></dd>
            </div>
            <div :if={@job.status == "completed" || @job.expires_at}>
              <dt>Expires</dt>
              <dd><.time_label value={@job.expires_at} empty="No expiration" /></dd>
            </div>
          </dl>

          <UI.Display.kv class="tl-export-job__details" aria-label="Export details">
            <:item key="Requested by">
              <UI.Display.ref value={@job.actor_ref} kind="actor" inline copy_label="Copy actor ref" />
              <UI.Actions.link :if={@actor_path} href={@actor_path} inert={@static_preview} class="tl-export-job__actor">
                View actor activity
              </UI.Actions.link>
            </:item>
            <:item :for={{key, value} <- @filters} key={filter_label(key)}>
              <UI.Display.ref value={value} inline copy_label={"Copy #{filter_label(key)}"} />
            </:item>
            <:item :if={@filters == []} key="Filters">Full timeline</:item>
          </UI.Display.kv>

          <UI.Display.alert :if={@readiness == :needs_attention} variant="error">
            <strong>Export failed.</strong>
            Reopen the source search, adjust filters if needed, and queue a new export.
          </UI.Display.alert>
        </UI.Display.stack>

        <:actions>
          <.link
            :if={@readiness == :ready}
            {download_link_attrs(%{base_path: @base_path, job: @job})}
            inert={@static_preview}
            target="_blank"
            rel="noopener"
          >
            <Icon.icon name={:download} class="tl-button__icon" />
            Download export
          </.link>
          <UI.Actions.link href={timeline_search_path(@base_path, @query_params)} inert={@static_preview}>
            Reopen source search
          </UI.Actions.link>
        </:actions>
      </UI.Display.card>
      """
    end

    defp filter_label("correlation_id"), do: "Correlation ID"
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

    defp actor_path(base_path, %Threadline.Semantics.ActorRef{type: type, id: id})
         when is_binary(base_path) and not is_nil(id) do
      "#{base_path}/actors/#{URI.encode_www_form(to_string(type))}/#{URI.encode_www_form(to_string(id))}"
    end

    defp actor_path(base_path, %{"type" => type, "id" => id})
         when is_binary(base_path) and not is_nil(id) do
      "#{base_path}/actors/#{URI.encode_www_form(to_string(type))}/#{URI.encode_www_form(to_string(id))}"
    end

    defp actor_path(_base_path, _actor_ref), do: nil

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
