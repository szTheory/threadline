defmodule ThreadlinePhoenixWeb.Storybook.Screens.Redaction.InvalidSchemaStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.PolicyRedactionLive

  def doc do
    """
    Invalid Redaction host schema

    Canonical route and job: `route.redaction` and
    `job.operator-redaction-inspection`. Fixture: `redaction_inspection(:invalid_schema)`.
    Mounted proof owners: `proof-redaction-1` and `proof-redaction-2`.

    The selected fixture schema is outside the available host choices. The
    production presentation keeps its exact recovery copy and Use public schema
    link. This static story does not submit schema selection or establish live
    authorization and database behavior.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :fixture, Fixtures.redaction_inspection(:invalid_schema))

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
