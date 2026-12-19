defmodule ThreadlinePhoenixWeb.Storybook.Screens.Evidence.CleanupResultsStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.EvidenceFixtures
  alias ThreadlinePhoenixWeb.Storybook.EvidencePreview

  def doc do
    "Saved cleanup results, from the loaded result through long content, a missing result, a failed read and a disabled host capability."
  end

  def source_doc do
    """
    Cleanup results states

    Fixtures: `EvidenceFixtures.ordinary/0`, `long_reference/0`, `no_match/0`,
    `read_failure/0` and `capability_disabled/0`. Production presentation:
    `EvidenceLive.presentation/1`.

    The read-failure state covers a read that fails while the page is open, such
    as an unavailable database. The page stays and offers Retry instead of
    replacing the whole request with a 500. The disabled state is reached by a
    direct or bookmarked URL when the host has not enabled Results; the Results
    navigation item is hidden in that case.

    These static states do not authorize a host request or query host data.
    """
  end

  def render(assigns) do
    assigns =
      assign(assigns,
        states: [
          %{
            id: "loaded",
            label: "Loaded",
            description: "The saved result, with the facts needed to check or share it.",
            fixture: EvidenceFixtures.ordinary()
          },
          %{
            id: "long-reference",
            label: "Long reference",
            description: "A long cleanup job reference still fits and copies in full.",
            fixture: EvidenceFixtures.long_reference()
          },
          %{
            id: "not-found",
            label: "Not found",
            description:
              "A missing or stale reference lands on the not-found page. A malformed link uses the same page with “This link doesn’t point to a saved result.”",
            fixture: EvidenceFixtures.no_match()
          },
          %{
            id: "could-not-load",
            label: "Could not load",
            description:
              "The read can fail while the page is open. The screen stays and offers Retry instead of a 500.",
            fixture: EvidenceFixtures.read_failure()
          },
          %{
            id: "disabled",
            label: "Results aren’t turned on",
            description:
              "When the host hasn’t enabled Results, a direct URL shows this page. The Results nav item is hidden.",
            fixture: EvidenceFixtures.capability_disabled()
          }
        ]
      )

    ~H"""
    <div class="psb-user-flow psb-screen-states" data-storybook-guide>
      <nav class="tl-storybook-variation-nav" aria-label="Cleanup results states">
        <a :for={state <- @states} href={"##{state.id}"}>{state.label}</a>
      </nav>

      <section
        :for={state <- @states}
        id={state.id}
        class="psb-user-flow__step"
        aria-labelledby={"#{state.id}-title"}
      >
        <header>
          <h2 id={"#{state.id}-title"} class="psb-user-flow__step-title">
            <a class="psb-example-anchor" href={"##{state.id}"}>{state.label}</a>
          </h2>
          <p class="psb-user-flow__description">{state.description}</p>
        </header>
        <EvidencePreview.screen fixture={state.fixture} id_prefix={"cleanup-results-#{state.id}"} />
      </section>
    </div>
    """
  end
end
