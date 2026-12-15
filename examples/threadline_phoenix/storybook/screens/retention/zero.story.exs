defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.ZeroStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "See a cleanup that found nothing old enough to delete."
  end

  def source_doc do
    """
    Zero-count Retention preview

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:zero)`;
    source: `route.retention`, `job.operator-retention-operations`,
    `source-retention-preview`, and `source-retention-6`. Mounted owners are
    `proof-retention-1` and `proof-retention-2`.

    This is a separate review route for the deterministic zero-count fixture.
    It has no history rows and shows zero preview candidates. The values are a
    static projection, not a SQL result or recorded outcome. The page performs
    no query, prune, scheduling, refresh, or mutation; no destructive
    confirmation target is constructed.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_retention(:zero))

    ~H"""
    <RetentionPreview.screen scene={@scene} />
    <RetentionPreview.start_screen scene={@scene} />
    """
  end
end
