defmodule ThreadlinePhoenixWeb.Storybook.Sections.CleanupHistoryStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias Threadline.OperatorSurface.Live.RetentionHistoryLive.Components
  alias Threadline.OperatorSurface.Script
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc, do: "Check which cleanups finished and see what was recorded when a cleanup failed."

  def render(assigns) do
    examples = [
      {"completed", "A cleanup finished", Fixtures.operations_retention(:ordinary)},
      {"mixed", "A cleanup failed among completed cleanups", Fixtures.operations_retention(:many)}
    ]

    assigns = assign(assigns, :examples, examples)

    ~H"""
    <div class="psb-user-flow psb-section-states">
      <section :for={{id, heading, fixture} <- @examples} id={id} class="psb-user-flow__step">
        <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href={"#" <> id}>{heading}</a></h2>
        <.threadline_preview theme_mode="storybook" inset>
          <Script.js />
          <Components.run_history
            runs={fixture.runs}
            runs_count={fixture.runs_count}
            default_limit={fixture.default_limit}
            streamed={false}
            table_id={"cleanup-history-" <> id}
          />
        </.threadline_preview>
      </section>
    </div>
    """
  end
end
