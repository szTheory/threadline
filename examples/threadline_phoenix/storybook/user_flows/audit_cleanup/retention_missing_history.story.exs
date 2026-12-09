defmodule ThreadlinePhoenixWeb.Storybook.UserFlows.RetentionMissingHistoryStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "Find out why changes from a past date no longer show up."
  end

  def source_doc do
    """
    Job: `job.operator-retention-operations`.

    Route: `route.retention` at `/audit/policy/retention`.

    Scenes: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention/1` with
    `:ordinary` and `:many`, rendered by the shared production Audit cleanup
    screen. The fixture retention period is 30 days.

    This is a static presentation. The page shows the retention period and when
    each cleanup ran and how many rows it deleted. It does not list which records
    were deleted. Backups outside Threadline are not covered.
    """
  end

  def render(assigns) do
    assigns =
      assign(assigns,
        ordinary: Fixtures.operations_retention(:ordinary),
        many: Fixtures.operations_retention(:many)
      )

    ~H"""
    <div class="psb-user-flow" data-storybook-guide>
      <nav aria-label="Missing history walkthrough">
        <ol class="psb-user-flow__steps">
          <li><a href="#retention-missing-step-period">Check the retention period</a></li>
          <li><a href="#retention-missing-step-runs">See when history was deleted</a></li>
        </ol>
      </nav>

      <section id="retention-missing-step-period" class="psb-user-flow__step" aria-labelledby="retention-missing-title-period">
        <header>
          <h2 id="retention-missing-title-period" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#retention-missing-step-period">Check the retention period</a></h2>
          <p class="psb-user-flow__description">
            Cleanup deletes history older than the period under the title, and Timeline can't show it afterward.
            If cleanup is off or failing, older history may still be there.
          </p>
        </header>
        <RetentionPreview.screen scene={@ordinary} show_deletion={false} />
      </section>

      <section id="retention-missing-step-runs" class="psb-user-flow__step" aria-labelledby="retention-missing-title-runs">
        <header>
          <h2 id="retention-missing-title-runs" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#retention-missing-step-runs">See when history was deleted</a></h2>
          <p class="psb-user-flow__description">
            <strong>Started</strong> shows when each cleanup ran. The page doesn't list which records it deleted.
          </p>
        </header>
        <RetentionPreview.screen scene={@many} show_deletion={false} />
      </section>
    </div>
    """
  end
end
