defmodule ThreadlinePhoenixWeb.Storybook.Screens.Timeline.MoreThan10000MatchesStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "More changes match than one download holds."
  end

  def source_doc do
    """
    More changes match than one download holds.

    Fixtures: `Fixtures.support_shift_timeline_changes/0` as the first page of a
    larger result. Mounted path: `TimelineLive` at `/audit/timeline`, with
    exports turned on.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    assigns =
      assign(assigns,
        filters: Fixtures.default_timeline_filters(),
        changes: Fixtures.support_shift_timeline_changes()
      )

    ~H"""
    <InvestigationPreview.timeline
      id_prefix="timeline-many-matches"
      filters={@filters}
      changes={@changes}
      match_count={10_001}
      older
      exports_enabled
    />
    """
  end
end
