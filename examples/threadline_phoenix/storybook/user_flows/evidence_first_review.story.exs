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

    ## Evidence screen examples

    - [Evidence history](/dev/storybook/screens/evidence/history)
    - [Incomplete evidence link](/dev/storybook/screens/evidence/invalid_selection)
    - [Long cleanup reference](/dev/storybook/screens/evidence/long_reference)
    - [Saved evidence result section](/dev/storybook/sections/saved_evidence)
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
          <li><a href="#evidence-first-step-retention">Find the cleanup record</a></li>
          <li><a href="#evidence-first-step-select">See what it reported</a></li>
          <li><a href="#evidence-first-step-history">Look for earlier results</a></li>
        </ol>
      </nav>

      <section id="evidence-first-step-retention" class="psb-user-flow__step" aria-labelledby="evidence-first-title-retention">
        <header>
          <h2 id="evidence-first-title-retention" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#evidence-first-step-retention">Find the cleanup record</a></h2>
          <p class="psb-user-flow__description">
            If your app schedules cleanup, it deletes older audit history in the background.
            <strong>Completed</strong> tells you this cleanup finished.
            <strong>Saved cleanup results</strong> opens the results your app has saved for audit cleanups.
            Your app chooses what to save, so the Cleanup ID in this table does not open a result by itself.
            To share this one, <a href="#evidence-first-step-select">choose the Offboarded Co result</a> in that list.
          </p>
        </header>
        <RetentionPreview.screen scene={@retention_scene} show_deletion={false} />
      </section>

      <section id="evidence-first-step-select" class="psb-user-flow__step" aria-labelledby="evidence-first-title-select">
        <header>
          <h2 id="evidence-first-title-select" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#evidence-first-step-select">See what it reported</a></h2>
          <p class="psb-user-flow__description">
            The saved result says <strong>Completed</strong>. The time below tells you when Threadline saved that result. To confirm which records were deleted,
            you’d need to check separately.
          </p>
        </header>
        <EvidencePreview.screen fixture={@latest_fixture} id_prefix="evidence-first-select" />
      </section>

      <section id="evidence-first-step-history" class="psb-user-flow__step" aria-labelledby="evidence-first-title-history">
        <header>
          <h2 id="evidence-first-title-history" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#evidence-first-step-history">Look for earlier results</a></h2>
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
