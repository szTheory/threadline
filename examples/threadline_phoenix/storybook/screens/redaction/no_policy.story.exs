defmodule ThreadlinePhoenixWeb.Storybook.Screens.Redaction.NoPolicyStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.PolicyRedactionLive

  def doc do
    """
    No configured redaction policy

    Canonical route and job: `route.redaction` and
    `job.operator-redaction-inspection`. Fixture: `redaction_inspection(:no_policy)`.
    Mounted proof owners: `proof-redaction-1` and `proof-redaction-2`.

    The deterministic fixture has no configured policy to compare. The production
    presentation keeps that outcome separate from configured sections with zero
    matching rows. This static Storybook story does not establish authorization,
    query host data, refresh an inspection, or represent current database state.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :fixture, Fixtures.redaction_inspection(:no_policy))

    ~H"""
    <.threadline_preview theme_mode="storybook" surface="theme">
      <PolicyRedactionLive.inspection
        report={@fixture.report}
        schema={@fixture.schema}
        available_schemas={@fixture.available_schemas}
        form_error={@fixture.form_error}
        inspected_at={@fixture.inspected_at}
        base_path={@fixture.base_path}
        coverage_enabled={@fixture.coverage_enabled}
        evidence_enabled={@fixture.evidence_enabled}
        static_preview={true}
      />
    </.threadline_preview>
    """
  end
end
