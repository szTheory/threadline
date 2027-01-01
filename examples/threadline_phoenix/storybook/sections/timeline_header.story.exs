defmodule ThreadlinePhoenixWeb.Storybook.Sections.TimelineHeaderStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias Threadline.OperatorSurface.Live.TimelineLive.{Filters, Helpers, RecordLookup}
  alias Threadline.OperatorSurface.Script
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  @tables ["ticket_replies", "tickets"]

  def doc do
    "See what the top of Timeline shows when it opens, with filters applied and when a filter needs correcting."
  end

  def source_doc do
    """
    Job: `job.acme-4521-investigation`. Route: `route.timeline`.

    The previews render `TimelineLive.Filters.timeline_command/1`, the page
    heading, search form and active filters, with the record lookup in it. The
    state that needs correcting also renders `results_feedback/1`, which holds
    the message.

    Fixtures: `Fixtures.default_timeline_filters/0`,
    `Fixtures.acme_4521_reply_filters/0` and `Fixtures.long_timeline_filters/0`.

    Timeline opened without filters goes to a 24-hour window before it draws, so
    the first state has that window filled in.

    Static previews: they do not run a search, and their buttons do nothing.
    """
  end

  def render(assigns) do
    {:error, form_error} = Helpers.validate_ui_filter_input(%{"actor_kind" => "user"})

    states = [
      state("default_window", "Opened without filters", Fixtures.default_timeline_filters()),
      state("filtered", "Filters applied", Fixtures.acme_4521_reply_filters()),
      state("needs_correction", "Actor ID required", %{"actor_kind" => "user"}, form_error),
      state("long_values", "Long actor and request IDs", Fixtures.long_timeline_filters())
    ]

    assigns =
      assign(assigns,
        states: states,
        tables: @tables,
        lookup: %{table: "", record_id: "", error: nil}
      )

    ~H"""
    <Script.js />
    <div class="psb-user-flow psb-section-states">
      <section :for={state <- @states} id={state.id} class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href={"#" <> state.id}>{state.title}</a></h2>
        </header>
        <.threadline_preview theme_mode="storybook" inset>
          <Filters.timeline_command
            filters_raw={state.filters}
            audited_tables={@tables}
            timeline_path={"#" <> state.id}
            form_error={state.form_error}
            static_preview
            preview_prefix={"timeline-header-" <> state.id}
          >
            <:lookup>
              <RecordLookup.lookup
                id={"timeline-header-" <> state.id <> "-lookup"}
                tables={@tables}
                lookup={@lookup}
                editable_preview
              />
            </:lookup>
          </Filters.timeline_command>
          <Filters.results_feedback
            :if={state.form_error}
            form_error={state.form_error}
            query_error={false}
            timeline_path={"#" <> state.id}
            filter_query=""
            empty_changes={false}
            unknown_table_attempted={false}
            filters_raw={state.filters}
            audited_tables={@tables}
            match_count={nil}
            static_preview
          />
        </.threadline_preview>
      </section>
    </div>
    """
  end

  defp state(id, title, filters, form_error \\ nil),
    do: %{id: id, title: title, filters: filters, form_error: form_error}
end
