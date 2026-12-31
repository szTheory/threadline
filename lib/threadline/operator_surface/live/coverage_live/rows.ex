if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.CoverageLive.Rows do
    @moduledoc false

    use Phoenix.Component

    alias Threadline.OperatorSurface.Components.Icon
    alias Threadline.OperatorSurface.Coverage.Remediation
    alias Threadline.OperatorSurface.UI

    @baseline ~w(schema_migrations)

    attr(:coverage_for_schema, :map, required: true)
    attr(:schema_param, :string, required: true)
    attr(:base_path, :string, required: true)
    attr(:static_preview, :boolean, default: false)
    attr(:open_fixes, :any, default: [])
    # Sets this table's element ids apart where a page shows more than one.
    attr(:id_prefix, :string, default: "coverage")

    def coverage_table(assigns) do
      entries = Map.new(assigns.coverage_for_schema.entries, &{&1.table, &1})

      {warned, covered} =
        Enum.split_with(
          assigns.coverage_for_schema.tables[:covered],
          &Remediation.warned?(Map.fetch!(entries, &1))
        )

      assigns = assign(assigns, entries: entries, warned: warned, covered: covered)

      ~H"""
      <div class="tl-table-wrap" data-testid="coverage-table">
        <table aria-label={"Coverage for schema #{@schema_param}"} class="tl-table tl-table--coverage tl-table--compact tl-table--sticky tl-table--actionable tl-table--responsive">
          <thead>
            <tr><th>TABLE</th><th>STATUS</th><th>DETAILS</th></tr>
          </thead>
          <tbody>
            <.needs_fix_row
              :for={table <- @coverage_for_schema.tables[:needs_fix]}
              entry={Map.fetch!(@entries, table)}
              schema={@schema_param}
              base_path={@base_path}
              static_preview={@static_preview}
              id_prefix={@id_prefix}
            />
            <.not_covered_row
              :for={table <- @coverage_for_schema.tables[:uncovered]}
              entry={Map.fetch!(@entries, table)}
              schema={@schema_param}
              base_path={@base_path}
              static_preview={@static_preview}
              open?={table in @open_fixes}
              id_prefix={@id_prefix}
            />
            <.warned_row
              :for={table <- @warned}
              entry={Map.fetch!(@entries, table)}
              schema={@schema_param}
              base_path={@base_path}
              static_preview={@static_preview}
              open?={table in @open_fixes}
              id_prefix={@id_prefix}
            />
            <.expected_gap_row :for={table <- @coverage_for_schema.tables[:expected_uncovered]} table={table} />
            <.covered_row
              :for={table <- @covered}
              table={table}
              partitioned?={Map.fetch!(@entries, table).partitioned?}
              schema={@schema_param}
              base_path={@base_path}
              static_preview={@static_preview}
            />
          </tbody>
        </table>
      </div>
      """
    end

    attr(:entry, :map, required: true)
    attr(:schema, :string, required: true)
    attr(:base_path, :string, required: true)
    attr(:static_preview, :boolean, required: true)
    attr(:id_prefix, :string, required: true)

    defp needs_fix_row(assigns) do
      assigns = assign(assigns, :fix, Remediation.for_entry(assigns.schema, assigns.entry))

      ~H"""
      <tr class="tl-table__row--needs-fix">
        <td data-label="TABLE"><code>{@entry.table}</code></td>
        <td data-label="STATUS"><span class="tl-chip tl-chip--danger">Needs a fix</span></td>
        <td data-label="DETAILS" class="tl-table__actions">
          <div class="tl-coverage-actions">
            <p :for={cause <- @fix.causes} class="tl-coverage-cause"><.sentence parts={cause} /></p>
            <p :for={pointer <- @fix.pointers} class="tl-coverage-pointer"><.pointer pointer={pointer} linked={pointer.schema != @schema} base_path={@base_path} static_preview={@static_preview} /></p>
            <p :for={step <- @fix.steps} class="tl-coverage-step"><.sentence parts={step} /></p>
            <.fix_block
              :for={block <- @fix.blocks}
              block={block}
              table={"#{@schema}.#{@entry.table}"}
              static_preview={@static_preview}
              id_prefix={@id_prefix}
            />
          </div>
        </td>
      </tr>
      """
    end

    attr(:entry, :map, required: true)
    attr(:schema, :string, required: true)
    attr(:base_path, :string, required: true)
    attr(:static_preview, :boolean, required: true)
    attr(:open?, :boolean, required: true)
    attr(:id_prefix, :string, required: true)

    defp not_covered_row(assigns) do
      assigns = assign(assigns, :fix, Remediation.for_entry(assigns.schema, assigns.entry))

      ~H"""
      <tr class="tl-table__row--uncovered">
        <td data-label="TABLE"><code>{@entry.table}</code></td>
        <td data-label="STATUS"><span class="tl-chip tl-chip--danger">Not covered</span></td>
        <td data-label="DETAILS" class="tl-table__actions">
          <div class="tl-coverage-actions">
            <p :for={cause <- @fix.causes} class="tl-coverage-cause"><.sentence parts={cause} /></p>
            <p :for={pointer <- @fix.pointers} class="tl-coverage-pointer"><.pointer pointer={pointer} linked={pointer.schema != @schema} base_path={@base_path} static_preview={@static_preview} /></p>
            <%= if @fix.by_hand? do %>
              <p :for={step <- @fix.steps} class="tl-coverage-step"><.sentence parts={step} /></p>
              <.expected_gap_hint />
            <% else %>
              <.disclosed_fix
                :if={@fix.pointers == []}
                label="Add capture"
                fix={@fix}
                table={@entry.table}
                schema={@schema}
                open?={@open?}
                static_preview={@static_preview}
                id_prefix={@id_prefix}
              >
                <.expected_gap_hint />
              </.disclosed_fix>
            <% end %>
          </div>
        </td>
      </tr>
      """
    end

    # The other way out for a Not covered table.
    defp expected_gap_hint(assigns) do
      ~H"""
      <p class="tl-hint tl-row-action__hint">Not meant to be recorded? Add its name to <code>expected_uncovered_tables</code>, which applies in every schema, and restart your app.</p>
      """
    end

    attr(:entry, :map, required: true)
    attr(:schema, :string, required: true)
    attr(:base_path, :string, required: true)
    attr(:static_preview, :boolean, required: true)
    attr(:open?, :boolean, required: true)
    attr(:id_prefix, :string, required: true)

    # Covered, with something Threadline could not check. The fix is optional.
    defp warned_row(assigns) do
      assigns = assign(assigns, :fix, Remediation.for_entry(assigns.schema, assigns.entry))

      ~H"""
      <tr class="tl-table__row--covered tl-table__row--warning">
        <td data-label="TABLE"><code>{@entry.table}</code></td>
        <td data-label="STATUS">
          <span class="tl-coverage-status"><span class="tl-chip tl-chip--success">Covered</span> <span class="tl-chip tl-chip--warning">Warning</span></span>
        </td>
        <td data-label="DETAILS" class="tl-table__actions">
          <div class="tl-coverage-actions">
            <p :for={cause <- @fix.causes} class="tl-coverage-cause"><.sentence parts={cause} /></p>
            <.view_activity table={@entry.table} partitioned?={@entry.partitioned?} schema={@schema} base_path={@base_path} static_preview={@static_preview} />
            <.disclosed_fix
              :if={@fix.blocks != [] or @fix.steps != []}
              label="Optional fix"
              fix={@fix}
              table={@entry.table}
              schema={@schema}
              open?={@open?}
              static_preview={@static_preview}
              id_prefix={@id_prefix}
            />
          </div>
        </td>
      </tr>
      """
    end

    attr(:label, :string, required: true)
    attr(:fix, :map, required: true)
    attr(:table, :string, required: true)
    attr(:schema, :string, required: true)
    attr(:open?, :boolean, required: true)
    attr(:static_preview, :boolean, required: true)
    attr(:id_prefix, :string, required: true)
    slot(:inner_block)

    # The LiveView holds which fixes are open. A static preview has no server to
    # tell, so it leaves the element to the browser.
    defp disclosed_fix(assigns) do
      ~H"""
      <details class="tl-row-action tl-row-action--capture" open={@open?}>
        <summary class="tl-row-action__summary" phx-click={if !@static_preview, do: "toggle-fix"} phx-value-table={@table}>
          <Icon.icon name={:warning} class="tl-button__icon" />
          <span>{@label}</span>
          <span class="tl-sr-only">{" for #{@schema}.#{@table}"}</span>
        </summary>
        <div class="tl-row-action__body">
          <p :for={step <- @fix.steps} class="tl-coverage-step"><.sentence parts={step} /></p>
          <.fix_block
            :for={block <- @fix.blocks}
            block={block}
            table={"#{@schema}.#{@table}"}
            static_preview={@static_preview}
            id_prefix={@id_prefix}
          />
          {render_slot(@inner_block)}
        </div>
      </details>
      """
    end

    attr(:table, :string, required: true)

    defp expected_gap_row(assigns) do
      assigns = assign(assigns, :baseline?, assigns.table in @baseline)

      ~H"""
      <tr class="tl-table__row--expected">
        <td data-label="TABLE"><code>{@table}</code></td>
        <td data-label="STATUS"><span class="tl-chip tl-chip--warning">Expected gap</span></td>
        <td data-label="DETAILS" class="tl-table__actions">
          <div class="tl-coverage-actions">
            <p :if={@baseline?} class="tl-coverage-cause">Not recorded by default.</p>
            <p :if={!@baseline?} class="tl-coverage-cause">Listed in <code>expected_uncovered_tables</code>.</p>
            <span class="tl-hint">Does not block Ready</span>
          </div>
        </td>
      </tr>
      """
    end

    attr(:table, :string, required: true)
    attr(:partitioned?, :boolean, required: true)
    attr(:schema, :string, required: true)
    attr(:base_path, :string, required: true)
    attr(:static_preview, :boolean, required: true)

    defp covered_row(assigns) do
      ~H"""
      <tr class="tl-table__row--covered">
        <td data-label="TABLE"><code>{@table}</code></td>
        <td data-label="STATUS"><span class="tl-chip tl-chip--success">Covered</span></td>
        <td data-label="DETAILS" class="tl-table__actions">
          <div class="tl-coverage-actions">
            <.view_activity table={@table} partitioned?={@partitioned?} schema={@schema} base_path={@base_path} static_preview={@static_preview} />
          </div>
        </td>
      </tr>
      """
    end

    attr(:pointer, :map, required: true)
    attr(:linked, :boolean, required: true)
    attr(:base_path, :string, required: true)
    attr(:static_preview, :boolean, required: true)

    # The other table to fix. It links only when it is listed on another page.
    # Punctuation sits against the name, so these templates stay on one line.
    defp pointer(%{pointer: %{kind: :parent}} = assigns) do
      ~H"Fix <.table_name pointer={@pointer} linked={@linked} base_path={@base_path} static_preview={@static_preview} />. This partition uses its capture."
    end

    defp pointer(%{pointer: %{kind: :cover}} = assigns) do
      ~H"Add capture to <.table_name pointer={@pointer} linked={@linked} base_path={@base_path} static_preview={@static_preview} /> to cover this partition"
    end

    defp pointer(assigns) do
      ~H"Fix partition <.table_name pointer={@pointer} linked={@linked} base_path={@base_path} static_preview={@static_preview} />."
    end

    attr(:pointer, :map, required: true)
    attr(:linked, :boolean, required: true)
    attr(:base_path, :string, required: true)
    attr(:static_preview, :boolean, required: true)

    defp table_name(%{linked: true} = assigns) do
      ~H"<.link navigate={coverage_path(@base_path, @pointer.schema)} inert={@static_preview}><code>{qualified({@pointer.schema, @pointer.table})}</code></.link>"
    end

    defp table_name(assigns),
      do: ~H"<code>{qualified({@pointer.schema, @pointer.table})}</code>"

    attr(:table, :string, required: true)
    attr(:partitioned?, :boolean, required: true)
    attr(:schema, :string, required: true)
    attr(:base_path, :string, required: true)
    attr(:static_preview, :boolean, required: true)

    # PostgreSQL records a partitioned table's changes under the partition's
    # name, so a link for the parent would always find nothing.
    defp view_activity(%{partitioned?: true} = assigns) do
      ~H"""
      <span class="tl-hint">Changes are listed under each partition.</span>
      """
    end

    defp view_activity(assigns) do
      ~H"""
      <.link inert={@static_preview} navigate={timeline_table_path(@base_path, @table, @schema)} class="tl-button tl-button--compact tl-button--ghost">
        <Icon.icon name={:search} class="tl-button__icon" />
        View activity
      </.link>
      """
    end

    attr(:block, :map, required: true)
    attr(:table, :string, required: true)
    attr(:static_preview, :boolean, required: true)
    attr(:id_prefix, :string, required: true)

    # One thing to run: what it is, the text itself, and what to do next.
    # Without the script the text is plain and selectable. A button's label
    # replaces what is inside it, so it also points at the text to be read.
    defp fix_block(assigns) do
      key = :erlang.phash2({assigns.table, assigns.block.step, assigns.block.value})
      assigns = assign(assigns, :code_id, "#{assigns.id_prefix}-fix-#{key}")

      ~H"""
      <div class="tl-fix">
        <span class="tl-command-copy__label">{block_label(@block)}</span>
        <div class="tl-command-copy">
          <UI.Display.inline_copy
            :if={@block.copy?}
            value={@block.value}
            label={copy_label(@block.kind, @table)}
            hint="Click to copy"
            class="tl-command-copy__value"
            inert={@static_preview}
            aria-describedby={@code_id}
          >
            <code id={@code_id} class="tl-remediation__command">{@block.value}</code>
          </UI.Display.inline_copy>
          <code :if={!@block.copy?} class="tl-remediation__command">{@block.value}</code>
        </div>
        <span class="tl-hint tl-row-action__hint"><.sentence parts={@block.follow_up} /></span>
      </div>
      """
    end

    defp block_label(%{kind: kind, step: nil}), do: kind_label(kind)
    defp block_label(%{kind: kind, step: step}), do: "#{step}. #{kind_label(kind)}"

    defp kind_label(:sql), do: "SQL"
    defp kind_label(:migration), do: "Migration code"
    defp kind_label(:command), do: "Command"

    defp copy_label(:sql, table), do: "Copy SQL for #{table}"
    defp copy_label(:migration, table), do: "Copy migration code for #{table}"
    defp copy_label(:command, table), do: "Copy command for #{table}"

    # Parts are joined with no space of their own, so these templates stay on
    # one line.
    attr(:parts, :list, required: true)

    defp sentence(assigns), do: ~H"<.part :for={part <- @parts} part={part} />"

    attr(:part, :any, required: true)

    defp part(%{part: {:code, value}} = assigns) do
      assigns = assign(assigns, :value, value)
      ~H"<code>{@value}</code>"
    end

    defp part(assigns), do: ~H"{@part}"

    defp qualified({schema, table}), do: "#{schema}.#{table}"

    @doc false
    def coverage_path(base_path, schema) do
      "#{base_path}/coverage?#{URI.encode_query(%{"schema" => schema})}"
    end

    # The schema is always named, `public` included, so Timeline never mixes in
    # a same-named table from another schema.
    defp timeline_table_path(base_path, table, schema) do
      "#{base_path}/timeline?#{URI.encode_query(%{"table_schema" => schema, "table" => table})}"
    end
  end
end
