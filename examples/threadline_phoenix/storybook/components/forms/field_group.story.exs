defmodule ThreadlinePhoenixWeb.Storybook.Components.Forms.FieldGroupStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    nil
  end

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Field Group component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `UI.Form.field_group/1` around Timeline's search
        fields. You can enter the request or job ID and table or use the native table suggestions; the
        static preview does not query or submit host data.

        Fixture provenance: the request ID and table names come from
        `Fixtures.replydock_correlation_refs().ordinary` and
        `Fixtures.acme_4521_transaction().changes`. The date range matches the ReplyDock
        investigation preview: one UTC hour around the recorded close. Both legends name the
        purpose of the group.
        """)
    }
  end

  def function, do: &UI.Form.field_group/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview
      theme_mode="storybook"
      surface="transparent"
      class="tl-toolbar tl-timeline-command tl-storybook-field-group"
    >
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    correlation_id = Fixtures.replydock_correlation_refs().ordinary

    tables =
      Fixtures.acme_4521_transaction().changes
      |> Enum.map(& &1.table)
      |> Enum.uniq()

    from = "2026-05-26T14:00"
    to = "2026-05-26T15:00"

    [
      %Variation{
        id: :ordinary,
        description: "Timeline search fields grouped under their shared date context.",
        attributes: %{legend: "Search Timeline"},
        slots: [
          timeline_fields("field-group-story-single-ordinary", correlation_id, tables, from, to)
        ]
      },
      %Variation{
        id: :long_legend,
        description: "Group label for a support incident search",
        attributes: %{legend: "Search changes for a support incident (UTC)"},
        slots: [
          timeline_fields(
            "field-group-story-single-long-legend",
            correlation_id,
            tables,
            from,
            to
          )
        ]
      }
    ]
  end

  defp timeline_fields(prefix, correlation_id, tables, from, to) do
    table_options = Enum.map_join(tables, "\n", &~s(<option value="#{&1}"></option>))

    """
    <div class="tl-filter-grid tl-filter-grid--primary">
      <Threadline.OperatorSurface.UI.Form.field
        id="#{prefix}-correlation-id"
        name="filter[correlation_id]"
        type="text"
        label="Request or job ID"
        value="#{correlation_id}"
        class="tl-toolbar__field tl-toolbar__field--wide"
      />
      <Threadline.OperatorSurface.UI.Form.field
        id="#{prefix}-table"
        name="filter[table]"
        type="text"
        label="Table"
        value="ticket_replies"
        placeholder="Find a table"
        list="#{prefix}-audited-tables"
        class="tl-toolbar__field"
      />
      <datalist id="#{prefix}-audited-tables">
        #{table_options}
      </datalist>
      <Threadline.OperatorSurface.UI.Form.field
        id="#{prefix}-from"
        name="filter[from]"
        type="datetime-local"
        label="From (UTC)"
        value="#{from}"
        max="#{to}"
        class="tl-toolbar__field"
      />
      <Threadline.OperatorSurface.UI.Form.field
        id="#{prefix}-to"
        name="filter[to]"
        type="datetime-local"
        label="To (UTC)"
        value="#{to}"
        min="#{from}"
        class="tl-toolbar__field"
      />
    </div>
    """
  end
end
