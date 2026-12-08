if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.RetentionHistoryLive.Components do
    @moduledoc false
    use Phoenix.Component
    alias Threadline.OperatorSurface.Presentation
    alias Threadline.OperatorSurface.UI

    attr(:preview, :map, default: nil)
    attr(:preview_state, :atom, required: true)
    attr(:runs_state, :atom, required: true)
    attr(:retention_summary, :map, required: true)
    attr(:retention_actions, :map, required: true)
    attr(:runs, :any, required: true)
    attr(:runs_count, :integer, required: true)
    attr(:default_limit, :integer, required: true)
    attr(:streamed, :boolean, default: true)
    attr(:table_id, :string, default: "retention-runs")
    attr(:static_preview, :boolean, default: false)
    slot(:notice)
    slot(:preview_action)
    slot(:review_action)
    slot(:refresh_action)

    def retention_page(assigns) do
      ~H"""
      <div class="tl-retention-page">
        <UI.Page.page_header title="Retention window">
          <:lede>Check recent runs and estimate what the retention policy would delete.</:lede>
        </UI.Page.page_header>

        <div :if={@notice != []} class="tl-retention-page__notice">{render_slot(@notice)}</div>

        <section class="tl-retention-section" aria-labelledby={"#{@table_id}-prune-title"}>
          <div class="tl-retention-section__header">
            <div>
              <h2 id={"#{@table_id}-prune-title"} class="tl-retention-section__title">Preview deletions</h2>
              <p class="tl-retention-section__description" data-testid="retention-scope">
                The estimate covers the whole configured audit store across tenants.
              </p>
            </div>
            <div :if={@preview_action != []} class="tl-page__actions">{render_slot(@preview_action)}</div>
          </div>
          <.retention_preview preview={@preview} state={@preview_state} />
          <div :if={@preview_state == :ready and @review_action != []} class="tl-page__actions">
            {render_slot(@review_action)}
          </div>
        </section>

        <section class="tl-retention-section" aria-labelledby={"#{@table_id}-history-title"}>
          <div class="tl-retention-section__header">
            <h2 id={"#{@table_id}-history-title"} class="tl-retention-section__title">Recent runs</h2>
            <UI.Actions.link
              :if={@retention_actions.evidence_path}
              navigate={@retention_actions.evidence_path}
              inert={@static_preview}
            >
              Review evidence
            </UI.Actions.link>
          </div>
          <%= case @runs_state do %>
            <% :loading -> %>
              <UI.Data.loading_state>Loading retention runs…</UI.Data.loading_state>
            <% :error -> %>
              <UI.Data.error_state>
                <:title>Retention history could not be loaded</:title>
                Refresh to check the saved runs.
                <:actions :if={@refresh_action != []}>{render_slot(@refresh_action)}</:actions>
              </UI.Data.error_state>
            <% :empty -> %>
              <UI.Data.empty_state variant="never" role="status">
                <:title>No retention runs</:title>
                Scheduled runs and confirmed prunes will appear here.
              </UI.Data.empty_state>
            <% :loaded -> %>
              <.run_history
                retention_summary={@retention_summary}
                runs={@runs}
                runs_count={@runs_count}
                default_limit={@default_limit}
                streamed={@streamed}
                table_id={@table_id}
              />
          <% end %>
        </section>
      </div>
      """
    end

    attr(:retention_summary, :map, required: true)
    attr(:runs, :any, required: true)
    attr(:runs_count, :integer, required: true)
    attr(:default_limit, :integer, required: true)

    attr(:streamed, :boolean, default: true)
    attr(:table_id, :string, default: "retention-runs")

    def run_history(assigns) do
      ~H"""
              <section class="tl-retention-run-summary" aria-label="Retention window health">
                <UI.Display.stat_tile label="Latest run" value={@retention_summary.latest_status} />
                <UI.Display.stat_tile label="Latest completed run" value={@retention_summary.latest_completed} />
                <UI.Display.stat_tile
                  label="Recorded rows deleted in finished runs"
                  value={@retention_summary.total_deleted || "Not recorded"}
                />
                <UI.Display.stat_tile label="Failures" numeric status={if @retention_summary.failure_count > 0, do: "danger"}>
                  <:value_content>
                    <%= if @retention_summary.first_failed_dom_id do %>
                      <UI.Actions.link href={"##{@retention_summary.first_failed_dom_id}"}><%= @retention_summary.failure_count %></UI.Actions.link>
                    <% else %>
                      <%= @retention_summary.failure_count %>
                    <% end %>
                  </:value_content>
                </UI.Display.stat_tile>
              </section>

              <p class="tl-hint tl-retention-run-note">
                Deletion totals exclude active runs. Counts from failed runs may be incomplete.
                <span :if={@retention_summary.missing_deletion_counts > 0 and not is_nil(@retention_summary.total_deleted)} data-testid="retention-missing-count-note">
                  Recorded counts are incomplete. <%=  @retention_summary.missing_deletion_counts %> <%= if @retention_summary.missing_deletion_counts == 1, do: "run has", else: "runs have" %> no deletion count.
                </span>
              </p>
              <p class="tl-status tl-retention-run-count" role="status">
                <%= if @runs_count >= @default_limit do %>
                  Latest <%= @default_limit %> runs, newest first
                <% else %>
                  <%= @runs_count %> <%= if @runs_count == 1, do: "run", else: "runs" %><%= if @runs_count > 1, do: ", newest first" %>
                <% end %>
              </p>
              <div class="tl-table-wrap" data-testid="retention-runs-table">
                <UI.Data.data_table
                  class="tl-table--retention tl-table--compact tl-table--sticky"
                  rows={if @streamed, do: nil, else: @runs}
                  stream={if @streamed, do: @runs, else: nil}
                  tbody_id={@table_id}
                  row_id={fn {dom_id, _run} -> dom_id end}
                  row_status={fn {_dom_id, run} -> run.status end}
                  data-testid="retention-runs-table-el"
                >
                  <:col :let={{_dom_id, run}} label="Run">
                    <UI.Display.ref
                      value={"retention_run/#{run.id}"}
                      display_value={Presentation.truncate_middle(run.id, 24)}
                      inline
                      copy_label="Copy retention run id"
                    />
                  </:col>
                  <:col :let={{_dom_id, run}} label="Status">
                    <span class={["tl-chip", Presentation.status_modifier(run.status)]}><%= Presentation.status_label(run.status) %></span>
                  </:col>
                  <:col :let={{_dom_id, run}} label="Deleted Rows"><%= count_label(run) %></:col>
                  <:col :let={{_dom_id, run}} label="Duration"><%= duration_label(run.duration_ms) %></:col>
                  <:col :let={{_dom_id, run}} label="Outcome">
                    <%= if run.status == "failed" do %>
                      <span class="tl-retention-failure">
                        <%= failure_summary(run) %>
                      </span>
                    <% else %>
                      <span class="tl-muted" aria-hidden="true">—</span>
                      <span class="tl-sr-only">No additional outcome details</span>
                    <% end %>
                  </:col>
                  <:col :let={{_dom_id, run}} label="Date">
                    <%= if run.started_at do %>
                      <time datetime={Presentation.exact_time(run.started_at)} title={Presentation.exact_time(run.started_at)}>
                        <%= Presentation.human_time(run.started_at) %>
                      </time>
                    <% else %>
                      <span class="tl-muted">No start time recorded</span>
                    <% end %>
                  </:col>
                </UI.Data.data_table>
              </div>
      """
    end

    attr(:preview, :map, default: nil)
    attr(:state, :atom, required: true)

    def retention_preview(assigns) do
      ~H"""
      <p :if={@state == :loading} class="tl-hint" role="status">Calculating the retention estimate…</p>
      <UI.Display.alert :if={@state == :error} variant="error">
        Retention preview is unavailable. Try the preview again or contact your administrator if it keeps failing.
      </UI.Display.alert>
      <div :if={@state == :ready and @preview} class="tl-retention-estimate" data-testid="retention-preview" role="group" aria-label="Retention preview">
        <h3 class="tl-retention-estimate__title">Estimated removals</h3>
        <dl class="tl-retention-estimate__counts">
          <div>
            <dt>Audit changes</dt>
            <dd>{@preview.result.deleted_changes}</dd>
          </div>
          <div>
            <dt>Empty transactions</dt>
            <dd :if={@preview.policy.delete_empty_transactions}>{@preview.result.deleted_transactions}</dd>
            <dd :if={not @preview.policy.delete_empty_transactions} class="tl-retention-estimate__disabled">Cleanup disabled</dd>
          </div>
        </dl>
        <p class="tl-hint tl-retention-estimate__note">
          Estimated <time datetime={DateTime.to_iso8601(@preview.generated_at)} title={Presentation.exact_time(@preview.generated_at)}>{Presentation.human_time(@preview.generated_at)}</time>.
          The run recalculates the cutoff and applies batch limits. Actual removals may differ from this estimate.
        </p>
      </div>
      """
    end

    defp safe_failure_category("prune_error"), do: "prune error"
    defp safe_failure_category("invalid_policy"), do: "invalid policy"
    defp safe_failure_category("disabled"), do: "policy disabled"
    defp safe_failure_category("Abandoned"), do: "abandoned"
    defp safe_failure_category(_), do: "prune error"

    defp failure_summary(run) do
      outcome =
        if is_nil(run.deleted_count) do
          "No deletion count was recorded before this failure."
        else
          noun = if run.deleted_count == 1, do: "row", else: "rows"

          "Last recorded count: #{run.deleted_count} #{noun}. Counts from failed runs may be incomplete."
        end

      "Retention prune failed (#{safe_failure_category(run.error_message)}). #{outcome} Review this run and resolve the reported category before starting another prune."
    end

    defp count_label(%{status: status}) when status in ["pending", "queued"], do: "Not started"
    defp count_label(%{deleted_count: nil}), do: "No deletion count recorded"
    defp count_label(%{status: "running", deleted_count: count}), do: "#{count} recorded so far"
    defp count_label(%{status: "failed", deleted_count: count}), do: "#{count} last recorded"
    defp count_label(%{deleted_count: count}), do: count

    defp duration_label(nil), do: "No duration recorded"
    defp duration_label(value), do: "#{value}ms"
  end
end
