defmodule ThreadlinePhoenixWeb.Storybook.UserFlows.OperatorExportStatusStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.ExportStatusLive.Components
  alias Threadline.OperatorSurface.UI

  def doc do
    "Find a ticket closure export. Download the file or reopen the original Timeline search."
  end

  def render(assigns) do
    assigns =
      assigns
      |> assign(:history, Fixtures.operations_exports(:many))
      |> assign(:ready, Fixtures.operations_exports(:ordinary))

    ~H"""
    <div class="psb-user-flow" aria-label="Review export status">
      <nav aria-label="Export status steps">
        <ol class="psb-user-flow__steps">
          <li><a href="#export-flow-step-review">Review recent jobs</a></li>
          <li><a href="#export-flow-step-action">Choose a next action</a></li>
        </ol>
      </nav>

      <section id="export-flow-step-review" class="psb-user-flow__step" aria-labelledby="export-flow-step-review-title">
        <header>
          <h2 id="export-flow-step-review-title" class="psb-user-flow__step-title">Review recent jobs</h2>
          <p class="psb-user-flow__description">
            The route shows up to five recent jobs, newest first, grouped by whether their output is ready.
          </p>
        </header>

        <.operator_screen current={:exports} exports_enabled={true} evidence_enabled={true} policy_enabled={true} id_prefix="export-flow-review">
          <UI.Page.page_header title="Exports">
            <:lede>
              Download completed Timeline packets, or reopen the source search when an export needs another pass.
            </:lede>
          </UI.Page.page_header>
          <Components.job_history
            id="export-flow-history"
            job_groups={@history.job_groups}
            base_path={@history.base_path}
            static_preview={true}
          />
        </.operator_screen>
      </section>

      <section id="export-flow-step-action" class="psb-user-flow__step" aria-labelledby="export-flow-step-action-title">
        <header>
          <h2 id="export-flow-step-action-title" class="psb-user-flow__step-title">Choose a next action</h2>
          <p class="psb-user-flow__description">
            Completed describes the job. Download export is available only while its output is ready; Reopen source search
            returns to the committed Timeline filters.
          </p>
        </header>

        <.threadline_preview theme_mode="storybook" inset>
          <Components.job_history
            id="export-flow-ready-job"
            job_groups={@ready.job_groups}
            base_path={@ready.base_path}
            static_preview={true}
          />
        </.threadline_preview>
      </section>

      <p class="psb-user-flow__description">The preview uses fixture data with inactive download and navigation controls. See <a class="psb-example-anchor" href="/dev/storybook/sections/export_job_history">Export job history</a>.</p>
    </div>
    """
  end
end
