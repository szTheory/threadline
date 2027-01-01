defmodule ThreadlinePhoenixWeb.Storybook.Sections.Exports.ErrorStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.ExportStatusLive.Components

  def doc do
    "The export history couldn’t load."
  end

  def source_doc do
    """
    Export history error

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_exports(:error)`;
    source: `route.exports`, `job.operator-export-status`, and `source-exports-6`.
    Mounted owners: `proof-exports-1` and `proof-exports-2`.

    This deterministic scene renders the same production `Components.history_error/1`
    used by the mounted route, for a failed read and for a session with no
    identifiable user (`actor_unavailable`). Its retry button is inert here. It is not a saved
    failed job, query result, or host authorization decision. The seeded failed-job
    record remains with its separate mounted proof owner.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_exports(:error))

    ~H"""
    <div class="psb-user-flow psb-section-states">
      <section id="could_not_load" class="psb-user-flow__step">
        <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#could_not_load">The history can't be loaded</a></h2>
        <.threadline_preview theme_mode="storybook" inset>
          <Components.history_error :if={@scene.scene == :error} static_preview={true} />
        </.threadline_preview>
      </section>
      <section id="actor_unavailable" class="psb-user-flow__step">
        <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#actor_unavailable">No identifiable user</a></h2>
        <.threadline_preview theme_mode="storybook" inset>
          <Components.history_error :if={@scene.scene == :error} actor_unavailable static_preview={true} />
        </.threadline_preview>
      </section>
    </div>
    """
  end
end
