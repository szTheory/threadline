defmodule ThreadlinePhoenixWeb.Storybook.UserFlows.EvidenceRepeatReviewStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias ThreadlinePhoenixWeb.Storybook.{EvidenceFixtures, EvidencePreview}

  def doc do
    "Open Evidence from the selected Offboarded Co reference and return from its proof history."
  end

  def source_doc do
    """
    Job: `job.operator-evidence-review`.

    Route: `route.evidence` at `/audit/evidence`.

    Fixture: `EvidenceFixtures.ordinary/0` supplies the exact Offboarded Co
    retention-run subject reference. This walkthrough begins with
    `subject=retention_run`, the fixture's exact `subject_ref_json`, and
    `mode=latest` already selected in the URL.

    ## Evidence screen examples

    - [Ordinary selected snapshot](/dev/storybook/screens/evidence/ordinary)
    - [No matching evidence](/dev/storybook/screens/evidence/no_match)
    - [Repository read failure](/dev/storybook/screens/evidence/read_failure)
    - [Host capability disabled](/dev/storybook/screens/evidence/capability_disabled)

    These deterministic scenes use the shared production Evidence presentation.
    This is a static presentation only: it does not navigate, authorize, read
    repository data, or manage focus. The recorded verdict is about this
    snapshot; it does not establish purge completion, complete capture, or
    whether other activity occurred.
    """
  end

  def render(assigns) do
    latest_fixture = EvidenceFixtures.ordinary()
    history_fixture = Map.update!(latest_fixture, :request, &Map.put(&1, :mode, :history))

    assigns = assign(assigns, latest_fixture: latest_fixture, history_fixture: history_fixture)

    ~H"""
    <div class="psb-user-flow" data-storybook-guide>
      <nav aria-label="Repeat Evidence review steps">
        <ol class="psb-user-flow__steps">
          <li><a href="#evidence-repeat-step-latest">Open the selected reference</a></li>
          <li><a href="#evidence-repeat-step-history">Review proof history</a></li>
          <li><a href="#evidence-repeat-step-return">Return to latest</a></li>
        </ol>
      </nav>

      <section id="evidence-repeat-step-latest" class="psb-user-flow__step" aria-labelledby="evidence-repeat-title-latest">
        <header>
          <h2 id="evidence-repeat-title-latest" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#evidence-repeat-step-latest">Open the selected reference</a></h2>
          <p class="psb-user-flow__description">
            Start from the Evidence URL with the Offboarded Co reference already selected. Confirm the full reference before reviewing the recorded verdict.
          </p>
        </header>
        <EvidencePreview.screen fixture={@latest_fixture} id_prefix="evidence-repeat-latest" />
      </section>

      <section id="evidence-repeat-step-history" class="psb-user-flow__step" aria-labelledby="evidence-repeat-title-history">
        <header>
          <h2 id="evidence-repeat-title-history" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#evidence-repeat-step-history">Review proof history</a></h2>
          <p class="psb-user-flow__description">
            Open history for this exact subject and reference. Compare the recorded entries in their saved order.
          </p>
        </header>
        <EvidencePreview.screen fixture={@history_fixture} id_prefix="evidence-repeat-history" />
      </section>

      <section id="evidence-repeat-step-return" class="psb-user-flow__step" aria-labelledby="evidence-repeat-title-return">
        <header>
          <h2 id="evidence-repeat-title-return" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#evidence-repeat-step-return">Return to latest</a></h2>
          <p class="psb-user-flow__description">
            Select <strong>Back to latest for Retention run</strong> to return to the same subject and reference.
          </p>
        </header>
        <EvidencePreview.screen fixture={@latest_fixture} id_prefix="evidence-repeat-return" />
      </section>
    </div>
    """
  end
end
