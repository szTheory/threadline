defmodule ThreadlinePhoenixWeb.Storybook.UserFlows.CoverageFixStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias Threadline.OperatorSurface.Live.CoverageLive
  alias ThreadlinePhoenixWeb.Storybook.CoveragePreview
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "Capture on ticket replies was switched off for a reply import and left off. " <>
      "Find the table, turn capture back on and check again. " <>
      "If losing a table's history would be a defect, add it to the verify_coverage expected_tables list in the same change that adds its capture. " <>
      "Names are checked in whichever --schema the run uses, so don't add a table from another schema to a run that checks public."
  end

  def source_doc do
    """
    Job: `job.operator-coverage-readiness`.

    Route: `route.coverage` at `/audit/coverage`.

    Fixture: `Fixtures.coverage_fix_flow/0` gives one ReplyDock schema before and
    after the fix, with the same tables in both.

    `mix threadline.verify_coverage` checks the names in `:expected_tables` in
    whichever `--schema` the run uses. Add a `public` table to that list in the
    same change that adds its capture when losing its history would be a defect.
    Do not add a table from another schema to a run that checks `public`.

    ## Coverage screen examples

    - [Capture switched off](/dev/storybook/screens/coverage/capture_off)
    - [Every table recorded](/dev/storybook/screens/coverage/all_recorded)

    Static screens: they do not check permissions, read the database or run a fix.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :flow, Fixtures.coverage_fix_flow())

    ~H"""
    <div class="psb-user-flow" data-storybook-guide>
      <section id="coverage-fix-step-find" class="psb-user-flow__step" aria-labelledby="coverage-fix-title-find">
        <header>
          <h2 id="coverage-fix-title-find" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#coverage-fix-step-find">Find the table that isn't recorded</a></h2>
          <p class="psb-user-flow__description">
            The header says <strong>public: Not ready (1 table)</strong>. The <strong>Needs a fix</strong> row says why.
          </p>
        </header>
        <CoveragePreview.screen scene={@flow.before} id_prefix="coverage-fix-find" />
      </section>

      <section id="coverage-fix-step-apply" class="psb-user-flow__step" aria-labelledby="coverage-fix-title-apply">
        <header>
          <h2 id="coverage-fix-title-apply" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#coverage-fix-step-apply">Turn capture back on</a></h2>
          <p class="psb-user-flow__description">
            Copy the SQL in the row and run it on the database. Changes made while capture was off are not in history.
          </p>
        </header>
        <.threadline_preview theme_mode="storybook" inset>
          <CoverageLive.coverage_table
            id_prefix="coverage-fix-apply"
            coverage_for_schema={@flow.before.snapshot}
            schema_param={@flow.before.schema}
            base_path={@flow.before.base_path}
            static_preview
          />
        </.threadline_preview>
      </section>

      <section id="coverage-fix-step-check" class="psb-user-flow__step" aria-labelledby="coverage-fix-title-check">
        <header>
          <h2 id="coverage-fix-title-check" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#coverage-fix-step-check">Check again</a></h2>
          <p class="psb-user-flow__description">
            <strong>public</strong> is <strong>Ready</strong>, and <strong>ticket_replies</strong> is <strong>Covered</strong> with <strong>View activity</strong>.
          </p>
        </header>
        <CoveragePreview.screen scene={@flow.after} id_prefix="coverage-fix-check" />
      </section>
    </div>
    """
  end
end
