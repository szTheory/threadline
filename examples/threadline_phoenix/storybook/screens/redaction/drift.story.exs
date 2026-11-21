defmodule ThreadlinePhoenixWeb.Storybook.Screens.Redaction.DriftStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.PolicyRedactionLive

  def doc do
    """
    Redaction drift: configured policy without a deployed trigger

    Canonical route and job: `route.redaction` and
    `job.operator-redaction-inspection`. Fixture: `redaction_inspection(:drift)`.
    Mounted proof owners: `proof-redaction-1` and `proof-redaction-2`.

    The deterministic configured table has no deployed trigger, so the production
    presentation reports drift and retains the zero-count explanation for matching
    rows. This static Storybook story does not establish authorization, query host
    data, refresh an inspection, or represent current deployed database state.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :fixture, Fixtures.redaction_inspection(:drift))

    ~H"""
    <.threadline_preview theme_mode="storybook" surface="transparent">
      <PolicyRedactionLive.inspection
        report={@fixture.report}
        schema={@fixture.schema}
        available_schemas={@fixture.available_schemas}
        form_error={@fixture.form_error}
        inspected_at={@fixture.inspected_at}
        base_path={@fixture.base_path}
        coverage_enabled={@fixture.coverage_enabled}
        evidence_enabled={@fixture.evidence_enabled}
        open_policy_details={true}
        static_preview={true}
      />
    </.threadline_preview>
    """
  end
end
