defmodule ThreadlinePhoenixWeb.Storybook.UserFlows.Acme4521InvestigationStory do
  use PhoenixStorybook.Story, :page

  def doc do
    """
    Acme #4521 Support Investigation

    Job: `job.acme-4521-investigation`  
    Scenario: `scenario.acme-4521-investigation`  
    Audience: authenticated, read-only, organization-scoped Acme support investigator.  
    Event actor: `closer@acme.example.com`. Stable correlation: `walk-acme-4521-close`.

    Storybook documentation only. This is a documentation-only overview of the existing five-step mounted journey, in its
    canonical order. Home, Timeline, the History drawer, and Row history are mounted-only
    owners; this page does not draw or simulate those screens. Their canonical source and
    browser-owner IDs are recorded in `e2e/support/operator-journey-inventory.json`.

    1. **Home** — `route.home`; mounted source `source-home-2`, with existing browser owners
       `proof-4521-correlation` and `proof-4521-return`.
    2. **Timeline** — `route.timeline`; mounted source `source-timeline-2`; the existing
       journey owner is `examples/threadline_phoenix/e2e/tests/operator-timeline-investigation-flow.spec.ts`.
    3. **Transaction** — `route.transaction`; represented by the [Acme #4521 transaction
       excerpt](/dev/storybook/screens/transactions/acme_4521_excerpt). This static excerpt
       does not establish mounted route behavior.
    4. **History drawer** — `route.drawer`; mounted owner source `source-drawer-2` and the
       existing browser proof family in `examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts`.
    5. **Row history** — `route.row`; mounted owner source `source-row-2` and the existing
       browser owner `proof-4521-return` in `operator-earned-flows.spec.ts`.

    Fixture owners: `fixture-manifest-ticket`, `fixture-manifest-correlation`, and
    `fixture-seed-action`. Existing database proof owners are `proof-4521-db` and
    `proof-4521-action`; they belong to `examples/threadline_phoenix/test/threadline_phoenix/demo_contract_test.exs`.
    Existing mounted-browser proof owners are `proof-4521-return` and
    `proof-4521-correlation`; they belong to
    `examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts`. These are references
    to existing owners, not new test or capture receipts.

    This static story performs no navigation, authorization, database read, refresh, download,
    focus management, or mutation. Transaction and reply IDs are resolved by mounted owners
    and are not represented here.
    """
  end

  def render(assigns) do
    ~H"""
    <div></div>
    """
  end
end
