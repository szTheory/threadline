defmodule ThreadlinePhoenixWeb.Storybook.Screens.Redaction.TableNotInDatabaseStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.PolicyRedactionLive
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "A configured table that isn’t in the database says how to fix the settings."
  end

  def source_doc do
    """
    A configured table that isn’t in the database says how to fix the settings.

    Fixture: `Fixtures.redaction_inspection(:absent_table)`. Source: `route.redaction`
    and `job.operator-redaction-inspection`.

    Static screen: it does not establish authorization, query host data, refresh
    an inspection, or represent current deployed database state.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :fixture, Fixtures.redaction_inspection(:absent_table))

    ~H"""
    <.operator_screen current={:policy} coverage_enabled policy_enabled evidence_enabled exports_enabled id_prefix="redaction-table-not-in-database">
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
