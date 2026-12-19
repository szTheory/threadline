defmodule ThreadlinePhoenixWeb.Storybook.Sections.RedactionInspectionStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.PolicyRedactionLive
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc, do: "Compare installed triggers with the configured redaction policy."

  def source_doc do
    """
    These examples render PolicyRedactionLive.inspection_results/1, the same comparison
    used on the Redaction screen. The deterministic fixtures cover matching policy, drift,
    partial inspection, no configured policy, unavailable inspection, and invalid schema.
    The mounted route and proof owners are recorded under route.redaction.
    """
  end

  def render(assigns) do
    cases = [
      {:ordinary, "Policy matches"},
      {:drift, "Missing deployed trigger"},
      {:partial, "One table could not be inspected"},
      {:no_policy, "No policy configured"},
      {:unavailable, "Inspection unavailable"},
      {:invalid_schema, "Schema unavailable"}
    ]

    assigns = assign(assigns, :examples, cases)

    ~H"""
    <div class="psb-user-flow psb-section-states">
      <section :for={{id, title} <- @examples} id={id} class="psb-user-flow__step">
        <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href={"##{id}"}>{title}</a></h2>
        <.threadline_preview theme_mode="storybook" inset>
          <.result example={id} />
        </.threadline_preview>
      </section>
    </div>
    """
  end

  defp result(assigns) do
    assigns = assign(assigns, :fixture, Fixtures.redaction_inspection(assigns.example))

    ~H"""
    <PolicyRedactionLive.inspection_results
      report={@fixture.report}
      schema={@fixture.schema}
      form_error={@fixture.form_error}
      inspected_at={@fixture.inspected_at}
      base_path={@fixture.base_path}
      coverage_enabled={@fixture.coverage_enabled}
      evidence_enabled={@fixture.evidence_enabled}
      open_policy_details={@example in [:drift, :partial]}
      static_preview
    />
    """
  end
end
