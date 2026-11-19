defmodule ThreadlinePhoenixWeb.Storybook.Screens.Exports.ZeroStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.UI

  def doc do
    """
    Zero-job Export history

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_exports(:zero)`;
    source: `route.exports`, `job.operator-export-status`, and `source-exports-6`.
    Mounted owners: `proof-exports-1` and `proof-exports-2`.

    This is the separate zero-count review route, rendered with the production empty
    state. It does not read host data or establish permissions, persistence, refresh,
    or download behavior.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_exports(:zero))

    ~H"""
    <.threadline_preview theme="dark">
      <UI.Data.empty_state :if={@scene.jobs_count == 0}>
        <:title>No export jobs</:title>
        Start an export from Timeline to see its status here.
      </UI.Data.empty_state>
    </.threadline_preview>
    """
  end
end
