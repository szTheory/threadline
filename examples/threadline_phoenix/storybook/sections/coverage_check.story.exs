defmodule ThreadlinePhoenixWeb.Storybook.Sections.CoverageCheckStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias Threadline.OperatorSurface.Components.SurfaceHeader
  alias Threadline.OperatorSurface.Live.CoverageLive.Components
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "See what Check again reports: what is read out, and the message when a check can't run."
  end

  def source_doc do
    """
    Job: `job.operator-coverage-readiness`. Route: `route.coverage`.

    The previews render `CoverageLive.Components.check_announcement/1` and
    `coverage_alert/1`. The words read out come from
    `SurfaceHeader.result_text/3`, as on the Coverage screen. The announcement is
    for screen readers, so each state writes it above the preview.

    Fixtures: `Fixtures.coverage_screen/1` with `:all_recorded`, `:no_tables`,
    `:no_tables_then_failed`, `:couldnt_check`, `:earlier_results` and
    `:long_schema_earlier_results`.

    Static previews: they do not check permissions or read the database.
    """
  end

  def render(assigns) do
    states =
      for {id, title, scene} <- [
            {"succeeded", "The check succeeded", :all_recorded},
            {"no_tables", "The check found no tables", :no_tables},
            {"failed_after_no_tables", "A later check failed and no tables were known",
             :no_tables_then_failed},
            {"never_checked", "The check failed with no earlier result", :couldnt_check},
            {"earlier_results", "The check failed and earlier results stay", :earlier_results},
            {"long_schema", "A long schema name", :long_schema_earlier_results}
          ] do
        %{snapshot: snapshot, schema: schema} = Fixtures.coverage_screen(scene)
        text = SurfaceHeader.result_text(snapshot, snapshot.error, schema)

        %{id: id, title: title, snapshot: snapshot, schema: schema, text: text}
      end

    assigns = assign(assigns, :states, states)

    ~H"""
    <div class="psb-user-flow psb-section-states">
      <section :for={state <- @states} id={state.id} class="psb-user-flow__step">
        <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href={"#" <> state.id}>{state.title}</a></h2>
        <p class="psb-user-flow__description">Read out after Check again: “{state.text}”.</p>
        <.threadline_preview theme_mode="storybook" inset>
          <Components.check_announcement announcement={%{id: state.id, text: state.text}} />
          <Components.coverage_alert snapshot={state.snapshot} schema={state.schema} />
        </.threadline_preview>
      </section>
    </div>
    """
  end
end
