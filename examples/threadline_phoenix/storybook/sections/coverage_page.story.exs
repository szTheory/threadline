defmodule ThreadlinePhoenixWeb.Storybook.Sections.CoveragePageStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias Threadline.OperatorSurface.Live.CoverageLive
  alias ThreadlinePhoenixWeb.Storybook.CoveragePreview
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "See what the Coverage page shows when a schema isn't ready, has no tables or can't be opened."
  end

  def source_doc do
    """
    Job: `job.operator-coverage-readiness`. Route: `route.coverage`.

    The previews render `CoverageLive.Page.body/1` and `invalid_schema/1`, the
    page below the app header. The Coverage screen stories show the same
    situations inside the app.

    Fixtures: `Fixtures.coverage_screen/1` with `:not_recorded`, `:no_tables`,
    `:couldnt_check`, `:schema_not_found` and `:long_names`.

    Static previews: they do not check permissions, read the database or run a fix.
    """
  end

  def render(assigns) do
    states = [
      {"not_ready", "A table isn't recorded", :not_recorded},
      {"no_tables", "The schema has no tables", :no_tables},
      {"couldnt_check", "The check failed with no earlier result", :couldnt_check},
      {"schema_not_found", "The schema doesn't exist", :schema_not_found},
      {"schema_not_found_no_public", "No public schema to go back to", :schema_not_found},
      {"long_names", "Long table names", :long_names}
    ]

    states =
      for {id, title, scene} <- states,
          do: %{id: id, title: title, scene: Fixtures.coverage_screen(scene)}

    assigns = assign(assigns, :states, states)

    ~H"""
    <div class="psb-user-flow psb-section-states">
      <section :for={state <- @states} id={state.id} class="psb-user-flow__step">
        <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href={"#" <> state.id}>{state.title}</a></h2>
        <.threadline_preview theme_mode="storybook" inset>
          <%= if state.id == "schema_not_found_no_public" do %>
            <CoverageLive.Page.invalid_schema
              form_error={state.scene.form_error}
              base_path={state.scene.base_path}
              public?={false}
              static_preview
            />
          <% else %>
            <CoveragePreview.body scene={state.scene} id_prefix={"coverage-page-" <> state.id} />
          <% end %>
        </.threadline_preview>
      </section>
    </div>
    """
  end
end
