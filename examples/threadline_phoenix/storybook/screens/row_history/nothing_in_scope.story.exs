defmodule ThreadlinePhoenixWeb.Storybook.Screens.RowHistory.NothingInScopeStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "A support agent opens a record they can see no change of."
  end

  def source_doc do
    """
    A support agent opens a record they can see no change of.

    Fixtures: `Fixtures.row_history/1` with `:nothing_in_scope`. Mounted path:
    `RowHistoryLive` at `/audit/rows/:table/:record_id`, behind a host `authorize_fn`
    that returns a read-only support scope and a `scope_query_fn`.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    ~H"""
    <InvestigationPreview.row_history id_prefix="row-history-nothing-in-scope" record={Fixtures.row_history(:nothing_in_scope)} scoped />
    """
  end
end
