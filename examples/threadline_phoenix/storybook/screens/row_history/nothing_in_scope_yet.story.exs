defmodule ThreadlinePhoenixWeb.Storybook.Screens.RowHistory.NothingInScopeYetStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "A support agent picks a time before the first change they can see."
  end

  def source_doc do
    """
    A support agent picks a time before the first change they can see.

    Fixtures: `Fixtures.row_history/1` with `:nothing_in_scope_yet`. Mounted path:
    `RowHistoryLive` at `/audit/rows/:table/:record_id`, behind a host `authorize_fn`
    that returns a read-only support scope and a `scope_query_fn`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.row_history id_prefix="row-history-nothing-in-scope-yet" record={Fixtures.row_history(:nothing_in_scope_yet)} scoped />
    """
  end
end
