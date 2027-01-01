defmodule ThreadlinePhoenixWeb.Storybook.Sections.DeleteSavedSearchStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias Threadline.OperatorSurface.Live.TimelineLive.SavedSearchModal
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "See the question asked before a saved search is deleted, and what it says when the deletion fails."
  end

  def source_doc do
    """
    Job: `job.acme-4521-investigation`. Route: `route.timeline`.

    The previews render
    `TimelineLive.SavedSearchModal.saved_search_delete_modal/1`, drawn open
    where it stands. On Timeline it opens over Search tools.

    Fixtures: `Fixtures.saved_searches/0` and `Fixtures.long_saved_search/0`.

    Static previews: their buttons do nothing.
    """
  end

  def render(assigns) do
    saved = hd(Fixtures.saved_searches())

    states = [
      state("confirm", "Delete a saved search", saved, nil),
      state(
        "could_not_delete",
        "Deletion didn't work",
        saved,
        "Could not delete this saved search. Try again."
      ),
      state(
        "no_longer_available",
        "Search already removed",
        saved,
        "This saved search is no longer available."
      ),
      state("long_name", "Long saved search name", Fixtures.long_saved_search(), nil)
    ]

    assigns = assign(assigns, :states, states)

    ~H"""
    <div class="psb-user-flow psb-section-states">
      <section :for={state <- @states} id={state.id} class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href={"#" <> state.id}>{state.title}</a></h2>
        </header>
        <.threadline_preview theme_mode="storybook" class="tl-storybook-contained-dialog">
          <SavedSearchModal.saved_search_delete_modal
            view={state.view}
            error={state.error}
            id={"delete-saved-search-" <> state.id}
            static_preview
          />
        </.threadline_preview>
      </section>
    </div>
    """
  end

  defp state(id, title, view, error), do: %{id: id, title: title, view: view, error: error}
end
