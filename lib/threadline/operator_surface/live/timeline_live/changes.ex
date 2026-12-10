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
    attr(:filters_raw, :map, default: %{})
    attr(:filter_query, :string, default: "")
    attr(:static_preview, :boolean, default: false)
    attr(:preview_transaction_path, :string, default: nil)
    attr(:preview_transaction_links, :boolean, default: false)
    attr(:id, :string, default: "timeline-rows")

    def change_list(assigns) do
      ~H"""
      <section class="tl-change-list tl-timeline-results" id={@id} phx-update="stream"
               phx-viewport-bottom={@cursor && "next-page"}
               data-testid="operator-timeline">
        <div :for={{dom_id, change} <- @changes} id={dom_id} class="tl-change tl-timeline-row" data-testid="timeline-row">
          <% transaction_path = transaction_link_path(assigns, change.transaction_id) %>
          <% transaction_inert? = @static_preview and is_nil(@preview_transaction_path) %>
          <div class="tl-change__summary">
            <% actor = Helpers.actor_ref(change) %>
            <div class="tl-change__meta">
              <span class={["tl-change__op", Presentation.operation_modifier(change.op)]}><%= Presentation.operation_label(change.op) %></span>
              <UI.Display.ref value={Helpers.table_ref(change).title} kind="table" class="tl-change__table" copy_label="Copy table name" inline />
              <time class="tl-change__time" datetime={Presentation.exact_time(change.captured_at)} title={Presentation.exact_time(change.captured_at)}>
                <%= Presentation.human_time(change.captured_at) %>
              </time>
            </div>
            <dl class="tl-timeline-row__actor">
              <dt class={if match?({"user", _}, actor), do: "tl-sr-only"}>{actor_type_label(actor)}</dt>
              <dd>
                <%= case actor do %>
                  <% {kind, actor_id} when is_binary(actor_id) -> %>
                    <UI.Display.ref value={"#{kind}/#{actor_id}"} display_value={actor_id} kind="actor" copy_label="Copy actor ref" inline />
                  <% {"anonymous", nil} -> %>
                    <span>Anonymous</span>
                  <% nil -> %>
                    <span>Unknown</span>
                <% end %>
              </dd>
            </dl>
            <a
              :if={transaction_path}
              href={transaction_path}
              inert={transaction_inert?}
              class="tl-timeline-row__transaction"
              aria-label="Open transaction"
              title="Open transaction"
              data-tl-row-transaction={!transaction_inert?}
              data-testid="transaction-link"
            >
              <Threadline.OperatorSurface.Components.Icon.icon name={:chevron_right} class="tl-button__icon" />
            </a>
          </div>
        </div>
      </section>
      """
    end

    defp transaction_link_path(_assigns, nil), do: nil

    defp transaction_link_path(%{static_preview: true, preview_transaction_path: path}, _id)
         when is_binary(path),
         do: path

    defp transaction_link_path(%{static_preview: true, preview_transaction_links: false}, _id),
      do: nil

    defp transaction_link_path(assigns, id),
      do:
        Helpers.transaction_path(
          assigns.base_path,
          id,
          assigns.filters_raw,
          assigns.filter_query == "from="
        )

    defp actor_type_label({kind, id}) when is_binary(id),
      do: kind |> String.replace("_", " ") |> String.capitalize()

    defp actor_type_label(_), do: "Actor"
  end
end
