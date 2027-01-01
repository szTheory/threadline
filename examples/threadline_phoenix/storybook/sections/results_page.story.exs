defmodule ThreadlinePhoenixWeb.Storybook.Sections.ResultsPageStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias Threadline.OperatorSurface.Live.EvidenceLive
  alias Threadline.OperatorSurface.Script
  alias ThreadlinePhoenixWeb.Storybook.EvidenceFixtures

  def doc do
    "See what the Results page shows with saved results, with none, and when they can't be read."
  end

  def source_doc do
    """
    Route: `route.evidence`.

    The previews render `EvidenceLive.presentation/1`, the page below the app
    header. The Results screen stories show the same situations inside the app.

    Fixtures: `EvidenceFixtures.saved_results/0`, `history/0`, `none_yet/0`,
    `no_match/0`, `invalid_selection/0`, `read_failure/0` and `long_reference/0`.

    Static previews: they do not check permissions or read the database, and Retry
    does nothing.
    """
  end

  def render(assigns) do
    states = [
      {"saved_results", "Saved cleanup results", EvidenceFixtures.saved_results()},
      {"history", "One run's history", EvidenceFixtures.history()},
      {"none_yet", "No results yet", EvidenceFixtures.none_yet()},
      {"not_found", "The result is gone", EvidenceFixtures.no_match()},
      {"invalid_link", "The link doesn't point to a result",
       EvidenceFixtures.invalid_selection()},
      {"unavailable", "Results can't be loaded", EvidenceFixtures.read_failure()},
      {"long_reference", "A long job reference", EvidenceFixtures.long_reference()}
    ]

    assigns = assign(assigns, :states, states)

    ~H"""
    <div class="psb-user-flow psb-section-states">
      <section :for={{id, title, fixture} <- @states} id={id} class="psb-user-flow__step">
        <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href={"#" <> id}>{title}</a></h2>
        <.threadline_preview theme_mode="storybook" inset>
          <Script.js />
          <EvidenceLive.presentation
            evidence_enabled={fixture.evidence_enabled}
            base_path={fixture.base_path}
            request={fixture.request}
            groups={fixture.groups}
            read_unavailable={fixture.read_unavailable}
            form_error={fixture.form_error}
            exports_enabled={fixture.exports_enabled}
            static_preview
          />
        </.threadline_preview>
      </section>
    </div>
    """
  end
end
