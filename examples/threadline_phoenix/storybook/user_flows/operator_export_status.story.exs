defmodule ThreadlinePhoenixWeb.Storybook.UserFlows.OperatorExportStatusStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.ExportStatusLive.Components
  alias Threadline.OperatorSurface.UI

  def doc do
    "Your support lead asked what changed when Acme ticket #4521 was closed. Download the Timeline export so you can share it with them."
  end

  def render(assigns) do
    history = Fixtures.operations_exports(:many)

    jobs = Enum.flat_map(history.job_groups, & &1.jobs)
    ready = Enum.find(jobs, &(&1.status == "completed"))
    failed = Enum.find(jobs, &(&1.status == "failed"))

    successful_groups =
      history.job_groups
      |> Enum.map(fn group ->
        %{group | jobs: Enum.reject(group.jobs, &(&1.id == failed.id))}
      end)
      |> Enum.reject(&(&1.jobs == []))

    matching_group = Enum.find(successful_groups, &(ready in &1.jobs))

    assigns =
      assign(assigns,
        history: %{history | job_groups: successful_groups},
        search_results: %{history | job_groups: [%{matching_group | jobs: [ready]}]},
        failed: failed
      )

    ~H"""
    <div class="psb-user-flow" aria-label="Download an investigation export">
      <nav aria-label="Export download steps">
        <ol class="psb-user-flow__steps">
          <li><a href="#export-flow-step-open">Open Exports</a></li>
          <li><a href="#export-flow-step-review">Find and download the export for ticket #4521</a></li>
        </ol>
      </nav>

      <section id="export-flow-step-open" class="psb-user-flow__step" aria-labelledby="export-flow-step-open-title">
        <header>
          <h2 id="export-flow-step-open-title" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#export-flow-step-open">Open Exports</a></h2>
          <p class="psb-user-flow__description">
            After you request the file from Timeline using <strong>Search tools</strong> and <strong>Export changes</strong>,
            Threadline opens <strong>Exports</strong>. This is where you can check whether the file is ready.
          </p>
        </header>
        <.exports_screen id="export-flow-open" history={@history} />
      </section>

      <section id="export-flow-step-review" class="psb-user-flow__step" aria-labelledby="export-flow-step-review-title">
        <header id="export-flow-step-action">
          <h2 id="export-flow-step-review-title" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#export-flow-step-review">Find and download the export for ticket #4521</a></h2>
          <p class="psb-user-flow__description">
            Enter <strong>4521</strong> in <strong>Search recent exports</strong>. Under <strong>Ready to download</strong>,
            select <strong>Download export</strong> to save the CSV for your support lead.
          </p>
        </header>
        <.exports_screen id="export-flow-review" history={@search_results} preview_search="4521" />
      </section>

      <section id="export-flow-step-retry" class="psb-user-flow__step" aria-labelledby="export-flow-step-retry-title">
        <header>
          <h2 id="export-flow-step-retry-title" class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#export-flow-step-retry">If the export fails</a></h2>
          <p class="psb-user-flow__description">
            The server ran out of space while saving the CSV, so the export stopped. Your admin has freed up space.
            Open the failed export under <strong>Needs attention</strong> and select <strong>View in Timeline</strong>.
            This restores the original filters. In <strong>Search tools</strong>, choose <strong>Export changes</strong>
            to request a new file.
          </p>
        </header>
        <.export_detail_screen id="export-flow-retry" job={@failed} base_path={@history.base_path} />
      </section>
    </div>
    """
  end

  defp exports_screen(assigns) do
    assigns = assign_new(assigns, :preview_search, fn -> nil end)

    ~H"""
    <.operator_screen current={:exports} exports_enabled evidence_enabled policy_enabled id_prefix={@id} script>
      <UI.Page.page_header title="Exports">
        <:lede>Download the files you requested from Timeline.</:lede>
      </UI.Page.page_header>
      <Components.job_history
        id={"#{@id}-history"}
        job_groups={@history.job_groups}
        base_path={@history.base_path}
        preview_search={@preview_search}
        static_preview
      />
    </.operator_screen>
    """
  end

  defp export_detail_screen(assigns) do
    ~H"""
    <.operator_screen current={:exports} exports_enabled evidence_enabled policy_enabled id_prefix={@id} script>
      <Components.job_detail
        id={"#{@id}-job"}
        job={@job}
        base_path={@base_path}
        back_href="#export-flow-step-review"
        static_preview
      />
    </.operator_screen>
    """
  end
end
