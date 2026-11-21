defmodule ThreadlinePhoenixWeb.Storybook.UserFlows.OperatorRedactionInspectionStory do
  use PhoenixStorybook.Story, :page

  def doc do
    """
    Inspect redaction policy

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
    - [Configured table with a missing deployed trigger](/dev/storybook/screens/redaction/drift)
    - [Partial inspection with an unreadable table](/dev/storybook/screens/redaction/partial)
    - [No configured policy](/dev/storybook/screens/redaction/no_policy)
    - [Unavailable inspection and retry guidance](/dev/storybook/screens/redaction/unavailable)
    - [Invalid schema and public-schema recovery](/dev/storybook/screens/redaction/invalid_schema)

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
    ~H"""
    <div></div>
    """
  end
end
