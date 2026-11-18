defmodule ThreadlinePhoenixWeb.Storybook.States.UnavailableStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Unavailable semantic state"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render `UI.Data.data_state/1` with `reason: :source_down`. The
        production alert states this is not a permissions issue and directs operators to logs.

        Fixture provenance: `Fixtures.component_assigns("states").source_down` and
        `Fixtures.sample("long_string")`. The preview does not check source availability or auth.
        """)
    }
  end

  def function, do: &UI.Data.data_state/1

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
    source_down = Fixtures.component_assigns("states").source_down
    long_logs_label = "#{Fixtures.sample("long_string")} operator logs"

    [
      %Variation{
        id: :source_down,
        description: "Source-down alert names logs as the next operator step.",
        note:
          "Uses the existing source-down fixture and keeps this state distinct from permission.",
        attributes: %{
          id: "unavailable-story-single-source-down",
          reason: source_down.reason,
          logs_label: source_down.logs_label
        }
      },
      %Variation{
        id: :long_logs_label,
        description: "Long operator log context wraps without clipping the source-down alert.",
        note: "Extends the shared long_string sample as a static logs label; no request is run.",
        attributes: %{
          id: "unavailable-story-single-long-logs-label",
          reason: source_down.reason,
          logs_label: long_logs_label
        }
      }
    ]
  end
end
