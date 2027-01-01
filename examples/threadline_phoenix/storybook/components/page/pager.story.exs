defmodule ThreadlinePhoenixWeb.Storybook.Components.Page.PagerStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias Phoenix.LiveView.JS
  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    nil
  end

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Pager component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        The pager shows the current result count and the available directions in time.
        Actor activity has no total, so it shows only the count on the page.
        """)
    }
  end

  def function, do: &UI.Page.pager/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" surface="transparent" class="tl-storybook-layout-row">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    zero = Fixtures.sample("zero_count")
    boundary = Fixtures.sample("pagination_boundary")
    one_page_total = length(Fixtures.acme_4521_transaction().changes)
    preview_click = JS.dispatch("tl:preview-page")

    [
      %Variation{
        id: :zero,
        description: "No matching changes",
        attributes: %{
          shown: zero.count,
          match_count: zero.count,
          label: "Audit change pagination"
        }
      },
      %Variation{
        id: :one,
        description: "Load older changes",
        attributes: %{
          shown: 1,
          match_count: one_page_total,
          has_older: true,
          has_newer: false,
          older_event: preview_click,
          newer_event: nil,
          label: "Audit change pagination"
        }
      },
      %Variation{
        id: :many,
        description: "Large result count",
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
        description: "Oldest results",
        attributes: %{
          shown: boundary.shown,
          match_count: boundary.match_count,
          has_older: false,
          has_newer: true,
          older_event: preview_click,
          newer_event: preview_click,
          label: "Audit change pagination"
        }
      },
      %Variation{
        id: :newer_boundary,
        description: "Newest results",
        attributes: %{
          shown: boundary.shown,
          match_count: boundary.match_count,
          has_older: boundary.has_older,
          has_newer: boundary.has_newer,
          older_event: preview_click,
          newer_event: preview_click,
          label: "Audit change pagination"
        }
      },
      %Variation{
        id: :actor_single_page,
        description: "Actor activity on one page",
        attributes: %{
          shown: one_page_total,
          match_count: nil,
          has_older: false,
          has_newer: false,
          older_event: preview_click,
          newer_event: preview_click,
          label: "Actor activity pagination"
        }
      }
    ]
  end
end
