if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.RetentionHistoryLive.Components do
    @moduledoc false
    use Phoenix.Component
    alias Phoenix.LiveView.JS
    alias Threadline.OperatorSurface.Components.Icon
    alias Threadline.OperatorSurface.Live.EvidenceLive
    alias Threadline.OperatorSurface.Presentation
    alias Threadline.OperatorSurface.UI

    attr(:runs_state, :atom, required: true)
    attr(:retention_actions, :map, required: true)
    attr(:runs, :any, required: true)
    attr(:runs_count, :integer, required: true)
    attr(:default_limit, :integer, required: true)
    attr(:streamed, :boolean, default: true)
    attr(:table_id, :string, default: "retention-runs")
    attr(:static_preview, :boolean, default: false)

    attr(:show_deletion, :boolean,
      default: true,
      doc: "Offer to start a cleanup (the button and the failed-row shortcut)"
    )

    attr(:start_path, :string, default: nil, doc: "Where Start a cleanup leads")

    attr(:window_label, :string,
      default: nil,
      doc: "Retention window in plain words, such as `90 days`; nil when unknown"
    )

    attr(:cleanup_mode, :atom,
      default: nil,
      values: [nil, :scheduled, :stopped, :off],
      doc: "Whether cleanup runs on a schedule, is turned on but not running, or is off"
    )

    attr(:interval_label, :string,
      default: nil,
      doc: "How often scheduled cleanup runs, such as `hour`; only used when scheduled"
    )

    attr(:next_run_label, :string,
      default: nil,
      doc:
        "When the next scheduled cleanup runs, such as `Today, 3:00 PM UTC`; only used when scheduled"
    )

    attr(:latest_failure_id, :string,
      default: nil,
      doc:
        "Id of the newest cleanup when it failed, else nil. Only that row shows what to do next."
    )

    attr(:saved_results, :map,
      default: nil,
      doc:
        "nil hides the section. Otherwise `%{state: :loaded | :empty | :error, rows: [...], more?: boolean}`. The \"See all\" link shows only when `more?` is true."
    )

    slot(:notice)
    slot(:refresh_action)

    def retention_page(assigns) do
      ~H"""
      <div class="tl-retention-page">
        <UI.Page.page_header title="Audit cleanup">
          <:actions :if={@show_deletion and @start_path}>
            <button :if={@static_preview} type="button" class="tl-button tl-button--primary">Start a cleanup</button>
            <.link :if={!@static_preview} navigate={@start_path} class="tl-button tl-button--primary">Start a cleanup</.link>
          </:actions>
        </UI.Page.page_header>

        <div :if={@notice != []} class="tl-retention-page__notice">{render_slot(@notice)}</div>

        <UI.Data.empty_state
          :if={@cleanup_mode in [:off, :stopped]}
          icon={:archive}
          class="tl-retention-disabled"
          role="status"
          data-testid="retention-disabled"
        >
          <:title>
            <%= if @cleanup_mode == :off, do: "Automatic cleanup is off", else: "Automatic cleanup isn't running" %>
          </:title>
          <%= if @cleanup_mode == :off do %>
            Audit history keeps growing until you turn cleanup on in your app configuration.
          <% else %>
            Audit history keeps growing until your app starts the cleanup job.
          <% end %>
        </UI.Data.empty_state>

        <.settings_section cleanup_mode={@cleanup_mode} window_label={@window_label} interval_label={@interval_label} next_run_label={@next_run_label} table_id={@table_id} />

        <.cleanups_section
          :if={not (@runs_state == :empty and @cleanup_mode in [:off, :stopped])}
          runs_state={@runs_state}
          runs={@runs}
          runs_count={@runs_count}
          default_limit={@default_limit}
          streamed={@streamed}
          table_id={@table_id}
          latest_failure_id={@latest_failure_id}
          next_run_label={@next_run_label}
          show_deletion={@show_deletion}
          start_path={@start_path}
          static_preview={@static_preview}
          refresh_action={@refresh_action}
        />

        <.evidence_section
          :if={@saved_results && @saved_results.state != :empty}
          saved_results={@saved_results}
          retention_actions={@retention_actions}
          static_preview={@static_preview}
          table_id={@table_id}
        />
      </div>
      """
    end

    attr(:preview, :map, default: nil)
    attr(:preview_state, :atom, required: true)
    attr(:history_path, :string, required: true)
    attr(:static_preview, :boolean, default: false)
    attr(:window_label, :string, default: nil)

    attr(:cleanup_active, :boolean,
      default: false,
      doc: "A cleanup is queued or running. The action buttons are disabled; this says why."
    )

    slot(:notice)
    slot(:preview_action)
    slot(:review_action)

    @doc "Its own screen: estimate what a cleanup would delete, then confirm to run it."
    def start_cleanup_page(assigns) do
      assigns =
        assign(
          assigns,
          :nothing_to_delete?,
          nothing_to_delete?(assigns.preview, assigns.preview_state)
        )

      ~H"""
      <div class="tl-retention-page">
        <UI.Page.page_header
          title="Start a cleanup"
          breadcrumbs={[%{label: "Audit cleanup", href: @history_path, inert: @static_preview}, %{label: "Start a cleanup"}]}
        >
          <:lede>
            <span data-testid="retention-scope">Deletes audit history older than {@window_label || "your retention period"} for all tenants. Estimate first, then confirm.</span>
          </:lede>
        </UI.Page.page_header>

        <div :if={@notice != []} class="tl-retention-page__notice">{render_slot(@notice)}</div>

        <div class="tl-retention-section tl-retention-section--deletion">
          <p :if={@cleanup_active} id="start-cleanup-blocked" class="tl-hint">
            A cleanup is already queued or running, so wait for it to finish before you start another.
          </p>
          <div :if={@preview_state in [:idle, :error] and @preview_action != []} class="tl-page__actions">{render_slot(@preview_action)}</div>
          <.retention_preview preview={@preview} state={@preview_state} />
          <div :if={@preview_state == :ready and not @nothing_to_delete? and @review_action != []} class="tl-page__actions">
            {render_slot(@review_action)}
          </div>
        </div>
      </div>
      """
    end

    attr(:id, :string, default: "prune-confirm")

    attr(:policy_name, :string,
      required: true,
      doc: "The name the operator types. The server keeps its own copy and compares on submit."
    )

    attr(:preview, :map, required: true)
    attr(:submitting, :boolean, default: false)
    attr(:confirmation_error, :string, default: nil)
    attr(:static_preview, :boolean, default: false)

    @doc false
    def prune_modal(assigns) do
      assigns = assign(assigns, :copy, prune_modal_copy(assigns.policy_name))

      ~H"""
      <UI.Overlay.modal id={@id} show={true} static_preview={@static_preview} on_cancel={JS.push("close_prune_modal") |> JS.focus(to: "#tl-main")}>
        <h2 id={"#{@id}-title"} class="tl-modal__title"><%= @copy.title %></h2>
        <p id={"#{@id}-description"} class="tl-modal__body">
          <%= @copy.scope_explanation %>
          To confirm, type the policy name “<%= @copy.policy_name %>” exactly. This action cannot be undone.
        </p>
        <.retention_preview preview={@preview} state={:ready} />
        <form phx-submit="prune_now" inert={@static_preview} class="tl-form">
          <label class="tl-field">
            <span class="tl-field__label">Type the policy name “<code><%= @copy.policy_name %></code>” to confirm</span>
            <input
              id={"#{@id}-input"}
              type="text"
              name="confirm"
              autocomplete="off"
              class="tl-control"
              aria-label="Policy name to confirm"
              aria-describedby={if(@confirmation_error, do: "#{@id}-error", else: nil)}
              aria-invalid={@confirmation_error != nil}
              required
              data-tl-initial-focus
            />
          </label>
          <UI.Display.alert
            :if={@confirmation_error}
            id={"#{@id}-error"}
            variant="error"
          >
            <%= @confirmation_error %>
          </UI.Display.alert>
          <div class="tl-modal__actions">
            <button type="button" class="tl-button tl-button--secondary" phx-click={unless @static_preview, do: JS.push("close_prune_modal") |> JS.focus(to: "#tl-main")}>
              <%= @copy.cancel_label %>
            </button>
            <button type="submit" class="tl-button tl-button--danger" data-tl-mutating data-tl-server-disabled={if(@submitting, do: "true", else: "false")} disabled={@submitting} phx-disable-with="Starting cleanup…">
              <Icon.icon name={:trash} class="tl-button__icon" />
              <%= @copy.submit_label %>
            </button>
          </div>
        </form>
      </UI.Overlay.modal>
      """
    end

    defp prune_modal_copy(policy_name) do
      %{
        open_label: "Permanently delete",
        title: "Permanently delete old audit history?",
        scope_explanation:
          "This cleanup applies to audit history across all tenants in this audit store. It permanently deletes audit changes older than the policy cutoff and may also delete empty audit transactions if the policy allows it.",
        policy_name: policy_name,
        cancel_label: "Keep audit data",
        submit_label: "Permanently delete"
      }
    end

    attr(:cleanup_mode, :atom, default: nil)
    attr(:window_label, :string, default: nil)
    attr(:interval_label, :string, default: nil)
    attr(:next_run_label, :string, default: nil)
    attr(:table_id, :string, required: true)

    defp settings_section(assigns) do
      ~H"""
        <section :if={@cleanup_mode == :scheduled or (is_nil(@cleanup_mode) and @window_label)} class="tl-retention-section" aria-labelledby={"#{@table_id}-settings-title"}>
          <div class="tl-retention-section__header">
            <div>
              <h2 id={"#{@table_id}-settings-title"} class="tl-retention-section__title">Settings</h2>
              <p class="tl-retention-section__description">Set in your app's configuration.</p>
            </div>
          </div>
          <UI.Display.kv data-testid="retention-settings">
            <:item :if={@cleanup_mode == :scheduled} key="Automatic cleanup">
              <span class="tl-chip tl-chip--success">On</span>
            </:item>
            <:item :if={@window_label} key="Keeps history for">{@window_label}</:item>
            <:item :if={@cleanup_mode == :scheduled and @interval_label} key="Runs">
              Every {@interval_label}
            </:item>
            <:item :if={@cleanup_mode == :scheduled and @next_run_label} key="Next cleanup">
              {@next_run_label}
            </:item>
          </UI.Display.kv>
        </section>
      """
    end

    attr(:runs_state, :atom, required: true)
    attr(:runs, :any, required: true)
    attr(:runs_count, :integer, required: true)
    attr(:default_limit, :integer, required: true)
    attr(:streamed, :boolean, required: true)
    attr(:table_id, :string, required: true)
    attr(:latest_failure_id, :string, default: nil)
    attr(:next_run_label, :string, default: nil)
    attr(:show_deletion, :boolean, default: false)
    attr(:start_path, :string, default: nil)
    attr(:static_preview, :boolean, default: false)
    attr(:refresh_action, :list, default: [])

    defp cleanups_section(assigns) do
      ~H"""
        <section
          class="tl-retention-section"
          aria-labelledby={"#{@table_id}-history-title"}
        >
          <div class="tl-retention-section__header">
            <div>
              <h2 id={"#{@table_id}-history-title"} class="tl-retention-section__title">Recent cleanups</h2>
              <p class="tl-retention-section__description">Logged by Threadline each time a cleanup runs.</p>
            </div>
          </div>
          <%= case @runs_state do %>
            <% :loading -> %>
              <UI.Data.loading_state>Loading cleanup history…</UI.Data.loading_state>
            <% :error -> %>
              <UI.Data.error_state class="tl-empty--flush">
                <:title>Cleanup history could not be loaded</:title>
                Refresh to try again.
                <:actions :if={@refresh_action != []}>{render_slot(@refresh_action)}</:actions>
              </UI.Data.error_state>
            <% :empty -> %>
              <UI.Data.empty_state variant="never" role="status" icon={:history} class="tl-empty--flush">
                <:title>No cleanups recorded</:title>
                Scheduled and manually started cleanups will appear here.
              </UI.Data.empty_state>
            <% :loaded -> %>
              <.run_history
                runs={@runs}
                runs_count={@runs_count}
                default_limit={@default_limit}
                streamed={@streamed}
                table_id={@table_id}
                latest_failure_id={@latest_failure_id}
                next_run_label={@next_run_label}
                show_deletion={@show_deletion}
                start_path={@start_path}
                static_preview={@static_preview}
              />
          <% end %>
        </section>
      """
    end

    attr(:saved_results, :map, required: true)
    attr(:retention_actions, :map, required: true)
    attr(:static_preview, :boolean, default: false)
    attr(:table_id, :string, required: true)

    defp evidence_section(assigns) do
      ~H"""
        <section class="tl-retention-section" aria-labelledby={"#{@table_id}-saved-title"}>
          <div class="tl-retention-section__header">
            <div>
              <h2 id={"#{@table_id}-saved-title"} class="tl-retention-section__title">Cleanup results</h2>
              <p :if={@saved_results.state == :loaded} class="tl-retention-section__description">
                Recorded by your app, separate from the cleanup log.
              </p>
            </div>
            <UI.Actions.link
              :if={@retention_actions.evidence_path && Map.get(@saved_results, :more?, false)}
              navigate={@retention_actions.evidence_path}
              inert={@static_preview}
            >
              See all cleanup results
            </UI.Actions.link>
          </div>
          <%= case @saved_results.state do %>
            <% :loaded -> %>
              <div class="tl-table-wrap" data-testid="retention-saved-results">
                <UI.Data.data_table
                  class="tl-table--retention tl-table--compact tl-table--sticky"
                  rows={@saved_results.rows}
                  row_id={fn row -> "retention-saved-#{row.id}" end}
                >
                  <:col :let={row} label="Recorded">
                    <time datetime={Presentation.exact_time(row.recorded_at)} title={Presentation.exact_time(row.recorded_at)}>
                      {Presentation.human_time(row.recorded_at)}
                    </time>
                  </:col>
                  <:col :let={row} label="Outcome">
                    <span class={["tl-chip", Presentation.status_modifier(row.summary_status)]}>{Presentation.status_label(row.summary_status)}</span>
                  </:col>
                  <:col :let={row} label="Reference">
                    <UI.Display.ref
                      value={row.subject_ref}
                      display_value={EvidenceLive.reference_label(row.subject_ref)}
                      title={row.subject_ref_json}
                      inline
                      copy_label="Copy reference"
                    />
                  </:col>
                  <:action :let={row}>
                    <UI.Actions.link
                      :if={@retention_actions.evidence_path}
                      navigate={saved_result_path(@retention_actions.evidence_path, row)}
                      inert={@static_preview}
                      aria-label={"View result for #{EvidenceLive.reference_label(row.subject_ref)}"}
                    >
                      View result
                    </UI.Actions.link>
                  </:action>
                </UI.Data.data_table>
              </div>
            <% :error -> %>
              <UI.Data.error_state class="tl-empty--flush">
                <:title>Cleanup results could not be loaded</:title>
                Refresh to try again.
              </UI.Data.error_state>
          <% end %>
        </section>
      """
    end

    attr(:runs, :any, required: true)
    attr(:runs_count, :integer, required: true)
    attr(:default_limit, :integer, required: true)

    attr(:streamed, :boolean, default: true)
    attr(:table_id, :string, default: "retention-runs")
    attr(:latest_failure_id, :string, default: nil)
    attr(:next_run_label, :string, default: nil)
    attr(:show_deletion, :boolean, default: false)
    attr(:start_path, :string, default: nil)
    attr(:static_preview, :boolean, default: false)

    def run_history(assigns) do
      ~H"""
              <p :if={@runs_count >= @default_limit} class="tl-hint tl-retention-run-count">
                Showing the latest <%= @default_limit %> cleanups.
              </p>
              <div class="tl-table-wrap" data-testid="retention-runs-table">
                <UI.Data.data_table
                  class="tl-table--retention tl-table--retention-runs tl-table--compact tl-table--sticky"
                  rows={if @streamed, do: nil, else: @runs}
                  stream={if @streamed, do: @runs, else: nil}
                  tbody_id={@table_id}
                  row_id={fn {dom_id, _run} -> dom_id end}
                  row_status={fn {_dom_id, run} -> run.status end}
                  data-testid="retention-runs-table-el"
                >
                  <:col :let={{_dom_id, run}} label="Started">
                    <%= if run.started_at do %>
                      <time datetime={Presentation.exact_time(run.started_at)} title={Presentation.exact_time(run.started_at)}>
                        {Presentation.human_time(run.started_at)}
                      </time>
                    <% else %>
                      <span class="tl-muted">No start time recorded</span>
                    <% end %>
                  </:col>
                  <:col :let={{_dom_id, run}} label="Status">
                    <div class="tl-retention-status">
                      <span class={["tl-chip", Presentation.status_modifier(run.status)]}>{Presentation.status_label(run.status)}</span>
                      <span :if={run.status == "failed"} class="tl-hint">{failure_summary(run)}</span>
                      <span :if={run.status == "failed" and run.id == @latest_failure_id} class="tl-hint tl-retention-follow-up">
                        {failure_follow_up(run, @next_run_label)}
                      </span>
                      <% again? = run.status == "failed" and run.id == @latest_failure_id and @show_deletion and @start_path && retryable?(run) %>
                      <button :if={again? and @static_preview} type="button" class="tl-button tl-button--secondary tl-button--compact">Run cleanup again</button>
                      <.link :if={again? and !@static_preview} navigate={@start_path} class="tl-button tl-button--secondary tl-button--compact">Run cleanup again</.link>
                    </div>
                  </:col>
                  <:col :let={{_dom_id, run}} label="Rows deleted">
                    <%= if is_nil(run.deleted_count) and run.status not in ["pending", "queued"] do %>
                      <span class="tl-muted">Not recorded</span>
                    <% else %>
                      {count_label(run)}
                    <% end %>
                  </:col>
                  <:col :let={{_dom_id, run}} label="Deleted before">
                    <%= if run.cutoff_at do %>
                      <time datetime={Presentation.exact_time(run.cutoff_at)} title={Presentation.exact_time(run.cutoff_at)}>
                        {cutoff_date_label(run)}
                      </time>
                    <% else %>
                      <span class="tl-muted">Not recorded</span>
                    <% end %>
                  </:col>
                  <:col :let={{_dom_id, run}} label="Started by">
                    <%= if started_by = started_by_label(run) do %>
                      {started_by}
                    <% else %>
                      <span class="tl-muted">Not recorded</span>
                    <% end %>
                  </:col>
                  <:col :let={{_dom_id, run}} label="Cleanup ID">
                    <UI.Display.ref
                      value={"retention_run/#{run.id}"}
                      display_value={Presentation.truncate_middle(run.id, 14)}
                      inline
                      copy_label="Copy cleanup ID"
                    />
                  </:col>
                </UI.Data.data_table>
              </div>
      """
    end

    attr(:preview, :map, default: nil)
    attr(:state, :atom, required: true)

    def retention_preview(assigns) do
      ~H"""
      <p :if={@state == :loading} class="tl-hint" role="status">Estimating deletions…</p>
      <UI.Display.alert :if={@state == :error} variant="error">
        The deletion estimate isn’t available. Estimate again, or contact your administrator if it keeps failing.
      </UI.Display.alert>
      <p :if={@state == :ready and not is_nil(@preview) and nothing_to_delete?(@preview, @state)} class="tl-retention-estimate" data-testid="retention-preview">
        Nothing to delete. No audit changes are eligible for cleanup.
      </p>
      <p :if={@state == :ready and not is_nil(@preview) and not nothing_to_delete?(@preview, @state)} class="tl-retention-estimate" data-testid="retention-preview">
        Estimated audit changes to delete: <strong>{@preview.result.deleted_changes}</strong>
      </p>
      """
    end

    defp nothing_to_delete?(%{result: %{deleted_changes: 0}}, :ready), do: true
    defp nothing_to_delete?(_preview, _state), do: false

    # Opens one saved result in Evidence. The base path already selects the subject.
    defp saved_result_path(evidence_path, row) do
      separator = if String.contains?(evidence_path, "?"), do: "&", else: "?"

      evidence_path <>
        separator <> URI.encode_query(%{"subject_ref_json" => row.subject_ref_json})
    end

    defp safe_failure_category("prune_error"), do: "error while deleting"
    defp safe_failure_category("invalid_policy"), do: "invalid retention settings"
    defp safe_failure_category("disabled"), do: "cleanup was off"
    defp safe_failure_category("Abandoned"), do: "interrupted"
    defp safe_failure_category(_), do: "error while deleting"

    defp started_by_label(%{origin: "scheduled"}), do: "Automatic"

    defp started_by_label(%{origin: "manual", actor_ref: %{type: type, id: id}})
         when not is_nil(id),
         do: "#{type}/#{id}"

    defp started_by_label(%{origin: "manual"}), do: "Manual"
    defp started_by_label(_run), do: nil

    # Date only: the exact time is in the tooltip. The year shows only when it
    # differs from the year the cleanup ran, so recent rows stay short.
    defp cutoff_date_label(%{cutoff_at: cutoff, started_at: %DateTime{} = started})
         when started.year == cutoff.year,
         do: Calendar.strftime(cutoff, "%b %-d")

    defp cutoff_date_label(%{cutoff_at: cutoff}), do: Calendar.strftime(cutoff, "%b %-d, %Y")

    defp failure_summary(run), do: "Couldn’t finish: #{safe_failure_category(run.error_message)}."

    # What the operator can do next. Batches delete independently, so rows removed
    # before a failure stay deleted and the next cleanup continues from there.
    # What the person looking at the newest failed row can do about it.
    defp failure_follow_up(%{error_message: "invalid_policy"}, _next),
      do: "Ask your developers to fix the retention settings."

    defp failure_follow_up(%{error_message: "disabled"}, _next),
      do: "Ask your developers to turn cleanup on."

    defp failure_follow_up(_run, nil), do: "The next cleanup continues from here."
    defp failure_follow_up(_run, next), do: "Next cleanup #{next} continues from here."

    defp retryable?(%{error_message: category}),
      do: category not in ["invalid_policy", "disabled"]

    defp count_label(%{status: status}) when status in ["pending", "queued"], do: "Not started"
    defp count_label(%{deleted_count: nil}), do: "No deletion count recorded"
    defp count_label(%{status: "running", deleted_count: count}), do: "#{count} recorded so far"
    defp count_label(%{status: "failed", deleted_count: 0}), do: "0"
    defp count_label(%{status: "failed", deleted_count: count}), do: "#{count} before it stopped"
    defp count_label(%{deleted_count: count}), do: count
  end
end
