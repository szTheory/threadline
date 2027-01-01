defmodule ThreadlinePhoenixWeb.Storybook.Screens.Redaction.LongNamesStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.PolicyRedactionLive
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "Long table and column names wrap instead of widening the page."
  end

  def source_doc do
    """
    Long table and column names wrap instead of widening the page.

    Fixture: `Fixtures.redaction_inspection(:long_names)`. Source: `route.redaction`
    and `job.operator-redaction-inspection`.

    Static screen: it does not establish authorization, query host data, refresh
    an inspection, or represent current deployed database state.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :fixture, Fixtures.redaction_inspection(:long_names))

    ~H"""
    <.operator_screen current={:policy} coverage_enabled policy_enabled evidence_enabled exports_enabled id_prefix="redaction-long-names">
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
