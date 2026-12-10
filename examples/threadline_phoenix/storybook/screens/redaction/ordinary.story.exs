defmodule ThreadlinePhoenixWeb.Storybook.Screens.Redaction.OrdinaryStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.PolicyRedactionLive

  def doc do
    "Compare the redaction policy with the triggers installed on each table."
  end

  def source_doc do
    """
    Ordinary redaction policy comparison

    Canonical route and job: `route.redaction` and
    `job.operator-redaction-inspection`. Fixture: `redaction_inspection(:ordinary)`.
    Mounted proof owners: `proof-redaction-1` and `proof-redaction-2`.

    This deterministic comparison renders the production inspection component
    with fictional configured policies and generated deployed trigger source.
    It is static story data: it does not establish authorization; it does not
    query host data, refresh an inspection, or represent current deployed
    database state. Its curated preview opens the table details to show the field
    comparison; the mounted production route starts collapsed. It makes no claim
    about historical audit rows or downstream exports.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :fixture, Fixtures.redaction_inspection(:ordinary))

    ~H"""
    <.operator_screen current={:policy} coverage_enabled policy_enabled evidence_enabled exports_enabled id_prefix="redaction-screen">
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
