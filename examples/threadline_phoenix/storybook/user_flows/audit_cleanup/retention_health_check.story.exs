defmodule ThreadlinePhoenixWeb.Storybook.UserFlows.RetentionHealthCheckStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "Check that audit cleanup is on and finishing, so old audit history doesn't pile up."
  end

  def source_doc do
    """
    Job: `job.operator-retention-operations`.

    Route: `route.retention` at `/audit/policy/retention`.

    Scenes: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention/1` with
    `:ordinary` and `:many`, and
    `Fixtures.operations_retention_with_cleanup_mode/2` with `:off`, rendered by
    the shared production Audit cleanup screen. The fixture retention period is
    30 days.

    This is a static presentation. The page reads the retention settings, whether
    the cleanup job is running and the recorded cleanup history. It does not run
    a cleanup or change settings; the host changes settings in its application
    configuration. A completed cleanup does not show which records were deleted.
    """
  end

  def render(assigns) do
    assigns =
      assign(assigns,
        ordinary: Fixtures.operations_retention(:ordinary),
        failed: Fixtures.operations_retention(:many),
        off: Fixtures.operations_retention_with_cleanup_mode(:empty, :off)
      )

    ~H"""
    <div class="psb-user-flow" data-storybook-guide>
      <nav aria-label="Cleanup health walkthrough">
        <ol class="psb-user-flow__steps">
          <li><a href="#retention-health-step-working">Cleanup is working</a></li>
          <li><a href="#retention-health-step-failed">A cleanup failed</a></li>
          <li><a href="#retention-health-step-off">Cleanup is off</a></li>
        </ol>
      </nav>

      <section id="retention-health-step-working" class="psb-user-flow__step" aria-labelledby="retention-health-title-working">
        <header>
          <h2 id="retention-health-title-working" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#retention-health-step-working">Cleanup is working</a></h2>
          <p class="psb-user-flow__description">
            The text under the title gives the retention period, how often cleanup runs and when the next one is due.
            The newest row is the latest cleanup: <strong>Completed</strong> means it finished.
          </p>
        </header>
        <RetentionPreview.screen scene={@ordinary} show_deletion={false} />
      </section>

      <section id="retention-health-step-failed" class="psb-user-flow__step" aria-labelledby="retention-health-title-failed">
        <header>
          <h2 id="retention-health-title-failed" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#retention-health-step-failed">A cleanup failed</a></h2>
          <p class="psb-user-flow__description">
            A failed row says why. Rows already deleted stay deleted, and the next cleanup continues where it stopped.
            An administrator can start one now. If cleanups keep failing, ask your developers to check the app logs.
          </p>
        </header>
        <RetentionPreview.screen scene={@failed} />
      </section>

      <section id="retention-health-step-off" class="psb-user-flow__step" aria-labelledby="retention-health-title-off">
        <header>
          <h2 id="retention-health-title-off" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#retention-health-step-off">Cleanup is off</a></h2>
          <p class="psb-user-flow__description">
            Nothing is deleted until your developers turn cleanup on, so the page offers no way to start one.
          </p>
        </header>
        <RetentionPreview.screen scene={@off} show_deletion={false} />
      </section>
    </div>
    """
  end
end
