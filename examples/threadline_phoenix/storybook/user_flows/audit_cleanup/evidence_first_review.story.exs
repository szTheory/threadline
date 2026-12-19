defmodule ThreadlinePhoenixWeb.Storybook.UserFlows.EvidenceFirstReviewStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{
    EvidenceFixtures,
    EvidencePreview,
    Fixtures,
    RetentionPreview
  }

  def doc do
    "Your app keeps audit history for a fixed period. Check whether a cleanup finished and find the saved result if you need to share it."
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

    ## Results screen examples

    - [All cleanup results](/dev/storybook/screens/evidence/history)
    - [Incomplete results link](/dev/storybook/screens/evidence/invalid_selection)
    - [Long cleanup reference](/dev/storybook/screens/evidence/long_reference)
    - [Saved result section](/dev/storybook/sections/saved_evidence)
    - [Cleanup result](/dev/storybook/screens/evidence/ordinary)
    - [No matching results](/dev/storybook/screens/evidence/no_match)
    - [Results could not load](/dev/storybook/screens/evidence/read_failure)
    - [Results disabled by host](/dev/storybook/screens/evidence/capability_disabled)

    These deterministic scenes use the shared production Retention and Evidence
    presentations. This is a static presentation only: it does not navigate,
    authorize, read repository data, or manage focus. The recorded verdict is
    about this snapshot; it does not establish purge completion, complete
    capture, or whether other activity occurred.
    """
  end

  def render(assigns) do
    retention_scene = Fixtures.operations_retention_with_saved_results(:ordinary)

    latest_fixture = EvidenceFixtures.ordinary()
    history_fixture = EvidenceFixtures.history()

    assigns =
      assign(assigns,
        retention_scene: retention_scene,
        latest_fixture: latest_fixture,
        history_fixture: history_fixture
      )

    ~H"""
    <div class="psb-user-flow" data-storybook-guide>
      <nav aria-label="Retention evidence walkthrough">
        <ol class="psb-user-flow__steps">
          <li><a href="#evidence-first-step-retention">On Audit cleanup: find the result</a></li>
          <li><a href="#evidence-first-step-select">In cleanup results: read the result</a></li>
          <li><a href="#evidence-first-step-history">In cleanup results: look for earlier results</a></li>
        </ol>
      </nav>

      <section id="evidence-first-step-retention" class="psb-user-flow__step" aria-labelledby="evidence-first-title-retention">
        <header>
          <h2 id="evidence-first-title-retention" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#evidence-first-step-retention">On Audit cleanup: find the result</a></h2>
          <p class="psb-user-flow__description">
            Your app records cleanup results separately from this log.
            Match one to the cleanup by its recorded time, then choose <strong>View result</strong>.
          </p>
        </header>
        <RetentionPreview.screen scene={@retention_scene} />
      </section>

      <section id="evidence-first-step-select" class="psb-user-flow__step" aria-labelledby="evidence-first-title-select">
        <header>
          <h2 id="evidence-first-title-select" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#evidence-first-step-select">In cleanup results: read the result</a></h2>
          <p class="psb-user-flow__description">
            <strong>View result</strong> opens it in Cleanup results. It says when the result was saved and that the cleanup completed.
            It doesn’t show which records were deleted.
          </p>
        </header>
        <EvidencePreview.screen fixture={@latest_fixture} id_prefix="evidence-first-select" />
      </section>

      <section id="evidence-first-step-history" class="psb-user-flow__step" aria-labelledby="evidence-first-title-history">
        <header>
          <h2 id="evidence-first-title-history" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#evidence-first-step-history">In cleanup results: look for earlier results</a></h2>
          <p class="psb-user-flow__description">
            The first result shows the cleanup was still running. The later result says it completed.
          </p>
        </header>
        <EvidencePreview.screen fixture={@history_fixture} id_prefix="evidence-first-history" />
      </section>
    </div>
    """
  end
end
