defmodule ThreadlinePhoenixWeb.Storybook.Sections.TimelineResultsStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.TimelineLive.{Changes, Filters}
  alias Threadline.OperatorSurface.{Script, UI}
  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc, do: "Review Timeline results from a busy support shift through a search outage."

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
        description:
          "An import updates a Japanese reply translation. The record has a two-part key.",
        changes: [Fixtures.imported_support_timeline_change()],
        transaction_path: nil
      }
    ]

    assigns = assign(assigns, :cases, cases)

    ~H"""
    <div class="psb-user-flow">
      <nav aria-label="Timeline result examples">
        <ul class="psb-user-flow__steps psb-user-flow__examples" role="list">
          <li :for={example <- @cases}><a href={"##{example.id}"}>{example.title}</a></li>
          <li><a href="#no-matches">No matches</a></li>
          <li><a href="#search-unavailable">Search unavailable</a></li>
        </ul>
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
            preview_transaction_links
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

      <section id="search-unavailable" class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title">Search unavailable</h2>
          <p class="psb-user-flow__description">The audit store is temporarily unavailable while support looks up a ticket closure.</p>
        </header>
        <.threadline_preview theme_mode="storybook" surface="theme" inset>
          <Filters.results_error timeline_path="/audit/timeline" static_preview />
        </.threadline_preview>
      </section>
    </div>
    """
  end
end
