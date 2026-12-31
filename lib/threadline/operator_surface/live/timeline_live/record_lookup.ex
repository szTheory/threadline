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

    attr(:open, :boolean,
      default: nil,
      doc: "The open state the LiveView holds. Without it, expanded or an error opens it"
    )

    attr(:static_preview, :boolean, default: false)
    attr(:editable_preview, :boolean, default: false)

    def lookup(assigns) do
      prefix = if assigns.id == "tl-record-lookup", do: "record-lookup", else: assigns.id

      open =
        if is_nil(assigns.open),
          do: assigns.expanded or not is_nil(assigns.lookup.error),
          else: assigns.open

      # A preview has no LiveView to tell, so the browser alone opens it.
      held? = not (assigns.static_preview or assigns.editable_preview)
      assigns = assign(assigns, field_prefix: prefix, open: open, held?: held?)

      ~H"""
      <details
        :if={@tables != []}
        class="tl-filter-disclosure tl-timeline-record-lookup"
        open={@open}
      >
        <summary
          class="tl-filter-disclosure__summary"
          phx-click={if @held?, do: "toggle-disclosure"}
          phx-value-name={if @held?, do: "lookup"}
        >Look up a record</summary>
        <%!--
          Opening the lookup patches it, which would put an empty control back over
          one already picked. The server only ever echoes what was submitted, so the
          form keeps its own values.
        --%>
        <.dynamic_tag
          tag_name={if @editable_preview, do: "div", else: "form"}
          id={@id}
          class="tl-record-lookup__form"
          phx-update={if @held?, do: "ignore"}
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
