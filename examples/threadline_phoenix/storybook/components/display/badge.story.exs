defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.BadgeStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.Presentation
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    nil
  end

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Badge component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `Threadline.OperatorSurface.UI.Display.badge/1`
        with short labels. The visible text names the state and color reinforces it.
        Use nearby text for explanations and recovery steps. Static badges show fixed labels.
        Host state and authorization remain owned by mounted screens.
        """)
    }
  end

  def function, do: &UI.Display.badge/1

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
      {:info, "Audit cleanup in progress", Presentation.status_label(:running)},
      {:warning, "Deployed redaction policy unavailable", "Could not inspect"},
      {:danger, "Table that is not covered", "Not covered"},
      {:success, "Audit cleanup completed", Presentation.status_label(:completed)},
      {:accent, "Correlation label", "Correlated"},
      {:muted, "Coverage summary", "public: Ready"},
      {:neutral, "Table gap that is expected", Presentation.status_label(:expected_uncovered)}
    ]
    |> Enum.map(fn {variant, description, label} ->
      %Variation{
        id: variant,
        description: description,
        attributes: %{variant: Atom.to_string(variant)},
        slots: [label]
      }
    end)
  end
end
