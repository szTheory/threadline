defmodule ThreadlinePhoenixWeb.Storybook.Sections.SearchToolsStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias Threadline.OperatorSurface.Live.TimelineLive.{Filters, Helpers}
  alias Threadline.OperatorSurface.Script
  alias Threadline.Semantics.ActorRef
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "See what Search tools offers for the applied search, and what it says when a filter or a saved search has a problem."
  end

  def source_doc do
    """
    Job: `job.acme-4521-investigation`. Route: `route.timeline`.

    The previews render `TimelineLive.Filters.timeline_filter_drawer/1`, drawn
    open where it stands. On Timeline the Search tools button opens it over the
    page.

    Fixtures: `Fixtures.saved_searches/0` and `Fixtures.long_saved_search/0`.

    Static previews: they do not save, delete or export, and their buttons do
    nothing except copy the search URL.
    """
  end

  def render(assigns) do
    {:error, form_error} = Helpers.validate_ui_filter_input(%{"actor_kind" => "user"})
    {:ok, agent} = ActorRef.new(:user, Fixtures.acme_4521_transaction().actor)
    {:ok, anonymous} = ActorRef.new(:anonymous)

    drawer = %{
      coverage_enabled: true,
      evidence_enabled: true,
      exports_enabled: true,
      actor_ref: agent,
      saved_views: Fixtures.saved_searches(),
      search_url: "https://support.replydock.example/audit/timeline?table=ticket_replies",
      form_error: nil,
      base_path: "/audit",
      filter_query: "table=ticket_replies",
      export_ready: true,
      background_export_ready: true,
      saved_search_error: nil
    }

    states = [
      state("saved_searches", "Saved searches", drawer),
      state("no_saved_searches", "No saved searches", %{drawer | saved_views: []}),
      state("anonymous_session", "Anonymous session", %{
        drawer
        | actor_ref: anonymous,
          saved_views: [],
          background_export_ready: false
      }),
      state("needs_correction", "A filter needs correcting", %{
        drawer
        | form_error: form_error,
          export_ready: false,
          background_export_ready: false
      }),
      state("delete_failed", "A saved search wasn't deleted", %{
        drawer
        | saved_search_error: "Could not delete this saved search. Try again."
      }),
      state("long_names", "Long saved search name", %{
        drawer
        | saved_views: [Fixtures.long_saved_search()]
      })
    ]

    assigns = assign(assigns, :states, states)

    ~H"""
    <Script.js />
    <div class="psb-user-flow psb-section-states">
      <section :for={state <- @states} id={state.id} class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href={"#" <> state.id}>{state.title}</a></h2>
        </header>
        <.threadline_preview theme_mode="storybook" class="tl-storybook-contained-dialog tl-storybook-whole-drawer">
          <Filters.timeline_filter_drawer
            {state.drawer}
            static_preview
            show
            id_prefix={"search-tools-" <> state.id}
          />
        </.threadline_preview>
      </section>
    </div>
    """
  end

  defp state(id, title, drawer), do: %{id: id, title: title, drawer: drawer}
end
