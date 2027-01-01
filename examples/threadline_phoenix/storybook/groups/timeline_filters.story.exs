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
    Timeline filter pattern for narrowing a search by time, table, and request or job ID, with actor and
    schema refinements. The examples show ordinary, combined, anonymous-actor, and long
    values using `Fixtures.acme_4521_reply_filters/0` and `Fixtures.long_timeline_filters/0`.
    Edit the controls or open More filters. Apply leaves the example on this page and runs
    no query.
    """
  end

  def render(assigns) do
    window = %{"from" => "2026-05-26T14:00", "to" => "2026-05-26T15:00"}

    scenes = [
      {"start", "Start with a time window", "Search all audited tables in the chosen window.",
       window},
      {"selected", "Combine filters", "Find the reply by table, request, and support agent.",
       Fixtures.acme_4521_reply_filters()},
      {"anonymous", "Look for anonymous activity", "An anonymous actor has no actor id to enter.",
       Map.put(window, "actor_kind", "anonymous")},
      {"long", "Keep long values",
       "The full values stay available in the fields at narrow widths.",
       Map.merge(window, Fixtures.long_timeline_filters())}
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
              audited_tables={Enum.uniq(["tickets", "ticket_replies"] ++ List.wrap(filters["table"]))}
              timeline_path="/audit/timeline"
              form_id={"pattern-filters-#{key}"}
              field_prefix={"pattern-filter-#{key}"}
              static_preview
            />
          </div>
        </.threadline_preview>
      </section>
      <section id="filters-need-correction" class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#filters-need-correction">Actor ID required</a></h2>
          <p class="psb-user-flow__description">The support person selected User and left Actor ID blank.</p>
        </header>
        <.threadline_preview theme_mode="storybook" inset>
          <Filters.results_validation error={@validation_error} />
        </.threadline_preview>
      </section>
    </div>
    """
  end
end
