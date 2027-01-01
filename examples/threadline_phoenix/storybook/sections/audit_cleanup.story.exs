defmodule ThreadlinePhoenixWeb.Storybook.Sections.AuditCleanupStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias Threadline.OperatorSurface.Components.Icon
  alias Threadline.OperatorSurface.Live.RetentionHistoryLive.Components
  alias Threadline.OperatorSurface.Script
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "See what the Audit cleanup page shows for each way cleanup can be set up, and when it can't be read."
  end

  def source_doc do
    """
    Job: `job.operator-retention-operations`. Route: `route.retention`.

    The previews render `RetentionHistoryLive.Components.retention_page/1`, the
    page below the app header. The Audit cleanup screen stories show the same
    situations inside the app.

    Fixtures: `Fixtures.operations_retention/1` with `:many`, `:ordinary`,
    `:empty`, `:loading`, `:error` and `:long_text`,
    `operations_retention_with_cleanup_mode/2` and
    `operations_retention_with_saved_results/2`.

    Static previews: they do not check permissions or read the database, and
    their buttons do nothing.
    """
  end

  def render(assigns) do
    states = [
      state("scheduled", "Cleanup runs on a schedule", Fixtures.operations_retention(:many)),
      state(
        "stopped",
        "The cleanup job isn't running",
        Fixtures.operations_retention_with_cleanup_mode(:ordinary, :stopped)
      ),
      state(
        "off",
        "Cleanup is off",
        Fixtures.operations_retention_with_cleanup_mode(:ordinary, :off)
      ),
      state(
        "with_results",
        "Your app has saved results",
        Fixtures.operations_retention_with_saved_results(:ordinary)
      ),
      state("no_cleanups", "No cleanup has run", Fixtures.operations_retention(:empty)),
      state("loading", "Loading the history", Fixtures.operations_retention(:loading)),
      state(
        "history_failed",
        "The history can't be loaded",
        Fixtures.operations_retention(:error)
      ),
      state(
        "results_failed",
        "Saved results can't be loaded",
        Fixtures.operations_retention_with_saved_results(:ordinary, :error)
      ),
      state(
        "long_values",
        "A long ID and a large count",
        Fixtures.operations_retention(:long_text)
      )
    ]

    assigns = assign(assigns, :states, states)

    ~H"""
    <div class="psb-user-flow psb-section-states">
      <section :for={state <- @states} id={state.id} class="psb-user-flow__step">
        <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href={"#" <> state.id}>{state.title}</a></h2>
        <.threadline_preview theme_mode="storybook" inset>
          <Script.js />
          <%= case state.page.mode do %>
            <% :scheduled -> %>
              <Components.retention_page cleanup_mode={:scheduled} {state.page.assigns}>
                <:refresh_action><.refresh_button /></:refresh_action>
              </Components.retention_page>
            <% :stopped -> %>
              <Components.retention_page cleanup_mode={:stopped} {state.page.assigns}>
                <:refresh_action><.refresh_button /></:refresh_action>
              </Components.retention_page>
            <% :off -> %>
              <Components.retention_page cleanup_mode={:off} {state.page.assigns}>
                <:refresh_action><.refresh_button /></:refresh_action>
              </Components.retention_page>
          <% end %>
        </.threadline_preview>
      </section>
    </div>
    """
  end

  defp refresh_button(assigns) do
    ~H"""
    <button type="button" class="tl-button tl-button--secondary">
      <Icon.icon name={:refresh} class="tl-button__icon" />
      Refresh cleanup history
    </button>
    """
  end

  # The page's assigns for a scene, as the mounted page derives them. Row ids are
  # rebuilt per state so the same cleanup can appear in more than one.
  defp state(id, title, scene) do
    table_id = "audit-cleanup-" <> id

    %{
      id: id,
      title: title,
      page: %{
        mode: scene.cleanup_mode,
        assigns: %{
          runs_state: runs_state(scene),
          runs: Enum.map(scene.runs, fn {_, run} -> {table_id <> "-" <> run.id, run} end),
          runs_count: scene.runs_count,
          default_limit: scene.default_limit,
          streamed: false,
          table_id: table_id,
          retention_actions: scene.retention_actions,
          show_deletion: scene.cleanup_mode not in [:off, :stopped],
          start_path: "/audit/policy/retention/new",
          window_label: scene.window_label,
          interval_label: scene.interval_label,
          next_run_label: scene.next_run_label,
          latest_failure_id: scene.latest_failure_id,
          saved_results: scene.saved_results,
          static_preview: true
        }
      }
    }
  end

  defp runs_state(%{scene: scene}) when scene in [:loading, :error], do: scene
  defp runs_state(%{runs: []}), do: :empty
  defp runs_state(_scene), do: :loaded
end
