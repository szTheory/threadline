defmodule ThreadlinePhoenixWeb.Storybook.Sections.TimelineRecordLookupStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.TimelineLive.RecordLookup
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc, do: "Find a record’s history by table and record ID."

  def source_doc do
    """
    Try selecting a table and editing the ReplyDock record ID. These examples show the lookup,
    the missing-table error, and a long table name and record ID. Opening record history is
    available on the mounted Timeline and requires the host’s mapped tables and access rules.
    """
  end

  def render(assigns) do
    record_id = "be1762ea-4371-406c-af82-cbbe4dd27126"

    assigns =
      assign(assigns,
        tables: ["ticket_replies", "tickets"],
        examples: [
          {"lookup", "Look up a ticket reply",
           %{table: "ticket_replies", record_id: record_id, error: nil}},
          {"validation", "Table required",
           %{table: "", record_id: record_id, error: "Choose a table to open record history."}},
          {"long", "Long table name and record ID", Fixtures.long_record_lookup()}
        ]
      )

    ~H"""
    <div class="psb-user-flow psb-section-states">
      <section :for={{id, title, lookup} <- @examples} class="psb-user-flow__step" id={id}>
        <header>
          <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href={"##{id}"}>{title}</a></h2>
        </header>
        <.threadline_preview theme_mode="storybook" inset>
          <RecordLookup.lookup
            id={"record-lookup-story-#{id}"}
            tables={if lookup.table in ["" | @tables], do: @tables, else: [lookup.table | @tables]}
            lookup={lookup}
            expanded
            editable_preview
          />
        </.threadline_preview>
      </section>
    </div>
    """
  end
end
