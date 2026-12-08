defmodule ThreadlinePhoenixWeb.Storybook.UserFlows.EvidenceFirstReviewStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias ThreadlinePhoenixWeb.Storybook.{
    EvidenceFixtures,
    EvidencePreview,
    Fixtures,
    RetentionPreview
  }

  def doc do
    "Start at Retention, choose the exact Offboarded Co run, and review its proof history."
  end

  def source_doc do
    """
    Job: `job.operator-evidence-review`.

    Route: `route.evidence` at `/audit/evidence`.

    Scenario: `scenario.offboarded-co-retention-boundary` uses the seeded
    `walk-retention-offboarded-co` retention reference.

    The Retention handoff URL carries `subject=retention_run`; it selects the
    subject only. The reviewer chooses the exact Offboarded Co reference in the
    latest Evidence view. The repeat-review flow starts at `/audit/evidence`
    with that selected subject and reference already present.

    ## Evidence screen examples

    - [Ordinary selected snapshot](/dev/storybook/screens/evidence/ordinary)
    - [No matching evidence](/dev/storybook/screens/evidence/no_match)
    - [Repository read failure](/dev/storybook/screens/evidence/read_failure)
    - [Host capability disabled](/dev/storybook/screens/evidence/capability_disabled)

    These deterministic scenes use the shared production Retention and Evidence
    presentations. This is a static presentation only: it does not navigate,
    authorize, read repository data, or manage focus. The recorded verdict is
    about this snapshot; it does not establish purge completion, complete
    capture, or whether other activity occurred.
    """
  end

  def render(assigns) do
    retention_scene =
      Fixtures.operations_retention(:ordinary)
      |> Map.update!(
        :retention_actions,
        &Map.put(&1, :evidence_path, "/audit/evidence?subject=retention_run")
      )

    latest_fixture = EvidenceFixtures.ordinary()
    history_fixture = Map.update!(latest_fixture, :request, &Map.put(&1, :mode, :history))

    assigns =
      assign(assigns,
        retention_scene: retention_scene,
        latest_fixture: latest_fixture,
        history_fixture: history_fixture
      )

    ~H"""
    <div class="psb-user-flow" data-storybook-guide>
      <nav aria-label="First-time Evidence review steps">
        <ol class="psb-user-flow__steps">
          <li><a href="#evidence-first-step-retention">Start in Retention</a></li>
          <li><a href="#evidence-first-step-select">Choose the exact run</a></li>
          <li><a href="#evidence-first-step-history">Review proof history</a></li>
        </ol>
      </nav>

      <section id="evidence-first-step-retention" class="psb-user-flow__step" aria-labelledby="evidence-first-title-retention">
        <header>
          <h2 id="evidence-first-title-retention" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#evidence-first-step-retention">Start in Retention</a></h2>
          <p class="psb-user-flow__description">
            Select <strong>Review evidence</strong>. This handoff chooses the <strong>Retention run</strong> subject,
            not a particular run.
          </p>
        </header>
        <RetentionPreview.screen scene={@retention_scene} />
      </section>

      <section id="evidence-first-step-select" class="psb-user-flow__step" aria-labelledby="evidence-first-title-select">
        <header>
          <h2 id="evidence-first-title-select" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#evidence-first-step-select">Choose the exact run</a></h2>
          <p class="psb-user-flow__description">
            In latest Evidence, select the Offboarded Co reference shown here. The recorded verdict applies only to this snapshot.
          </p>
        </header>
        <EvidencePreview.screen fixture={@latest_fixture} id_prefix="evidence-first-select" />
      </section>

      <section id="evidence-first-step-history" class="psb-user-flow__step" aria-labelledby="evidence-first-title-history">
        <header>
          <h2 id="evidence-first-title-history" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#evidence-first-step-history">Review proof history</a></h2>
          <p class="psb-user-flow__description">
            Open proof history for the selected reference. Use <strong>Back to latest for Retention run</strong> to return to that same reference.
          </p>
        </header>
        <EvidencePreview.screen fixture={@history_fixture} id_prefix="evidence-first-history" />
      </section>
    </div>
    """
  end
end
