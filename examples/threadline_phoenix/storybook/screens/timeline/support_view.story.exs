defmodule ThreadlinePhoenixWeb.Storybook.Screens.Timeline.SupportViewStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc do
    "A support agent reads the Timeline with access limited to their organization."
  end

  def source_doc do
    """
    A support agent reads the Timeline with access limited to their organization.

    Fixtures: `Fixtures.seeded_acme_4521_close_transaction/0`. Mounted path:
    `TimelineLive` at `/audit/timeline`, behind a host `authorize_fn` that returns
    a read-only support scope.

    Static screen: it does not query host data, establish authorization, or
    record a change.
    """
  end

  def render(assigns) do
    assigns =
      assign(assigns,
        filters: Fixtures.default_timeline_filters(),
        fixture: Fixtures.seeded_acme_4521_close_transaction()
      )

    ~H"""
    <InvestigationPreview.timeline
      id_prefix="timeline-support-view"
      filters={@filters}
      fixture={@fixture}
      scoped
    />
    """
  end
end
