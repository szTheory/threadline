defmodule ThreadlinePhoenixWeb.Storybook.Sections.Exports.EmptyStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.ExportStatusLive.Components

  def doc do
    "The operator hasn’t requested an export yet."
  end

  def source_doc do
    """
    Empty Export history

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_exports(:empty)`;
    source: `route.exports`, `job.operator-export-status`, and `source-exports-6`.
    Mounted owners: `proof-exports-1` and `proof-exports-2`.

    The deterministic fixture has no jobs and uses the production empty-state
    renderer. This static example does not read host data or establish permissions,
    persistence, refresh, or download behavior.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_exports(:empty))

    ~H"""
    <.threadline_preview theme_mode="storybook" inset>
      <Components.history_empty :if={@scene.jobs_count == 0} base_path={@scene.base_path} static_preview />
    </.threadline_preview>
    """
  end
end
