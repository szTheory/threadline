if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.TimelineLive.RecordLookup do
    @moduledoc false
    use Phoenix.Component

    alias Threadline.OperatorSurface.{DisclosureEvents, UI}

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
      open =
        if is_nil(assigns.open),
          do: assigns.expanded or not is_nil(assigns.lookup.error),
          else: assigns.open

      # A preview has no LiveView to tell, so the browser alone opens it.
      held? = not (assigns.static_preview or assigns.editable_preview)
      assigns = assign(assigns, open: open, held?: held?)

      ~H"""
      <details
        :if={@tables != []}
        id={if @held?, do: "#{@id}-panel"}
        class="tl-filter-disclosure tl-timeline-record-lookup"
        open={@open}
        data-tl-toggle={if @held?, do: DisclosureEvents.toggle("toggle-disclosure", %{name: "lookup"})}
      >
        <summary
          class="tl-filter-disclosure__summary"
          phx-click={if @held?, do: DisclosureEvents.ask("#{@id}-panel")}
        >Look up a record</summary>
        <.lookup_form
          id={@id}
          tables={@tables}
          lookup={@lookup}
          static_preview={@static_preview}
          editable_preview={@editable_preview}
        />
        <UI.Display.alert :if={@lookup.error} variant="error">{@lookup.error}</UI.Display.alert>
      </details>
      """
    end

    # Its own component with a literal root, so LiveView skips it when only the
    # disclosure opens or closes. A patch that visited it would put an empty
    # control back over a table already picked.
    defp lookup_form(%{editable_preview: true} = assigns) do
      ~H"""
      <div id={@id} class="tl-record-lookup__form">
        <.fields id={@id} tables={@tables} lookup={@lookup} submit="button" />
      </div>
      """
    end

    defp lookup_form(assigns) do
      ~H"""
      <form
        id={@id}
        class="tl-record-lookup__form"
        phx-submit={if !@editable_preview, do: "open-row-history"}
        inert={@static_preview}
      >
        <.fields id={@id} tables={@tables} lookup={@lookup} submit="submit" />
      </form>
      """
    end

    defp fields(assigns) do
      prefix = if assigns.id == "tl-record-lookup", do: "record-lookup", else: assigns.id
      assigns = assign(assigns, :field_prefix, prefix)

      ~H"""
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
      <UI.Actions.button class="tl-record-lookup__submit" type={@submit}>
        Open record history
      </UI.Actions.button>
      """
    end

    def tables(schemas) when is_map(schemas),
      do: schemas |> Map.keys() |> Enum.map(&to_string/1) |> Enum.sort()

    def tables(_schemas), do: []
  end
end
