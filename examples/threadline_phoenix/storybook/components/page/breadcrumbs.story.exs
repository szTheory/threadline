defmodule ThreadlinePhoenixWeb.Storybook.Components.Page.BreadcrumbsStory do
  use PhoenixStorybook.Story, :component

  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc, do: nil

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Breadcrumbs component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        Breadcrumbs show where the current page sits in the investigation. Earlier locations are
        links; the current page is plain text and announced as the current page. Long table names
        can wrap at narrow widths without making the trail look like another navigation menu.
        """)
    }
  end

  def function, do: &UI.Page.breadcrumbs/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" surface="transparent">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    [
      %Variation{
        id: :transaction,
        description: "Return from a transaction to the filtered Timeline.",
        attributes: %{
          crumbs: [
            %{label: "Timeline", href: "/audit/timeline?correlation_id=walk-acme-4521-close"},
            %{label: "Transaction"}
          ]
        }
      },
      %Variation{
        id: :long_current_location,
        description: "A long table name wraps while the current page remains unlinked.",
        attributes: %{
          crumbs: [
            %{label: "Timeline", href: "/audit/timeline"},
            %{
              label: "Transaction",
              href: "/audit/transactions/4f8354b3-451a-49e9-b451-f397a5de6650"
            },
            %{label: "Row history: customer_support_ticket_replies_archive"}
          ]
        }
      },
      %Variation{
        id: :single_page,
        description: "A single location has no separator or back link.",
        attributes: %{crumbs: [%{label: "Timeline", href: "/audit/timeline"}]}
      }
    ]
  end
end
