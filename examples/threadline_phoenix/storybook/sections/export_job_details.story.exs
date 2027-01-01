defmodule ThreadlinePhoenixWeb.Storybook.Sections.ExportJobDetailsStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias Threadline.OperatorSurface.Live.ExportStatusLive.Components
  alias Threadline.OperatorSurface.Script
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "Check one export: whether you can download it, and what to do when you can't."
  end

  def source_doc do
    """
    Job: `job.operator-export-status`. Route: `route.exports`, with `?job=` naming
    one export.

    The previews render `ExportStatusLive.Components.job_detail/1`, and
    `job_unavailable/1` for a link that matches none of your exports.

    Fixtures: `Fixtures.operations_exports/1` with `:ordinary`, `:many`,
    `:partial` and `:long_text`, and `operations_exports_with_expired_file/0`.

    Static previews: they do not check permissions or read the database, and
    links and downloads do nothing.
    """
  end

  def render(assigns) do
    states = [
      {"ready", "Ready to download", job(Fixtures.operations_exports(:ordinary), "completed")},
      {"preparing", "Still preparing", job(Fixtures.operations_exports(:many), "running")},
      {"failed", "The export failed", job(Fixtures.operations_exports(:many), "failed")},
      {"file_unavailable", "The file is unavailable",
       job(Fixtures.operations_exports(:partial), "completed")},
      {"expired", "The export expired",
       job(Fixtures.operations_exports_with_expired_file(), "completed")},
      {"unavailable", "The link matches no export", nil},
      {"long_values", "A long request or job ID",
       job(Fixtures.operations_exports(:long_text), "failed")}
    ]

    assigns = assign(assigns, :states, states)

    ~H"""
    <div class="psb-user-flow psb-section-states">
      <section :for={{id, title, job} <- @states} id={id} class="psb-user-flow__step">
        <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href={"#" <> id}>{title}</a></h2>
        <.threadline_preview theme_mode="storybook" inset>
          <Script.js />
          <%= if job do %>
            <Components.job_detail id={"export-detail-" <> id} job={job} base_path="/audit" static_preview />
          <% else %>
            <Components.job_unavailable base_path="/audit" static_preview />
          <% end %>
        </.threadline_preview>
      </section>
    </div>
    """
  end

  defp job(fixture, status) do
    fixture.job_groups
    |> Enum.flat_map(& &1.jobs)
    |> Enum.find(&(&1.status == status))
  end
end
