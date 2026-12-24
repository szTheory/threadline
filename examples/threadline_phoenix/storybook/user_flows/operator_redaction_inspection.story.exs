defmodule ThreadlinePhoenixWeb.Storybook.UserFlows.OperatorRedactionInspectionStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.PolicyRedactionLive
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "ParcelTrack just updated its delivery audit rules. Check that the rules hide recipient emails and leave out internal notes and debug data."
  end

  def source_doc do
    """
    Job: `job.operator-redaction-inspection`

    Route: `route.redaction` at `/audit/policy/redaction`.

    Audience: authorized administrator.

    Fixture: `Fixtures.redaction_inspection(:ordinary)` supplies the ordinary configured and
    deployed fields shown by the [ordinary inspection screen](/dev/storybook/screens/redaction/policy_matches).
    The outcome scenes below are deterministic presentation examples, not current database
    results. Their source, fixture, and owner references are recorded in
    `e2e/support/operator-journey-inventory.json`.

    ## Check that the rules are working

    1. In **Redaction**, the inspection runs for the host schema as soon as the page opens. If
       your app has more than one schema, choose it under **Host schema**; the inspection re-runs
       on selection.
    2. Refresh the page to inspect again; the page re-runs the comparison when it loads.
    3. Open a delivery table. Compare **Configured** (what you expect) and **Deployed**
       (what the database uses). Check which fields are left out and which are redacted.
    4. If a trigger is missing, check the deployment. If a table appears under **Could not inspect**,
       refresh the page to inspect again. If the selected schema is invalid, select **Use public schema**
       to see the rules for the public schema.

    ## Redaction screen outcomes

    - [Ordinary configured and deployed comparison](/dev/storybook/screens/redaction/policy_matches)
    - [Configured table with a missing deployed trigger](/dev/storybook/sections/redaction_inspection#drift)
    - [Partial inspection with an unreadable table](/dev/storybook/sections/redaction_inspection#partial)
    - [No configured policy](/dev/storybook/sections/redaction_inspection#no_policy)
    - [Unavailable inspection and retry guidance](/dev/storybook/sections/redaction_inspection#unavailable)
    - [Invalid schema and public-schema recovery](/dev/storybook/sections/redaction_inspection#invalid_schema)

    The mounted owners `proof-redaction-1` and `proof-redaction-2` in the canonical inventory
    cover live route and state claims. This Storybook story is static documentation only: it does
    not navigate, check a user's permissions, read the database, refresh results, manage focus, or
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
      <section id="redaction-step-triggers" class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#redaction-step-triggers">Check the delivery audit rules</a></h2>
          <p class="psb-user-flow__description">
            The inspection runs for the host schema when the page opens; choose another schema under
            <strong>Host schema</strong> if your app has more than one.
            Open a delivery table to check that <strong>Configured</strong> and <strong>Deployed</strong> agree
            on which fields to redact or leave out.
          </p>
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

      <section id="redaction-step-review" class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#redaction-step-review">Follow up on problems</a></h2>
          <p class="psb-user-flow__description">
            If a trigger is missing, check the deployment. If a table appears under <strong>Could not inspect</strong>,
            refresh the page to inspect again.
          </p>
        </header>
        <nav aria-label="Redaction outcomes">
          <ul class="psb-user-flow__steps">
            <li><a href="/dev/storybook/sections/redaction_inspection#drift">Missing trigger</a></li>
            <li><a href="/dev/storybook/sections/redaction_inspection#partial">One table could not be inspected</a></li>
            <li><a href="/dev/storybook/sections/redaction_inspection#no_policy">No redaction rules set</a></li>
            <li><a href="/dev/storybook/sections/redaction_inspection#unavailable">Could not check the rules</a></li>
            <li><a href="/dev/storybook/sections/redaction_inspection#invalid_schema">Selected schema unavailable</a></li>
          </ul>
        </nav>
        <p class="psb-user-flow__description">This check covers the rules in place now. To check an older change, open its saved audit record in Timeline.</p>
      </section>
    </div>
    """
  end
end
