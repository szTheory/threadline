defmodule ThreadlinePhoenixWeb.Storybook.Screens.Timeline.LongIdentifiersStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "An import updates a Japanese reply translation; the record has a two-part key."
  end

  def source_doc do
    """
    Long identifiers

    Fixture: `Fixtures.imported_support_timeline_change/0`.

    Static screen: it does not run a query, navigate, or refresh.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :changes, [Fixtures.imported_support_timeline_change()])

    ~H"""
    <InvestigationPreview.timeline
      id_prefix="timeline-long-identifiers"
      filters={%{}}
      changes={@changes}
    />
    """
  end
end
