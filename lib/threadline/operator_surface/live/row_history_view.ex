if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.RowHistoryView do
    @moduledoc false

    use Phoenix.Component

    alias Phoenix.LiveView.JS
    alias Threadline.OperatorSurface.Live.TimelineLive.Helpers
    alias Threadline.OperatorSurface.Presentation
    alias Threadline.OperatorSurface.UI

    attr(:id, :string, required: true)
    attr(:table, :string, required: true)
    attr(:record_id, :string, required: true)
    attr(:history, :list, default: [])
    attr(:scoped, :boolean, default: false)
    attr(:error, :string, default: nil)
    attr(:retryable, :boolean, default: false)
    attr(:close_path, :string, required: true)
    attr(:history_path, :string, required: true)
    attr(:return_label, :string, default: "Timeline")
    attr(:context_lost?, :boolean, default: false)
    attr(:snapshot_invalid?, :boolean, default: false)
    attr(:snapshot_result, :any, default: nil)
    attr(:as_of_dt, :any, default: nil)
    attr(:myself, :any, default: nil)
    attr(:static_preview, :boolean, default: false)

    def drawer(assigns) do
      ~H"""
      <div id={"#{@id}-shell"}>
        <UI.Overlay.drawer
          id={@id}
          show
          motion={:immediate}
          static_preview={@static_preview}
          on_cancel={if @close_path, do: JS.patch(@close_path), else: %JS{}}
          class="tl-row-history-drawer"
          data-testid="row-history-drawer"
        >
          <div class="tl-subview__header">
            <div>
              <h3 class="tl-subview__title" id={"#{@id}-title"}>
                Row history: {@table}
              </h3>
              <p id={"#{@id}-description"} class="tl-sr-only">
                View the saved values and audit history for this record.
              </p>
              <div class="tl-meta">
                <span>Record ID</span>
                <UI.Display.ref value={@record_id} kind="uuid" copy_label="Copy row id" inline />
              </div>
            </div>
            <.link
              :if={@close_path}
              patch={unless @static_preview, do: @close_path}
              href={if @static_preview, do: @close_path}
              class="tl-button tl-button--ghost"
              data-tl-initial-focus
            >
              Close
            </.link>
            <%!-- A preview given no destination keeps the control, inert. --%>
            <button :if={@static_preview and is_nil(@close_path)} type="button" class="tl-button tl-button--ghost">
              Close
            </button>
          </div>

          <UI.Display.alert :if={@context_lost?} variant="warning" data-testid="timeline-context-loss">
            Some Timeline filters could not be restored. Return to Timeline to choose filters before continuing.
          </UI.Display.alert>

          <.drawer_body
            id={@id}
            error={@error}
            retryable={@retryable}
            static_preview={@static_preview}
            myself={@myself}
            snapshot_invalid?={@snapshot_invalid?}
            history_path={@history_path}
            as_of_dt={@as_of_dt}
            snapshot_result={@snapshot_result}
            history={@history}
            scoped={@scoped}
          />
        </UI.Overlay.drawer>
      </div>
      """
    end

    defp drawer_body(assigns) do
      ~H"""
      <%= if @error do %>
        <UI.Data.empty_state variant="error" role="alert" icon={:warning} class="tl-row-history-drawer__error">
          {@error}
          <:actions :if={@retryable}>
            <UI.Actions.button
              icon={:refresh}
              phx-click={unless @static_preview, do: "retry"}
              phx-target={unless @static_preview, do: @myself}
            >
              Retry row history
            </UI.Actions.button>
          </:actions>
        </UI.Data.empty_state>
      <% else %>
        <div class="tl-subview__content">
          <.snapshot_section
            id={@id}
            static_preview={@static_preview}
            snapshot_invalid?={@snapshot_invalid?}
            history_path={@history_path}
            as_of_dt={@as_of_dt}
            snapshot_result={@snapshot_result}
            history={@history}
            scoped={@scoped}
          />
          <.timeline_section
            id={@id}
            static_preview={@static_preview}
            myself={@myself}
            history_path={@history_path}
            as_of_dt={@as_of_dt}
            history={@history}
          />
        </div>
      <% end %>
      """
    end

    defp snapshot_section(assigns) do
      ~H"""
      <section class="tl-subview__panel tl-row-history-drawer__snapshot" aria-label="Snapshot">
        <%= if @snapshot_invalid? do %>
          <UI.Display.alert variant="warning" role="alert">
            <p>This snapshot time is invalid. Enter a valid date and time, or clear the field to view the latest snapshot.</p>
            <.link
              :if={!@static_preview}
              patch={as_of_path(@history_path, nil)}
              class="tl-button tl-button--secondary"
            >
              View latest snapshot
            </.link>
            <button :if={@static_preview} type="button" class="tl-button tl-button--secondary">
              View latest snapshot
            </button>
          </UI.Display.alert>
        <% else %>
          <h4 class="tl-subview__panel-title">
            Snapshot
            <span class="tl-row-history-drawer__snapshot-time">
              as of <time datetime={Presentation.exact_time(@as_of_dt)} title={Presentation.exact_time(@as_of_dt)}>{Presentation.human_time(@as_of_dt)}</time>
            </span>
          </h4>
          <.snapshot_result id={@id} result={@snapshot_result} history={@history} scoped={@scoped} />
        <% end %>
      </section>
      """
    end

    defp timeline_section(assigns) do
      ~H"""
      <section class="tl-subview__panel" aria-labelledby={"#{@id}-timeline-title"}>
        <h4 class="tl-subview__panel-title" id={"#{@id}-timeline-title"}>Row timeline</h4>
        <form
          id={"#{@id}-as-of-form"}
          phx-change={unless @static_preview, do: "update-as-of"}
          phx-target={@myself}
          inert={@static_preview}
        >
          <UI.Form.field
            id={"#{@id}-as-of"}
            type="datetime-local"
            name="as_of"
            label="View snapshot at"
            value={format_dt(@as_of_dt)}
            class="tl-toolbar__field"
          />
        </form>
        <ul :if={@history != []} class="tl-subview__timeline">
          <li :for={change <- @history}>
            <.link patch={as_of_path(@history_path, change.captured_at)} inert={@static_preview}>
              <.change_label change={change} />
            </.link>
          </li>
        </ul>
      </section>
      """
    end

    defp change_label(assigns) do
      ~H"""
      <span class={["tl-change__op", Presentation.operation_modifier(@change.op)]}>
        <%= Presentation.operation_label(@change.op) %>
      </span>
      <time class="tl-change__time" datetime={Presentation.exact_time(@change.captured_at)} title={Presentation.exact_time(@change.captured_at)}>
        <%= Presentation.human_time(@change.captured_at) %>
      </time>
      """
    end

    attr(:id, :string, required: true)
    attr(:result, :any, required: true)
    attr(:history, :list, default: [])
    attr(:scoped, :boolean, default: false)

    defp snapshot_result(%{result: {:ok, snapshot}} = assigns) when is_map(snapshot) do
      assigns = assign(assigns, :rows, snapshot_rows(snapshot))

      ~H"""
      <dl class="tl-kv">
        <div :for={{{key, token}, index} <- Enum.with_index(@rows)} class="tl-kv__row">
          <dt class="tl-kv__key">{key}</dt>
          <dd class="tl-kv__value">
            <UI.Display.value
              token={token}
              label={key}
              tooltip_id={"#{@id}-value-#{index}"}
              copy_value={Presentation.copyable_value(token)}
            />
          </dd>
        </div>
      </dl>
      """
    end

    defp snapshot_result(%{result: {:error, :deleted_record}} = assigns) do
      ~H"""
      <UI.Data.empty_state variant="never" class="tl-row-history-drawer__snapshot-note">
        This row snapshot was deleted at the selected time.
        Choose an earlier point in row history.
      </UI.Data.empty_state>
      """
    end

    # A scope can hide changes, so an empty or early read does not show that
    # none exist. These words hold either way and do not say which it is.
    defp snapshot_result(
           %{scoped: true, history: [], result: {:error, :before_audit_horizon}} = assigns
         ) do
      ~H"""
      <UI.Data.empty_state variant="never" class="tl-row-history-drawer__snapshot-note">
        No changes for this record are available in your current scope.
      </UI.Data.empty_state>
      """
    end

    defp snapshot_result(%{scoped: true, result: {:error, :before_audit_horizon}} = assigns) do
      ~H"""
      <UI.Data.empty_state variant="never" class="tl-row-history-drawer__snapshot-note">
        No changes up to the selected time are available in your current scope.
        Choose a later point in row history.
      </UI.Data.empty_state>
      """
    end

    # No change at all, so there is no later point to choose.
    defp snapshot_result(%{history: [], result: {:error, :before_audit_horizon}} = assigns) do
      ~H"""
      <UI.Data.empty_state variant="never" class="tl-row-history-drawer__snapshot-note">
        No changes are recorded for this record.
      </UI.Data.empty_state>
      """
    end

    defp snapshot_result(%{result: {:error, :before_audit_horizon}} = assigns) do
      ~H"""
      <UI.Data.empty_state variant="never" class="tl-row-history-drawer__snapshot-note">
        This row snapshot did not exist at the selected time.
        Choose a later point in row history.
      </UI.Data.empty_state>
      """
    end

    defp snapshot_result(assigns) do
      ~H"""
      <div class="tl-empty tl-empty--error">
        <p class="tl-empty__body">
          Could not render this row snapshot.
          Choose another point in row history, then retry.
        </p>
      </div>
      """
    end

    defp snapshot_rows(snapshot) do
      snapshot
      |> Enum.sort_by(fn {key, _value} -> to_string(key) end)
      |> Enum.map(fn {key, value} -> {to_string(key), Presentation.value_token(value)} end)
    end

    defp format_dt(%DateTime{} = dt) do
      dt |> DateTime.to_iso8601() |> String.slice(0..15)
    end

    defp format_dt(_), do: ""

    defp as_of_path(history_path, %DateTime{} = as_of),
      do: as_of_path(history_path, DateTime.to_iso8601(as_of))

    defp as_of_path(history_path, as_of) when is_binary(as_of) or is_nil(as_of) do
      uri = URI.parse(history_path)
      params = if uri.query, do: URI.decode_query(uri.query), else: %{}

      origin_query =
        case Helpers.timeline_filter_query(params) do
          {:ok, filter_query} ->
            Enum.join(Enum.reject(["origin=timeline", filter_query], &(&1 == "")), "&")

          :error ->
            ""
        end

      as_of_query = if as_of in [nil, ""], do: "", else: URI.encode_query(%{"as_of" => as_of})
      query = Enum.reject([origin_query, as_of_query], &(&1 == "")) |> Enum.join("&")
      path = uri.path || history_path

      if query == "", do: path, else: path <> "?" <> query
    end
  end
end
