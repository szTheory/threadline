defmodule ThreadlinePhoenixWeb.Storybook.Components.Data.ErrorStateStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Error State component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `UI.Data.error_state/1` with its alert role,
        warning icon and focusable heading target.

        Fixture provenance: `Fixtures.sample("error")` and `Fixtures.sample("long_string")`.
        The preview does not run a request, retry a source, or move mounted focus.
        """)
    }
  end

  def function, do: &UI.Data.error_state/1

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
    error = Fixtures.sample("error")

    [
      %Variation{
        id: :generic_error,
        description: "Generic request failure with the production alert treatment.",
        note: "Uses the ordinary error fixture and its operator log next step.",
        attributes: %{id: "error-state-story-single-generic-error"},
        slots: ["<:title>#{error.title}</:title>", "Retry, then check #{error.logs_label}."]
      },
      %Variation{
        id: :long_error,
        description: "The alert preserves a complete long audit summary message.",
        note: "Uses the shared long_string fixture to inspect narrow wrapping.",
        attributes: %{id: "error-state-story-single-long-error"},
        slots: [
          "<:title>#{error.title}</:title>",
          "Retry, then check #{error.logs_label}. #{Fixtures.sample("long_string")}"
        ]
      }
    ]
  end
end
