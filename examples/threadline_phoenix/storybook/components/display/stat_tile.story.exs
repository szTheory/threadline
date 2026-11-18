defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.StatTileStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Stat Tile component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `Threadline.OperatorSurface.UI.Display.stat_tile/1`
        with counts from the deterministic zero-count and Export fixture sets.

        Fixture provenance: the values come from `ThreadlinePhoenixWeb.Storybook.Fixtures`.

        These counts describe static fixture records; they do not read the host database.

        The values show the number of fixture records represented in each example. The long-label
        variation reuses the existing long-string fixture; no records are added to create it.
        """)
    }
  end

  def function, do: &UI.Display.stat_tile/1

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
    zero = Fixtures.sample("zero_count").count
    one = Fixtures.operations_exports(:ordinary).jobs_count
    many = Fixtures.operations_exports(:many).jobs_count
    long_label = Fixtures.sample("long_string")
    long_value = Fixtures.component_assigns("primitives").stat_tile.value

    [
      %Variation{
        id: :zero,
        description: "Stat Tile with an accurate zero count.",
        note: "The count comes from the existing zero_count fixture.",
        attributes: %{label: "Audit Changes", value: Integer.to_string(zero), status: "info"}
      },
      %Variation{
        id: :one,
        description: "Stat Tile with the single job in the ordinary Export fixture.",
        note: "The value is the job count returned by Fixtures.operations_exports(:ordinary).",
        attributes: %{label: "Export jobs", value: Integer.to_string(one), status: "success"}
      },
      %Variation{
        id: :many,
        description: "Stat Tile with the five jobs in the many Export fixture.",
        note: "The value is the job count returned by Fixtures.operations_exports(:many).",
        attributes: %{label: "Export jobs", value: Integer.to_string(many), status: "warning"}
      },
      %Variation{
        id: :long_label,
        description: "Stat Tile with the existing long audit summary as its label.",
        note: "The long label and display value both come from existing deterministic fixtures.",
        attributes: %{label: long_label, value: long_value, status: "warning"}
      }
    ]
  end
end
