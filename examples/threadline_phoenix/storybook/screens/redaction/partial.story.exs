defmodule ThreadlinePhoenixWeb.Storybook.Screens.Redaction.PartialStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.PolicyRedactionLive

  def doc do
    """
    Redaction partial inspection: one match and one unreadable table

    Canonical route and job: `route.redaction` and
    `job.operator-redaction-inspection`. Fixture: `redaction_inspection(:partial)`.
    Mounted proof owners: `proof-redaction-1` and `proof-redaction-2`.

    One configured table matches its deployed definition while a second cannot be
    inspected. The production presentation keeps the unreadable table under
    “Could not inspect” and does not present the partial result as a full match.
    This static Storybook story does not establish authorization, query host data,
    refresh an inspection, or represent current deployed database state.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :fixture, Fixtures.redaction_inspection(:partial))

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
