defmodule ThreadlinePhoenixWeb.Storybook.Components.Page.PageHeaderStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    nil
  end

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Page Header component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        Use a short page title. Place descriptions and related actions below it.

        Give each screen one main heading. Use the section heading for a distinct
        group of content, row headings for individual records, and quieter text for
        identifiers and timestamps. See the [Acme transaction screen](/dev/storybook/screens/transactions/acme_4521_excerpt)
        for these roles together.
        """)
    }
  end

  def function, do: &UI.Page.page_header/1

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
    [
      %Variation{
        id: :title_only,
        description: "Evidence",
        attributes: %{title: "Evidence"}
      },
      %Variation{
        id: :with_actions,
        description: "Coverage with a refresh action",
        attributes: %{title: "Audit coverage"},
        slots: [
          "<:lede>Selected-schema audit readiness and table-level capture gaps.</:lede>",
          ~S'<:actions><Threadline.OperatorSurface.UI.Actions.button icon={:refresh}>Refresh coverage</Threadline.OperatorSurface.UI.Actions.button></:actions>'
        ]
      }
    ]
  end
end
