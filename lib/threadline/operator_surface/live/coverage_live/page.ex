if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.CoverageLive.Page do
    @moduledoc false

    # The Coverage page body: header, alert, summary and table. CoverageLive
    # renders it with live controls, and a static preview renders the same body
    # inert. Whether the account may see it stays with CoverageLive.

    use Phoenix.Component

    alias Threadline.OperatorSurface.Live.CoverageLive.Components
    alias Threadline.OperatorSurface.Live.CoverageLive.Rows
    alias Threadline.OperatorSurface.Presentation
    alias Threadline.OperatorSurface.UI

    import Threadline.OperatorSurface.Live.CoverageLive.Rows, only: [coverage_path: 2]

    attr(:schema_param, :string, required: true)
    attr(:form_error, :string, default: nil)
    attr(:public?, :boolean, default: false)
    attr(:snapshot, :map, required: true)
    attr(:available_schemas, :list, default: [])
    attr(:base_path, :string, required: true)
    attr(:open_fixes, :any, default: [])
    attr(:announcement, :map, default: nil)
    attr(:static_preview, :boolean, default: false)
    attr(:schema_select_id, :string, default: "coverage-schema")

    def body(assigns) do
      ~H"""
      <Components.check_announcement announcement={@announcement} />

      <.coverage_header
        schema_param={@schema_param}
        form_error={@form_error}
        snapshot={@snapshot}
        available_schemas={@available_schemas}
        static_preview={@static_preview}
        schema_select_id={@schema_select_id}
      />

      <%= if @form_error do %>
        <.invalid_schema
          form_error={@form_error}
          base_path={@base_path}
          public?={@public?}
          static_preview={@static_preview}
        />
      <% else %>
        <Components.coverage_alert snapshot={@snapshot} schema={@schema_param} />

        <Components.coverage_verdict
          :if={Components.result?(@snapshot)}
          snapshot={@snapshot}
          schema={@schema_param}
        />

        <Rows.coverage_table
          :if={Components.result?(@snapshot) and not Components.empty_snapshot?(@snapshot)}
          id_prefix={@schema_select_id}
          coverage_for_schema={@snapshot}
          schema_param={@schema_param}
          base_path={@base_path}
          open_fixes={@open_fixes}
          static_preview={@static_preview}
        />
      <% end %>
      """
    end

    attr(:schema_param, :string, required: true)
    attr(:form_error, :string, default: nil)
    attr(:snapshot, :map, required: true)
    attr(:available_schemas, :list, default: [])
    attr(:static_preview, :boolean, required: true)
    attr(:schema_select_id, :string, required: true)

    defp coverage_header(assigns) do
      ~H"""
      <UI.Page.page_header title="Audit coverage">
        <:lede>
          Selected-schema audit readiness and table-level capture gaps.
        </:lede>
        <:meta>
          Schema: <%= @schema_param %>
          <%= if is_nil(@form_error) and is_nil(@snapshot.error) and @snapshot.last_checked_at do %>
            (<%= Presentation.checked_label(@snapshot.last_checked_at) %>)
          <% end %>
        </:meta>
        <:actions>
          <.schema_form
            schema={@schema_param}
            available_schemas={@available_schemas}
            static_preview={@static_preview}
            schema_select_id={@schema_select_id}
          />
          <UI.Actions.button
            icon={:refresh}
            phx-click={if !@static_preview, do: "refresh"}
            phx-disable-with="Checking…"
            disabled={not is_nil(@form_error)}
            inert={@static_preview}
          >
            Check again
          </UI.Actions.button>
        </:actions>
      </UI.Page.page_header>
      """
    end

    attr(:schema, :string, required: true)
    attr(:available_schemas, :list, default: [])
    attr(:static_preview, :boolean, required: true)
    attr(:schema_select_id, :string, required: true)

    defp schema_form(assigns) do
      assigns = assign(assigns, :options, Enum.map(assigns.available_schemas, &{&1, &1}))

      ~H"""
      <form
        phx-submit={if !@static_preview, do: "select-schema"}
        class="tl-schema-picker"
        aria-label="Coverage schema"
        inert={@static_preview}
      >
        <UI.Form.label for={@schema_select_id}>Schema</UI.Form.label>
        <UI.Form.input id={@schema_select_id} name="schema" type="select" options={@options} value={@schema} class="tl-schema-picker__control" />
        <UI.Actions.button type="submit" variant="primary">Apply schema</UI.Actions.button>
      </form>
      """
    end

    attr(:form_error, :string, required: true)
    attr(:base_path, :string, required: true)
    attr(:public?, :boolean, required: true)
    attr(:static_preview, :boolean, default: false)

    @doc false
    def invalid_schema(assigns) do
      ~H"""
      <UI.Display.alert variant="error">
        <p><%= @form_error %></p>
        <p :if={@public?}>Choose a schema from the list or use public schema.</p>
        <p :if={not @public?}>Choose a schema from the list.</p>
        <.link :if={@public?} inert={@static_preview} navigate={coverage_path(@base_path, "public")} class="tl-button tl-button--secondary">
          Use public schema
        </.link>
      </UI.Display.alert>
      """
    end
  end
end
