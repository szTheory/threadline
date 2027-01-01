defmodule ThreadlinePhoenixWeb.Storybook.Screens.RowHistory.SupportViewStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "A support agent reads a record with access limited to their organization."
  end

  def source_doc do
    """
    A support agent reads a record with access limited to their organization.

    Fixtures: `Fixtures.row_history/1` with `:reply`. Mounted path:
    `RowHistoryLive` at `/audit/rows/:table/:record_id`, behind a host `authorize_fn`
    that returns a read-only support scope and a `scope_query_fn`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.row_history id_prefix="row-history-support-view" record={Fixtures.row_history(:reply)} scoped />
    """
  end
end
