defmodule ThreadlinePhoenixWeb.Storybook.Screens.RowHistory.NotYetCreatedStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "An operator picks a time before the record was first saved."
  end

  def source_doc do
    """
    An operator picks a time before the record was first saved.

    Fixtures: `Fixtures.row_history/1` with `:not_yet_created`. Mounted path:
    `RowHistoryLive` at `/audit/rows/:table/:record_id`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.row_history id_prefix="row-history-not-yet-created" record={Fixtures.row_history(:not_yet_created)} />
    """
  end
end
