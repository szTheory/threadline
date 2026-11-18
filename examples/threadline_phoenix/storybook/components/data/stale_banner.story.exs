defmodule ThreadlinePhoenixWeb.Storybook.Components.Data.StaleBannerStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Stale Banner component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `UI.Data.stale_banner/1` with the ordinary
        stale Timeline fixture and its long object-label boundary.

        Fixture provenance: `Fixtures.sample("stale")` and `Fixtures.sample("long_string")`.
        This static warning does not report a live refresh or establish source freshness.
        """)
    }
  end

  def function, do: &UI.Data.stale_banner/1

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
    stale = Fixtures.sample("stale")

    [
      %Variation{
        id: :ordinary,
        description: "Last-known Timeline data with the fixed stale timestamp.",
        note: "Uses the existing ordinary stale fixture and its Timeline label.",
        attributes: %{
          id: "stale-banner-story-single-ordinary",
          as_of: stale.as_of,
          object_label: stale.object_label
        }
      },
      %Variation{
        id: :long_object_label,
        description: "The stale warning wraps a long Audit Transaction summary label.",
        note: "Keeps the complete long_string fixture visible without implying a live refresh.",
        attributes: %{
          id: "stale-banner-story-single-long-object-label",
          as_of: stale.as_of,
          object_label: Fixtures.sample("long_string")
        }
      }
    ]
  end
end
