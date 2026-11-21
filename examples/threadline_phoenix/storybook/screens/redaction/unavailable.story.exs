defmodule ThreadlinePhoenixWeb.Storybook.Screens.Redaction.UnavailableStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.PolicyRedactionLive

  def doc do
    """
    Redaction inspection unavailable

    Canonical route and job: `route.redaction` and
    `job.operator-redaction-inspection`. Fixture: `redaction_inspection(:unavailable)`.
    Mounted proof owners: `proof-redaction-1` and `proof-redaction-2`.

    This deterministic unavailable result renders the production alert and retry
    guidance without inventing a database diagnostic or a matched conclusion.
    The static story does not query host data, submit the refresh control, or
    establish the authorization of a live inspection.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :fixture, Fixtures.redaction_inspection(:unavailable))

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
