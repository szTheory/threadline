defmodule ThreadlinePhoenixWeb.Storybook.UserFlows.RetentionSetupStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "Check whether audit cleanup is on, how much history it keeps, and how often it runs."
  end

  def source_doc do
    """
    Job: `job.operator-retention-operations`.

    Route: `route.retention` at `/audit/policy/retention`.

    Scenes: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention_with_cleanup_mode/2`
    with `:scheduled`, `:manual_only` and `:off`, rendered by the shared production
    Audit cleanup screen. The fixture retention period is 30 days.

    This is a static presentation. The page reads the retention settings and
    whether the scheduled cleanup job is running. It does not change either; the
    host changes them in its application configuration.
    """
  end

  def render(assigns) do
    assigns =
      assign(assigns,
        scheduled: Fixtures.operations_retention_with_cleanup_mode(:ordinary, :scheduled),
        manual: Fixtures.operations_retention_with_cleanup_mode(:empty, :manual_only),
        off: Fixtures.operations_retention_with_cleanup_mode(:empty, :off)
      )

    ~H"""
    <div class="psb-user-flow" data-storybook-guide>
      <nav aria-label="Cleanup setup walkthrough">
        <ol class="psb-user-flow__steps">
          <li><a href="#retention-setup-step-scheduled">Cleanup runs on a schedule</a></li>
          <li><a href="#retention-setup-step-manual">No scheduled cleanup</a></li>
          <li><a href="#retention-setup-step-off">Cleanup is off</a></li>
        </ol>
      </nav>

      <section id="retention-setup-step-scheduled" class="psb-user-flow__step" aria-labelledby="retention-setup-title-scheduled">
        <header>
          <h2 id="retention-setup-title-scheduled" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#retention-setup-step-scheduled">Cleanup runs on a schedule</a></h2>
          <p class="psb-user-flow__description">
            The line under the title gives the retention period and how often cleanup runs.
          </p>
        </header>
        <RetentionPreview.screen scene={@scheduled} show_deletion={false} />
      </section>

      <section id="retention-setup-step-manual" class="psb-user-flow__step" aria-labelledby="retention-setup-title-manual">
        <header>
          <h2 id="retention-setup-title-manual" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#retention-setup-step-manual">No scheduled cleanup</a></h2>
          <p class="psb-user-flow__description">
            Without a schedule, history is deleted only when an administrator starts a cleanup.
          </p>
        </header>
        <RetentionPreview.screen scene={@manual} show_deletion={false} />
      </section>

      <section id="retention-setup-step-off" class="psb-user-flow__step" aria-labelledby="retention-setup-title-off">
        <header>
          <h2 id="retention-setup-title-off" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#retention-setup-step-off">Cleanup is off</a></h2>
          <p class="psb-user-flow__description">
            Nothing is deleted until your developers turn cleanup on.
          </p>
        </header>
        <RetentionPreview.screen scene={@off} show_deletion={false} />
      </section>
    </div>
    """
  end
end
