defmodule ThreadlinePhoenixWeb.Storybook.Components.Page.PagerStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Pager component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render `Threadline.OperatorSurface.UI.Page.pager/1` with zero, one,
        many, and both keyset-boundary states.

        Fixture provenance: the zero-count and pagination-boundary values come from
        `ThreadlinePhoenixWeb.Storybook.Fixtures`; the one-page example uses the two changes in
        the existing Acme #4521 transaction fixture.

        Pager controls use the production disabled/count semantics in a static preview. They do
        not update a mounted query, request host data, or prove authorization.
        """)
    }
  end

  def function, do: &UI.Page.pager/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme="dark">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    zero = Fixtures.sample("zero_count")
    boundary = Fixtures.sample("pagination_boundary")
    one_page_total = length(Fixtures.acme_4521_transaction().changes)

    [
      %Variation{
        id: :zero,
        description: "Pager hidden when there are no matching changes.",
        note:
          "The zero_count fixture supplies the exact zero total; the production component intentionally renders no navigation markup.",
        attributes: %{
          shown: zero.count,
          match_count: zero.count,
          label: "Audit change pagination"
        }
      },
      %Variation{
        id: :one,
        description: "One change shown from the two changes in the ordinary transaction fixture.",
        note:
          "The range is one displayed change of two matching changes; Older remains the only available direction in this static sample.",
        attributes: %{
          shown: 1,
          match_count: one_page_total,
          has_older: true,
          has_newer: false,
          newer_event: nil,
          label: "Audit change pagination"
        }
      },
      %Variation{
        id: :many,
        description: "Pager count formatting for the existing deep pagination boundary.",
        note:
          "The fixture supplies 50 displayed of 10,001 matching changes; this variation omits direction controls to isolate the range caption.",
        attributes: %{
          shown: boundary.shown,
          match_count: boundary.match_count,
          older_event: nil,
          newer_event: nil,
          label: "Audit change pagination"
        }
      },
      %Variation{
        id: :older_boundary,
        description: "Pager at the oldest page boundary with Older disabled.",
        note:
          "The pagination-boundary fixture supplies the count; its direction is mirrored to show the opposite edge without inventing records.",
        attributes: %{
          shown: boundary.shown,
          match_count: boundary.match_count,
          has_older: false,
          has_newer: true,
          label: "Audit change pagination"
        }
      },
      %Variation{
        id: :newer_boundary,
        description: "Pager at the newest page boundary with Newer disabled.",
        note:
          "Uses the existing pagination-boundary fixture with its recorded Older-available and Newer-unavailable direction.",
        attributes: %{
          shown: boundary.shown,
          match_count: boundary.match_count,
          has_older: boundary.has_older,
          has_newer: boundary.has_newer,
          label: "Audit change pagination"
        }
      }
    ]
  end
end
