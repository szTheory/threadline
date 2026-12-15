if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.TimelineLive.RecordLookup do
    @moduledoc false
    use Phoenix.Component

    alias Threadline.OperatorSurface.UI

    @doc false
    attr(:id, :string, default: "tl-record-lookup")
    attr(:tables, :list, required: true)
    attr(:lookup, :map, required: true)
    attr(:expanded, :boolean, default: false)
    attr(:static_preview, :boolean, default: false)
    attr(:editable_preview, :boolean, default: false)

    def lookup(assigns) do
      prefix = if assigns.id == "tl-record-lookup", do: "record-lookup", else: assigns.id
      assigns = assign(assigns, :field_prefix, prefix)

      ~H"""
      <details
        :if={@tables != []}
        class="tl-filter-disclosure tl-timeline-record-lookup"
        open={@expanded or not is_nil(@lookup.error)}
      >
        <summary class="tl-filter-disclosure__summary">Look up a record</summary>
        <.dynamic_tag
          tag_name={if @editable_preview, do: "div", else: "form"}
          id={@id}
          class="tl-record-lookup__form"
          phx-submit={if !@editable_preview, do: "open-row-history"}
          inert={@static_preview and !@editable_preview}
        >
          <UI.Form.field
            id={"#{@field_prefix}-table"}
            type="select"
            name="record_lookup[table]"
            label="Table"
            class="tl-toolbar__field tl-record-lookup__field"
            options={[{"Choose table", ""} | Enum.map(@tables, &{&1, &1})]}
            value={@lookup.table}
          />
          <UI.Form.field
            id={"#{@field_prefix}-id"}
            type="text"
            name="record_lookup[record_id]"
            label="Record id"
            class="tl-toolbar__field tl-record-lookup__field"
            value={@lookup.record_id}
            autocomplete="off"
          />
          <UI.Actions.button
            class="tl-record-lookup__submit"
            type={if @editable_preview, do: "button", else: "submit"}
            disabled={@editable_preview}
          >
            Open record history
          </UI.Actions.button>
        </.dynamic_tag>
        <UI.Display.alert :if={@lookup.error} variant="error">{@lookup.error}</UI.Display.alert>
      </details>
      """
    end

    def tables(schemas) when is_map(schemas),
      do: schemas |> Map.keys() |> Enum.map(&to_string/1) |> Enum.sort()

    def tables(_schemas), do: []
  end
end
