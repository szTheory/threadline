defmodule ThreadlinePhoenixWeb.Storybook.UserFlows.OperatorRedactionInspectionStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.PolicyRedactionLive
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "ParcelTrack has deployed new audit triggers. Check that recipient emails are masked and internal notes and debugging payloads are excluded."
  end

  def source_doc do
    """
    ParcelTrack, a fictional delivery tracker, has deployed new audit triggers. Check that the
    recipient’s email is masked on delivery stops and attempts, and that internal notes and
    debugging payloads are excluded as configured.

    Job: `job.operator-redaction-inspection`

    Route: `route.redaction` at `/audit/policy/redaction`.

    Audience: authorized administrator.

    Fixture: `Fixtures.redaction_inspection(:ordinary)` supplies the ordinary configured and
    deployed fields shown by the [ordinary inspection screen](/dev/storybook/screens/redaction/ordinary).
    The outcome scenes below are deterministic presentation examples, not current database
    results. Their source, fixture, and owner references are recorded in
    `e2e/support/operator-journey-inventory.json`.

    ## Complete the existing inspection task

    1. Open `/audit/policy/redaction` as an authorized administrator.
    2. Choose a value from the **Host schema** selector and submit **Apply schema** to inspect
       that schema.
    3. Use **Refresh policy inspection** to request a current comparison of the host application's
       configured policy and the database's deployed trigger definition.
    4. Compare the configured and deployed source labels, field names, and section counts. Expand
       a table's native detail disclosure when you need its configured and deployed fields.
    5. Interpret the outcome before treating it as a match. A configured policy can match the
       deployed trigger, drift can identify a missing deployed trigger, and partial inspection
       keeps an unreadable table under **Could not inspect**. No configured policy, unavailable
       inspection, and an invalid schema each have a separate result. Retry an unavailable
       inspection or use the existing **Use public schema** recovery link for an invalid schema.

    ## Redaction screen outcomes

    - [Ordinary configured and deployed comparison](/dev/storybook/screens/redaction/ordinary)
    - [Configured table with a missing deployed trigger](/dev/storybook/sections/redaction_inspection#drift)
    - [Partial inspection with an unreadable table](/dev/storybook/sections/redaction_inspection#partial)
    - [No configured policy](/dev/storybook/sections/redaction_inspection#no_policy)
    - [Unavailable inspection and retry guidance](/dev/storybook/sections/redaction_inspection#unavailable)
    - [Invalid schema and public-schema recovery](/dev/storybook/sections/redaction_inspection#invalid_schema)

    The mounted owners `proof-redaction-1` and `proof-redaction-2` in the canonical inventory
    cover live route and state claims. This Storybook story is static documentation only: it does
    not navigate, authorize an operator, read the database, refresh results, manage focus, or
    mutate data. These scene links do not create mounted proof.

    This inspection compares current deployed trigger definitions only. It does not establish
    whether historical audit rows or downstream exports were redacted, and it makes no compliance
    or leak-remediation claim.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :fixture, Fixtures.redaction_inspection(:ordinary))

    ~H"""
    <div class="psb-user-flow" data-storybook-guide>
      <section class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title">Inspect the installed triggers</h2>
          <p class="psb-user-flow__description">Choose the host schema. Open a table to compare which fields are left out or redacted.</p>
        </header>
        <.operator_screen current={:policy} policy_enabled coverage_enabled evidence_enabled id_prefix="redaction-flow">
          <PolicyRedactionLive.inspection
            report={@fixture.report}
            schema={@fixture.schema}
            available_schemas={@fixture.available_schemas}
            inspected_at={@fixture.inspected_at}
            base_path={@fixture.base_path}
            coverage_enabled={@fixture.coverage_enabled}
            evidence_enabled={@fixture.evidence_enabled}
            open_policy_details
            static_preview
          />
        </.operator_screen>
      </section>

      <section class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title">Decide what needs attention</h2>
          <p class="psb-user-flow__description">Check a missing trigger or an unreadable table before treating the policy as matched.</p>
        </header>
        <nav aria-label="Redaction outcomes">
          <ul class="psb-user-flow__steps">
            <li><a href="/dev/storybook/sections/redaction_inspection#drift">Missing trigger</a></li>
            <li><a href="/dev/storybook/sections/redaction_inspection#partial">One table could not be inspected</a></li>
            <li><a href="/dev/storybook/sections/redaction_inspection#no_policy">No configured policy</a></li>
            <li><a href="/dev/storybook/sections/redaction_inspection#unavailable">Inspection unavailable</a></li>
            <li><a href="/dev/storybook/sections/redaction_inspection#invalid_schema">Schema unavailable</a></li>
          </ul>
        </nav>
      </section>
    </div>
    """
  end
end
