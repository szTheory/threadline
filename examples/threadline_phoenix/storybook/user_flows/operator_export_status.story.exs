defmodule ThreadlinePhoenixWeb.Storybook.UserFlows.OperatorExportStatusStory do
  use PhoenixStorybook.Story, :page

  def doc do
    """
    Review export status

    Job: `job.operator-export-status` — review the current operator's export jobs, refresh their
    status, download an eligible completed output, and return to the source search.

    Route: `route.exports` at `/audit/exports`. Host authentication requires an authenticated
    operator. In the example host, the separate Export capability is admin-only; adopters define
    their own `export_authorize_fn` policy. The person reading this page is the operator. A job's
    `ActorRef` identifies who created that job; it is not the operator using this page.

    The mounted route reads the current operator's jobs on mount. While the connected Export
    surface is enabled, it refreshes periodically (five seconds by default); **Refresh export
    history** requests a fresh read immediately. **Completed** records the job lifecycle;
    **Ready to hand off** and **Unavailable** describe whether the file can be downloaded now.
    A ready job offers **Download export** only while its output remains eligible. A completed
    job without an available file appears under **Unavailable** with **File unavailable** and no
    download action. It is not an empty history. If no jobs exist, the empty view explains how to
    start an export from Timeline and offers **Open timeline**. Failed jobs keep their row recovery
    guidance, and queued or running jobs keep their current status. Each row's **Reopen source
    search** action returns to the committed Timeline filters.

    ## Job history component

    - [Ready export variation](/dev/storybook/components/data/export_job_history#ready)
    - [Unavailable export variation](/dev/storybook/components/data/export_job_history#unavailable)

    ## Export route examples

    - [Ready job history](/dev/storybook/screens/exports/ordinary)
    - [Completed job without an output file](/dev/storybook/screens/exports/partial)
    - [Scoped session without background job history](/dev/storybook/screens/exports/scoped_unavailable)
    - [Export capability denied](/dev/storybook/screens/exports/denied)

    A scoped session cannot inspect background job history because an export job does not persist
    the host's scope. The operator can return to Timeline for the existing scope-aware CSV, JSON,
    or NDJSON downloads. This state is neither an empty history nor Export capability denial; the
    dedicated screen story reuses the production status fragment, while mounted tests prove the
    scope guard and absence of job reads.

    The component fixtures are `Fixtures.operations_exports(:ordinary)` and
    `Fixtures.operations_exports(:partial)`. The denial uses
    `Fixtures.operations_exports(:denied)` with `Unsupported.export_denied_descriptor/0` and the
    production `UnsupportedView.unsupported_view/1` renderer. Denied access has no job rows, is not
    an unavailable job group, and does not provide queue or download access. The canonical route,
    fixture, source and proof owners are recorded in `e2e/support/operator-journey-inventory.json`.
    Mounted Export tests prove the live route behavior; the links above are static examples.

    This page is documentation only. It does not perform navigation, authorization, database
    reads, refresh, downloads, focus management, or mutation. Its links are Storybook references,
    not product controls, and the preview does not establish a live route or successful download.
    """
  end

  def render(assigns) do
    ~H"""
    <div></div>
    """
  end
end
