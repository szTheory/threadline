defmodule ThreadlinePhoenixWeb.Storybook.Components.Page.PageHeaderStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Page Header component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render `Threadline.OperatorSurface.UI.Page.page_header/1` with a title,
        an unbound production action, and the existing long-string fixture.

        Fixture provenance: `ThreadlinePhoenixWeb.Storybook.Fixtures.sample("long_string")`.
        The static heading and action do not establish mounted navigation or authorization.
        """)
    }
  end

  def function, do: &UI.Page.page_header/1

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
    long_title = Fixtures.sample("long_string")

    [
      %Variation{
        id: :title_only,
        description: "Page Header with only its required page title.",
        note:
          "The heading is the production component's single h1; the Storybook shell owns the surrounding documentation.",
        attributes: %{title: "Audit Transaction #4521"}
      },
      %Variation{
        id: :with_actions,
        description: "Page Header with an unbound primary action.",
        note:
          "The action uses the production Button component and remains an inert static preview.",
        attributes: %{title: "Audit Transaction #4521"},
        slots: [
          "<:actions><Threadline.OperatorSurface.UI.Actions.button id=\"page-header-story-with-actions-open\" variant=\"primary\">Open Audit Transaction</Threadline.OperatorSurface.UI.Actions.button></:actions>"
        ]
      },
      %Variation{
        id: :long_title,
        description: "Page Header with the existing long audit summary as its title.",
        note:
          "The complete sentence comes from the long_string fixture and should wrap at narrow widths.",
        attributes: %{title: long_title}
      }
    ]
  end
end
