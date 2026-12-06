if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.TimelineLive.Changes do
    @moduledoc false

    use Phoenix.Component

    alias Threadline.OperatorSurface.Live.TimelineLive.Helpers
    alias Threadline.OperatorSurface.Presentation
    alias Threadline.OperatorSurface.UI

    attr(:changes, :any, required: true)
    attr(:cursor, :any, default: nil)
    attr(:base_path, :string, required: true)
    attr(:timeline_path, :string, required: true)
    attr(:schemas, :map, default: nil)
    attr(:filters_raw, :map, default: %{})
    attr(:filter_query, :string, default: "")
    attr(:static_preview, :boolean, default: false)
    attr(:id, :string, default: "timeline-rows")

    def change_list(assigns) do
      ~H"""
      <section class="tl-change-list tl-timeline-results" id={@id} phx-update="stream"
               phx-viewport-bottom={@cursor && "next-page"}
               data-testid="operator-timeline">
        <div :for={{dom_id, change} <- @changes} id={dom_id} class="tl-change tl-timeline-row" data-testid="timeline-row">
          <div class="tl-change__summary">
            <% actor = Helpers.actor_ref(change) %>
            <div class="tl-change__meta">
              <span class={["tl-change__op", Presentation.operation_modifier(change.op)]}><%= Presentation.operation_label(change.op) %></span>
              <UI.Display.ref value={Helpers.table_ref(change).title} kind="table" class="tl-change__table" copy_label="Copy table name" inline />
              <time class="tl-change__time" datetime={Presentation.exact_time(change.captured_at)} title={Presentation.exact_time(change.captured_at)}>
                <%= Presentation.human_time(change.captured_at) %>
              </time>
            </div>
            <dl class="tl-timeline-row__references">
              <dt>{actor_type_label(actor)}</dt>
              <dd>
                <%= case actor do %>
                <% {kind, actor_id} when is_binary(actor_id) -> %>
                  <UI.Display.ref value={"#{kind}/#{actor_id}"} display_value={actor_id} kind="actor" copy_label="Copy actor ref" inline />
                  <a
                    :if={!@static_preview and Helpers.actor_path(@base_path, change)}
                    href={Helpers.actor_path(@base_path, change)}
                    class="tl-link tl-link--deep"
                    title="View actor activity"
                  >
                    <Threadline.OperatorSurface.Components.Icon.icon name={:arrow_right} class="tl-button__icon" />
                    Actor timeline
                  </a>
                <% {"anonymous", nil} -> %>
                  <span>Anonymous</span>
                <% nil -> %>
                  <span>Unknown</span>
                <% end %>
              </dd>
              <dt :if={Helpers.correlation_id(change)}>Correlation ID</dt>
              <dd :if={correlation = Helpers.correlation_id(change)}>
                <UI.Display.ref value={correlation} kind="correlation" copy_label="Copy correlation id" inline />
                <a :if={!@static_preview} href={Helpers.correlation_path(@timeline_path, correlation)} class="tl-link tl-link--deep" title="View correlated changes in Timeline">
                  <Threadline.OperatorSurface.Components.Icon.icon name={:arrow_right} class="tl-button__icon" />
                  Related changes
                </a>
              </dd>
              <dt :if={Helpers.routeable_row_ref(change)}>Row</dt>
              <dd :if={row_id = Helpers.routeable_row_ref(change)}>
                <UI.Display.ref value={row_id} kind="uuid" copy_label="Copy row id" inline />
              </dd>
            </dl>
            <div :if={!@static_preview} class="tl-change__actions">
              <a :if={!@static_preview and change.transaction_id} href={Helpers.transaction_path(@base_path, change.transaction_id, @filters_raw, @filter_query == "from=")} class="tl-button tl-button--compact tl-button--secondary" data-testid="transaction-link">
                <Threadline.OperatorSurface.Components.Icon.icon name={:arrow_right} class="tl-button__icon" />
                Open transaction
              </a>
              <a
                :if={row_history_path = Helpers.safe_row_history_path(@base_path, change, @schemas, @filters_raw, @filter_query == "from=")}
                href={row_history_path}
                class="tl-button tl-button--compact tl-button--secondary"
                data-testid="timeline-row-history-link"
              >
                <Threadline.OperatorSurface.Components.Icon.icon name={:history} class="tl-button__icon" />
                Row history
              </a>
            </div>
          </div>
        </div>
      </section>
      """
    end

    defp actor_type_label({kind, id}) when is_binary(id),
      do: kind |> String.replace("_", " ") |> String.capitalize()

    defp actor_type_label(_), do: "Actor"
  end
end
