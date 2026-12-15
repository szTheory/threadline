defmodule ThreadlinePhoenixWeb.Storybook.UserFlows.RetentionStartCleanupStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "Start an audit cleanup yourself instead of waiting for the schedule."
  end

  def source_doc do
    """
    Job: `job.operator-retention-operations`.

    Routes: `route.retention` at `/audit/policy/retention` and the Start a
    cleanup screen at `/audit/policy/retention/new`.

    Scenes: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention/1` with
    `:many`, `:ordinary` and `:partial`, rendered by the shared production Audit
    cleanup screens. Mounted proof owns the confirmation dialog and the
    server-side checks.

    This is a static presentation. It does not estimate, confirm or delete
    anything. The confirmation dialog is not shown here because it only exists in
    the mounted route.
    """
  end

  def render(assigns) do
    assigns =
      assign(assigns,
        history: Fixtures.operations_retention(:many),
        idle: Fixtures.operations_retention(:many),
        estimated: Fixtures.operations_retention(:ordinary),
        queued: Fixtures.operations_retention(:partial)
      )

    ~H"""
    <div class="psb-user-flow" data-storybook-guide>
      <nav aria-label="Start a cleanup walkthrough">
        <ol class="psb-user-flow__steps">
          <li><a href="#retention-start-step-open">Open Start a cleanup</a></li>
          <li><a href="#retention-start-step-estimate">Estimate the deletion</a></li>
          <li><a href="#retention-start-step-review">Review and confirm</a></li>
          <li><a href="#retention-start-step-follow">Follow the cleanup</a></li>
        </ol>
      </nav>

      <section id="retention-start-step-open" class="psb-user-flow__step" aria-labelledby="retention-start-title-open">
        <header>
          <h2 id="retention-start-title-open" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#retention-start-step-open">Open Start a cleanup</a></h2>
          <p class="psb-user-flow__description">
            <strong>Start a cleanup</strong> is always at the top of Audit cleanup, unless cleanup is off.
            After a failed cleanup, <strong>Run cleanup again</strong> leads to the same screen.
          </p>
        </header>
        <RetentionPreview.screen scene={@history} />
      </section>

      <section id="retention-start-step-estimate" class="psb-user-flow__step" aria-labelledby="retention-start-title-estimate">
        <header>
          <h2 id="retention-start-title-estimate" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#retention-start-step-estimate">Estimate the deletion</a></h2>
          <p class="psb-user-flow__description">
            <strong>Estimate deletions</strong> shows what a cleanup would remove. Nothing is deleted yet.
          </p>
        </header>
        <RetentionPreview.start_screen scene={@idle} />
      </section>

      <section id="retention-start-step-review" class="psb-user-flow__step" aria-labelledby="retention-start-title-review">
        <header>
          <h2 id="retention-start-title-review" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#retention-start-step-review">Review and confirm</a></h2>
          <p class="psb-user-flow__description">
            <strong>Review and confirm</strong> asks you to type the policy name. Deletion is permanent and applies to all tenants.
          </p>
        </header>
        <RetentionPreview.start_screen scene={@estimated} />
      </section>

      <section id="retention-start-step-follow" class="psb-user-flow__step" aria-labelledby="retention-start-title-follow">
        <header>
          <h2 id="retention-start-title-follow" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#retention-start-step-follow">Follow the cleanup</a></h2>
          <p class="psb-user-flow__description">
            Confirming returns you to Audit cleanup, where the new cleanup appears under <strong>Recent cleanups</strong> and updates as it runs.
          </p>
        </header>
        <RetentionPreview.screen scene={@queued} />
      </section>
    </div>
    """
  end
end
