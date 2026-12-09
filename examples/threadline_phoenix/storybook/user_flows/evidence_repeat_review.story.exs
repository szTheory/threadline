defmodule ThreadlinePhoenixWeb.Storybook.UserFlows.EvidenceRepeatReviewStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{EvidenceFixtures, EvidencePreview}

  def doc do
    "A teammate shares a link to the Offboarded Co cleanup result. Check whether the result changed since it was first recorded."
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

    - [Evidence history](/dev/storybook/screens/evidence/history)
    - [Incomplete evidence link](/dev/storybook/screens/evidence/invalid_selection)
    - [Long cleanup reference](/dev/storybook/screens/evidence/long_reference)
    - [Saved evidence result section](/dev/storybook/sections/saved_evidence)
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
    history_fixture = EvidenceFixtures.history()

    assigns = assign(assigns, latest_fixture: latest_fixture, history_fixture: history_fixture)

    ~H"""
    <div class="psb-user-flow" data-storybook-guide>
      <nav aria-label="Repeat Evidence review steps">
        <ol class="psb-user-flow__steps">
          <li><a href="#evidence-repeat-step-latest">Read the shared result</a></li>
          <li><a href="#evidence-repeat-step-history">Compare saved results</a></li>
          <li><a href="#evidence-repeat-step-return">Return to latest</a></li>
        </ol>
      </nav>

      <section id="evidence-repeat-step-latest" class="psb-user-flow__step" aria-labelledby="evidence-repeat-title-latest">
        <header>
          <h2 id="evidence-repeat-title-latest" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#evidence-repeat-step-latest">Read the shared result</a></h2>
          <p class="psb-user-flow__description">
            The shared link already identifies the Offboarded Co cleanup. The latest result says it completed.
          </p>
        </header>
        <EvidencePreview.screen fixture={@latest_fixture} id_prefix="evidence-repeat-latest" />
      </section>

      <section id="evidence-repeat-step-history" class="psb-user-flow__step" aria-labelledby="evidence-repeat-title-history">
        <header>
          <h2 id="evidence-repeat-title-history" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#evidence-repeat-step-history">Compare saved results</a></h2>
          <p class="psb-user-flow__description">
            The earlier result says the cleanup was running. The newer result records completion for the same cleanup.
          </p>
        </header>
        <EvidencePreview.screen fixture={@history_fixture} id_prefix="evidence-repeat-history" />
      </section>

      <section id="evidence-repeat-step-return" class="psb-user-flow__step" aria-labelledby="evidence-repeat-title-return">
        <header>
          <h2 id="evidence-repeat-title-return" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#evidence-repeat-step-return">Return to latest</a></h2>
          <p class="psb-user-flow__description">
            In Admin, <strong>Back to latest evidence</strong> returns to the newest result for this cleanup.
          </p>
        </header>
        <EvidencePreview.screen fixture={@latest_fixture} id_prefix="evidence-repeat-return" />
      </section>
    </div>
    """
  end
end
