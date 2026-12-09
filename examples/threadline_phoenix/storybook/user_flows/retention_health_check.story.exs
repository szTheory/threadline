defmodule ThreadlinePhoenixWeb.Storybook.UserFlows.RetentionHealthCheckStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "Check that audit cleanups are finishing, so old audit history doesn't pile up."
  end

  def source_doc do
    """
    Job: `job.operator-retention-operations`.

    Route: `route.retention` at `/audit/policy/retention`.

    Scenes: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention/1` with
    `:ordinary`, `:many` and `:empty`, rendered by the shared production Audit
    cleanup screen.

    This is a static presentation. It does not read cleanup history, run a
    cleanup, or check that the host has scheduled one. A completed cleanup does not
    show which records were deleted.
    """
  end

  def render(assigns) do
    assigns =
      assign(assigns,
        ordinary: Fixtures.operations_retention(:ordinary),
        failed: Fixtures.operations_retention(:many),
        empty: Fixtures.operations_retention(:empty)
      )

    ~H"""
    <div class="psb-user-flow" data-storybook-guide>
      <nav aria-label="Cleanup health walkthrough">
        <ol class="psb-user-flow__steps">
          <li><a href="#retention-health-step-latest">Read the latest cleanup</a></li>
          <li><a href="#retention-health-step-failed">Spot a failed cleanup</a></li>
          <li><a href="#retention-health-step-none">Nothing has run</a></li>
        </ol>
      </nav>

      <section id="retention-health-step-latest" class="psb-user-flow__step" aria-labelledby="retention-health-title-latest">
        <header>
          <h2 id="retention-health-title-latest" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#retention-health-step-latest">Read the latest cleanup</a></h2>
          <p class="psb-user-flow__description">
            <strong>Completed</strong> means it finished. <strong>Rows deleted</strong> shows how much it removed.
          </p>
        </header>
        <RetentionPreview.screen scene={@ordinary} show_deletion={false} />
      </section>

      <section id="retention-health-step-failed" class="psb-user-flow__step" aria-labelledby="retention-health-title-failed">
        <header>
          <h2 id="retention-health-title-failed" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#retention-health-step-failed">Spot a failed cleanup</a></h2>
          <p class="psb-user-flow__description">
            A failed cleanup says why. Old history keeps piling up until one finishes.
          </p>
        </header>
        <RetentionPreview.screen scene={@failed} show_deletion={false} />
      </section>

      <section id="retention-health-step-none" class="psb-user-flow__step" aria-labelledby="retention-health-title-none">
        <header>
          <h2 id="retention-health-title-none" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#retention-health-step-none">Nothing has run</a></h2>
          <p class="psb-user-flow__description">
            No cleanups means none has run yet. Check that your app has scheduled cleanup turned on.
          </p>
        </header>
        <RetentionPreview.screen scene={@empty} show_deletion={false} />
      </section>
    </div>
    """
  end
end
