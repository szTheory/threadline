defmodule ThreadlinePhoenixWeb.Storybook.Screens.Redaction.PolicyMatchesStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.PolicyRedactionLive
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "Every audited table’s deployed trigger matches the configured policy."
  end

  def source_doc do
    """
    Every audited table’s deployed trigger matches the configured policy.

    Fixture: `Fixtures.redaction_inspection(:ordinary)`. Source: `route.redaction`
    and `job.operator-redaction-inspection`; mounted proof owners
    `proof-redaction-1` and `proof-redaction-2`.

    Static screen: it does not establish authorization, does not query host data, refresh
    an inspection, or represent current deployed database state.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :fixture, Fixtures.redaction_inspection(:ordinary))

    ~H"""
    <.operator_screen current={:policy} coverage_enabled policy_enabled evidence_enabled exports_enabled id_prefix="redaction-policy-matches">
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
