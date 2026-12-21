defmodule ThreadlinePhoenixWeb.Storybook.UserFlows.RetentionRetryCleanupStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "Finish what a failed cleanup left behind by running it again."
  end

  def source_doc do
    """
    Job: `job.operator-retention-operations`.

    Route: `route.retention` at `/audit/policy/retention` and the Start a
    cleanup screen at `/audit/policy/retention/new`.

    Scenes: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention/1` with
    `:many` and `:ordinary`, and `Fixtures.operations_retention_after_retry/0`,
    rendered by the shared production Audit cleanup screens. The fixture
    retention period is 30 days.

    This is a static presentation. It does not estimate, confirm or delete
    anything. The confirmation dialog is not shown here because it only exists in
    the mounted route. A completed cleanup does not show which records it deleted.
    """
  end

  def render(assigns) do
    assigns =
      assign(assigns,
        failed: Fixtures.operations_retention(:many),
        estimated: Fixtures.operations_retention(:ordinary),
        finished: Fixtures.operations_retention_after_retry()
      )

    ~H"""
    <div class="psb-user-flow" data-storybook-guide>
      <nav aria-label="Retry walkthrough">
        <ol class="psb-user-flow__steps">
          <li><a href="#retention-retry-step-failed">Find the failed cleanup</a></li>
          <li><a href="#retention-retry-step-estimate">Estimate what's left</a></li>
          <li><a href="#retention-retry-step-finished">Run it again</a></li>
        </ol>
      </nav>

      <section id="retention-retry-step-failed" class="psb-user-flow__step" aria-labelledby="retention-retry-title-failed">
        <header>
          <h2 id="retention-retry-title-failed" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#retention-retry-step-failed">Find the failed cleanup</a></h2>
          <p class="psb-user-flow__description">
            The failed row says it stopped early and how many audit changes it deleted before it stopped.
            Those changes are already gone. Its <strong>Run cleanup again</strong> action opens Start a cleanup
            for what is still eligible.
          </p>
        </header>
        <RetentionPreview.screen scene={@failed} />
      </section>

      <section id="retention-retry-step-estimate" class="psb-user-flow__step" aria-labelledby="retention-retry-title-estimate">
        <header>
          <h2 id="retention-retry-title-estimate" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#retention-retry-step-estimate">Estimate what's left</a></h2>
          <p class="psb-user-flow__description">
            The failed run already deleted 4,200 changes. The estimate counts only what is still eligible,
            so it covers what the failure left behind.
          </p>
        </header>
        <RetentionPreview.start_screen scene={@estimated} />
      </section>

      <section id="retention-retry-step-finished" class="psb-user-flow__step" aria-labelledby="retention-retry-title-finished">
        <header>
          <h2 id="retention-retry-title-finished" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#retention-retry-step-finished">Run it again</a></h2>
          <p class="psb-user-flow__description">
            The retry is a new cleanup row. The failed row stays in the history, and the retry's row shows
            <strong>Completed</strong> and the 14 changes it deleted. Together the two runs deleted the backlog.
          </p>
        </header>
        <RetentionPreview.screen scene={@finished} />
      </section>
    </div>
    """
  end
end
