defmodule ThreadlinePhoenixWeb.Storybook.Screens.Timeline.LongIdentifiersStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "An import updates a Japanese reply translation; the record has a two-part key."
  end

  def source_doc do
    """
    An import updates a Japanese reply translation; the record has a two-part key.

    Fixtures: `Fixtures.imported_support_timeline_change/0` in the window of
    `Fixtures.default_timeline_filters/0`. Mounted path: `TimelineLive` at
    `/audit/timeline`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    assigns =
      assign(assigns,
        filters: Fixtures.default_timeline_filters(),
        changes: [Fixtures.imported_support_timeline_change()]
      )

    ~H"""
    <InvestigationPreview.timeline
      id_prefix="timeline-long-identifiers"
      filters={@filters}
      changes={@changes}
    />
    """
  end
end
