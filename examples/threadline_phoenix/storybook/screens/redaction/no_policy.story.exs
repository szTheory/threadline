defmodule ThreadlinePhoenixWeb.Storybook.Screens.Redaction.NoPolicyStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.PolicyRedactionLive
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "No redaction policy is configured for this schema."
  end

  def source_doc do
    """
    No redaction policy is configured for this schema.

    Fixture: `Fixtures.redaction_inspection(:no_policy)`. Source: `route.redaction`
    and `job.operator-redaction-inspection`.

    Static screen: it does not establish authorization, query host data, refresh
    an inspection, or represent current deployed database state.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :fixture, Fixtures.redaction_inspection(:no_policy))

    ~H"""
    <.operator_screen current={:policy} coverage_enabled policy_enabled evidence_enabled exports_enabled id_prefix="redaction-no-policy">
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
    </.operator_screen>
    """
  end
end
