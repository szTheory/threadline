defmodule ThreadlinePhoenixWeb.Storybook.Sections.ExportJobHistoryStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.ExportStatusLive.Components
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc, do: "Find a recent export and check whether it is ready to download."

  def source_doc do
    """
    For `route.exports` and `job.operator-export-status`, the Exports screen (source-exports-6) renders `ExportStatusLive.Components.job_history/1` for authorized admins.
    The ready, preparing and failed, unavailable, empty, loading and long-value examples use
    `Fixtures.operations_exports/1`. The mounted page reads the jobs before it first draws, so it does
    not show the loading text today. The load errors are in the Export history states stories.
    A completed job can have an unavailable file. Navigation and download links are inert in these
    static examples, which do not query the database or authorize access. The mounted flow is covered by proof-exports-1 and proof-exports-2.
    """
  end

  def render(assigns) do
    examples = [
      {"ready", "Export ready to download", Fixtures.operations_exports(:ordinary)},
      {"failed", "Preparing and failed exports",
       filter_jobs(Fixtures.operations_exports(:many), ~w(running failed))},
      {"unavailable", "Completed export with no available file",
       Fixtures.operations_exports(:partial)},
      {"no_exports", "No exports yet", Fixtures.operations_exports(:empty)},
      {"loading", "Loading the history", Fixtures.operations_exports(:loading)},
      {"long_values", "A long request or job ID", Fixtures.operations_exports(:long_text)}
    ]

    assigns = assign(assigns, :examples, examples)

    ~H"""
    <Threadline.OperatorSurface.Script.js />
    <div class="psb-user-flow psb-section-states">
      <section :for={{id, title, fixture} <- @examples} id={id} class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href={"##{id}"}>{title}</a></h2>
        </header>
        <.threadline_preview theme_mode="storybook" inset>
          <%= case fixture.scene do %>
            <% :empty -> %>
              <Components.history_empty base_path={fixture.base_path} static_preview />
            <% :loading -> %>
              <Components.history_loading />
            <% _jobs -> %>
              <Components.job_history
                id={"export-job-history-#{id}"}
                job_groups={fixture.job_groups}
                base_path={fixture.base_path}
                static_preview
              />
          <% end %>
        </.threadline_preview>
      </section>
    </div>
    """
  end

  defp filter_jobs(fixture, statuses) do
    groups =
      fixture.job_groups
      |> Enum.map(fn group ->
        %{group | jobs: Enum.filter(group.jobs, &(&1.status in statuses))}
      end)
      |> Enum.reject(&(&1.jobs == []))

    %{fixture | job_groups: groups}
  end
end
