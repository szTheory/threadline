defmodule ThreadlinePhoenixWeb.Storybook.Groups.AppShellStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Coverage.Snapshot
  alias Threadline.OperatorSurface.UI

  def doc,
    do: "The Threadline top bar and navigation for admin and organization-scoped support access."

  def render(assigns) do
    ~H"""
    <div class="psb-user-flow">
      <section id="full-access" class="psb-user-flow__step">
        <h2 class="psb-user-flow__step-title">Full access</h2>
        <.operator_screen
          current={:exports}
          id_prefix="shell-full"
          display_preferences
          coverage_enabled
          policy_enabled
          evidence_enabled
          exports_enabled
          coverage={coverage_snapshot()}
        >
          <UI.Page.page_header title="Exports" />
        </.operator_screen>
      </section>
      <section id="support-access" class="psb-user-flow__step">
        <h2 class="psb-user-flow__step-title">Read-only support access</h2>
        <p class="psb-user-flow__description">
          Read-only access to audit history for the support person’s organization. Admin-only areas
          are hidden because this account cannot open them.
        </p>
        <.operator_screen current={:timeline} id_prefix="shell-scoped" scoped>
          <UI.Page.page_header title="Timeline" />
        </.operator_screen>
      </section>
    </div>
    """
  end

  defp coverage_snapshot do
    Snapshot.from_coverage(
      [{:covered, "memberships"}, {:covered, "tickets"}, {:covered, "users"}],
      last_checked_at: ~U[2026-05-27 12:00:00Z]
    )
  end
end
