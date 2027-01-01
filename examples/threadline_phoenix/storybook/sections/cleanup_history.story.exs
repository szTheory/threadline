defmodule ThreadlinePhoenixWeb.Storybook.Sections.CleanupHistoryStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias Threadline.OperatorSurface.Live.RetentionHistoryLive.Components
  alias Threadline.OperatorSurface.Script
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc, do: "Check which cleanups finished and see what was recorded when a cleanup failed."

  def source_doc do
    """
    Job: `job.operator-retention-operations`. Route: `route.retention`.

    The previews render `RetentionHistoryLive.Components.run_history/1`, the list
    under Recent cleanups. Only the newest cleanup, when it failed, says what to do
    next.

    Fixtures: `Fixtures.operations_retention/1` with `:ordinary`, `:partial`,
    `:many` and `:long_text`, `operations_retention_with_running_cleanup/0`,
    `operations_retention_with_failure/1` and `operations_retention_at_the_limit/0`.

    Static previews: they do not read the database, and Run cleanup again does
    nothing.
    """
  end

  def render(assigns) do
    states = [
      {"completed", "A cleanup finished", Fixtures.operations_retention(:ordinary)},
      {"queued", "A cleanup is waiting to start", Fixtures.operations_retention(:partial)},
      {"running", "A cleanup is deleting", Fixtures.operations_retention_with_running_cleanup()},
      {"mixed", "Failed while deleting", Fixtures.operations_retention(:many)},
      {"invalid_policy", "Failed on invalid settings",
       Fixtures.operations_retention_with_failure("invalid_policy")},
      {"disabled", "Failed because cleanup was off",
       Fixtures.operations_retention_with_failure("disabled")},
      {"abandoned", "Interrupted before it finished",
       Fixtures.operations_retention_with_failure("Abandoned")},
      {"capped", "Only the latest cleanups are listed",
       Fixtures.operations_retention_at_the_limit()},
      {"long_id", "A long account ID and a large count",
       Fixtures.operations_retention(:long_text)}
    ]

    assigns = assign(assigns, :states, states)

    ~H"""
    <div class="psb-user-flow psb-section-states">
      <section :for={{id, title, fixture} <- @states} id={id} class="psb-user-flow__step">
        <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href={"#" <> id}>{title}</a></h2>
        <.threadline_preview theme_mode="storybook" inset>
          <Script.js />
          <Components.run_history
            runs={fixture.runs}
            runs_count={fixture.runs_count}
            default_limit={fixture.default_limit}
            streamed={false}
            table_id={"cleanup-history-" <> id}
            latest_failure_id={fixture.latest_failure_id}
            next_run_label={fixture.next_run_label}
            show_deletion
            start_path="/audit/policy/retention/new"
            static_preview
          />
        </.threadline_preview>
      </section>
    </div>
    """
  end
end
