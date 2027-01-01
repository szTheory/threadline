defmodule ThreadlinePhoenixWeb.Storybook.Sections.TimelineResultsStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.TimelineLive.{Changes, Filters}
  alias Threadline.OperatorSurface.{Script, UI}
  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  # The results feedback with nothing to report; each state sets what it reports.
  @feedback %{
    form_error: nil,
    query_error: false,
    timeline_path: "/audit/timeline",
    filter_query: "",
    empty_changes: false,
    unknown_table_attempted: false,
    filters_raw: %{},
    audited_tables: ["ticket_replies", "tickets"],
    match_count: nil
  }

  @unknown_table %{"table" => "ticket_archive"}

  def doc, do: "Review Timeline results from a busy support shift through a search outage."

  def source_doc do
    """
    Job: `job.acme-4521-investigation`. Route: `route.timeline`.

    The previews render `TimelineLive.Changes.change_list/1`,
    `TimelineLive.Filters.results_empty/1`, `results_error/1` and
    `results_feedback/1`. The large export states show only the message the page
    puts above its results.

    Fixtures: `Fixtures.support_shift_timeline_changes/0`,
    `Fixtures.seeded_acme_4521_close_transaction/0` and
    `Fixtures.imported_support_timeline_change/0`.

    Static previews: they do not run a search, and their buttons do nothing.
    """
  end

  def render(assigns) do
    cases = [
      %{
        id: "busy-support-shift",
        title: "Busy support shift",
        description:
          "50 changes from replies, escalations, attachment cleanup, and SLA updates. Links are static in this example.",
        changes: Fixtures.support_shift_timeline_changes(),
        transaction_path: nil
      },
      %{
        id: "matching-changes",
        title: "Two changes in one transaction",
        description: "A support agent replies to Acme ticket #4521 and closes it.",
        changes:
          InvestigationPreview.timeline_changes(Fixtures.seeded_acme_4521_close_transaction()),
        transaction_path:
          "/dev/storybook/user_flows/acme_4521_investigation#investigation-step-transaction"
      },
      %{
        id: "long-identifiers",
        title: "One change with long identifiers",
        description: "An import updates a Japanese reply translation.",
        changes: [Fixtures.imported_support_timeline_change()],
        transaction_path: nil
      }
    ]

    assigns =
      assign(assigns,
        cases: cases,
        unknown_table: %{
          @feedback
          | filters_raw: @unknown_table,
            empty_changes: true,
            unknown_table_attempted: true,
            match_count: 0
        },
        large_export: %{@feedback | match_count: 7_500},
        truncated_export: %{@feedback | match_count: 10_001}
      )

    ~H"""
    <div class="psb-user-flow psb-section-states">
      <nav aria-label="Timeline result examples">
      </nav>
      <section :for={example <- @cases} id={example.id} class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title">{example.title}</h2>
          <p class="psb-user-flow__description">{example.description}</p>
        </header>
        <.threadline_preview theme_mode="storybook" surface="theme" inset>
          <Script.js :if={example.id == "busy-support-shift"} />
          <Changes.change_list
            id={"#{example.id}-rows"}
            changes={example.changes}
            base_path="/audit"
            preview_transaction_path={example.transaction_path}
            static_preview
          />
          <UI.Page.pager shown={length(example.changes)} match_count={length(example.changes)} older_event={nil} newer_event={nil} />
        </.threadline_preview>
      </section>

      <section id="no-matches" class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title">No matches</h2>
          <p class="psb-user-flow__description">Support searches for a ticket escalation before it was recorded.</p>
        </header>
        <.threadline_preview theme_mode="storybook" surface="theme" inset>
          <Filters.results_empty
            timeline_path="/audit/timeline"
            filters_raw={%{"correlation_id" => "acme-4571-escalate", "from" => "2026-05-26T16:00", "to" => "2026-05-26T17:00"}}
            static_preview
          />
        </.threadline_preview>
      </section>

      <section id="first-run" class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title">First run, no audit history</h2>
          <p class="psb-user-flow__description">Support opens Timeline before any change has been captured.</p>
        </header>
        <.threadline_preview theme_mode="storybook" surface="theme" inset>
          <Filters.results_empty timeline_path="/audit/timeline" filters_raw={%{}} static_preview />
        </.threadline_preview>
      </section>

      <section id="future-window" class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title">Window in the future</h2>
          <p class="psb-user-flow__description">The chosen window has not happened yet, and Threadline has earlier changes.</p>
        </header>
        <.threadline_preview theme_mode="storybook" surface="theme" inset>
          <Filters.results_empty
            timeline_path="/audit/timeline"
            filters_raw={%{"from" => "9999-01-01T00:00", "to" => "9999-01-02T00:00"}}
            future_window_empty
            static_preview
          />
        </.threadline_preview>
      </section>

      <section id="unknown-table" class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title">Unknown table</h2>
          <p class="psb-user-flow__description">Support types the name of a table that Threadline doesn't audit.</p>
        </header>
        <.threadline_preview theme_mode="storybook" surface="theme" inset>
          <Filters.results_feedback {@unknown_table} static_preview />
          <Filters.results_empty
            timeline_path="/audit/timeline"
            filters_raw={@unknown_table.filters_raw}
            static_preview
          />
        </.threadline_preview>
      </section>

      <section id="search-unavailable" class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title">Search unavailable</h2>
          <p class="psb-user-flow__description">The audit store is temporarily unavailable while support looks up a ticket closure.</p>
        </header>
        <.threadline_preview theme_mode="storybook" surface="theme" inset>
          <Filters.results_error timeline_path="/audit/timeline" static_preview />
        </.threadline_preview>
      </section>

      <section id="large-export" class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title">Large export</h2>
          <p class="psb-user-flow__description">The search matches enough changes that a download is sent in parts.</p>
        </header>
        <.threadline_preview theme_mode="storybook" surface="theme" inset>
          <Filters.results_feedback {@large_export} static_preview />
        </.threadline_preview>
      </section>

      <section id="truncated-export" class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title">Export over the row limit</h2>
          <p class="psb-user-flow__description">The search matches more changes than a direct download holds.</p>
        </header>
        <.threadline_preview theme_mode="storybook" surface="theme" inset>
          <Filters.results_feedback {@truncated_export} static_preview />
        </.threadline_preview>
      </section>
    </div>
    """
  end
end
