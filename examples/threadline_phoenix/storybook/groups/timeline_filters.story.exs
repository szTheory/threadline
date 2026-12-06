defmodule ThreadlinePhoenixWeb.Storybook.Patterns.TimelineFiltersStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.TimelineLive.{Filters, Helpers}
  alias Threadline.OperatorSurface.Script
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "Try the date picker, table suggestions, and More filters."
  end

  def source_doc do
    """
    Timeline filter pattern for narrowing a search by time, table, and correlation, with actor and
    schema refinements. The examples show ordinary, combined, anonymous-actor, and long-ID
    values using the ReplyDock fixture. Edit the controls or open More filters.
    Apply leaves the example on this page and runs no query.
    """
  end

  def render(assigns) do
    window = %{"from" => "2026-05-26T00:00", "to" => "2026-05-27T00:00"}
    case_fixture = Fixtures.acme_4521_transaction()

    scenes = [
      {"start", "Start with a time window", "Search all audited tables in the chosen window.",
       window},
      {"selected", "Combine filters", "Find the reply by table, request, and support agent.",
       Map.merge(window, %{
         "table" => "ticket_replies",
         "correlation_id" => case_fixture.correlation,
         "actor_kind" => "user",
         "actor_id" => case_fixture.actor
       })},
      {"anonymous", "Look for anonymous activity", "An anonymous actor has no actor id to enter.",
       Map.put(window, "actor_kind", "anonymous")},
      {"long", "Keep a long correlation id",
       "The full value stays in the input at narrow widths.",
       Map.put(window, "correlation_id", Fixtures.sample("long_id"))}
    ]

    {:error, validation_error} = Helpers.validate_ui_filter_input(%{"actor_kind" => "user"})
    assigns = assign(assigns, scenes: scenes, validation_error: validation_error)

    ~H"""
    <Script.js />
    <div class="psb-user-flow">
      <section :for={{key, title, description, filters} <- @scenes} class="psb-user-flow__step" id={"filters-#{key}"}>
        <header>
          <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href={"#filters-#{key}"}>{title}</a></h2>
          <p class="psb-user-flow__description">{description}</p>
        </header>
        <.threadline_preview theme_mode="storybook" inset>
          <div class="tl-toolbar tl-timeline-command">
            <Filters.filter_form
              filters_raw={filters}
              audited_tables={["tickets", "ticket_replies"]}
              timeline_path="/audit/timeline"
              form_id={"pattern-filters-#{key}"}
              field_prefix={"pattern-filter-#{key}"}
              preview_advanced_id={"pattern-advanced-#{key}"}
              static_preview
            />
            <div id={"pattern-advanced-#{key}"} hidden>
              <Filters.advanced_filters filters_raw={filters} form_id={"pattern-filters-#{key}"} field_prefix={"pattern-filter-#{key}"} static_preview />
            </div>
          </div>
        </.threadline_preview>
      </section>
      <section id="filters-need-correction" class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#filters-need-correction">Actor ID required</a></h2>
          <p class="psb-user-flow__description">The operator selected User in More filters and left Actor ID blank.</p>
        </header>
        <.threadline_preview theme_mode="storybook" inset>
          <Filters.results_validation error={@validation_error} />
        </.threadline_preview>
      </section>
    </div>
    """
  end
end
