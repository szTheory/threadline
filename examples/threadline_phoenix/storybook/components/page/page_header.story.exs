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
        A welcome heading uses the larger size. A record page can show its location
        trail above the heading and the time of the last check below it.

        Give each screen one main heading. Use the section heading for a distinct
        group of content, row headings for individual records, and quieter text for
        identifiers and timestamps. See the [Acme transaction screen](/dev/storybook/screens/transactions/reply_and_close)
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
        description: "Results",
        attributes: %{title: "Results"}
      },
      %Variation{
        id: :with_actions,
        description: "Coverage with a check action",
        attributes: %{title: "Audit coverage"},
        slots: [
          "<:lede>Selected-schema audit readiness and table-level capture gaps.</:lede>",
          ~S'<:actions><Threadline.OperatorSurface.UI.Actions.button icon={:refresh}>Check again</Threadline.OperatorSurface.UI.Actions.button></:actions>'
        ]
      },
      %Variation{
        id: :display,
        description: "Larger welcome heading",
        attributes: %{title: "Find what changed", variant: "display"},
        slots: ["<:lede>Search captured changes by table, actor, or request or job ID.</:lede>"]
      },
      %Variation{
        id: :with_trail,
        description: "Record history with its location trail",
        attributes: %{
          breadcrumbs: [
            %{label: "Timeline", href: "/dev/storybook/screens/timeline/busy_shift"},
            %{label: "Row history"}
          ]
        },
        slots: [
          "<:heading>History for ticket <code>#4521</code></:heading>",
          "<:lede>Review each captured change to this record, newest first.</:lede>",
          "<:meta>Last checked Jun 27, 1:12 AM UTC</:meta>",
          ~S'<Threadline.OperatorSurface.UI.Display.badge variant="accent">Correlated</Threadline.OperatorSurface.UI.Display.badge>'
        ]
      }
    ]
  end
end
