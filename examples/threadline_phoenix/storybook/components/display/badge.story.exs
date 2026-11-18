defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.BadgeStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Badge component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `Threadline.OperatorSurface.UI.Display.badge/1`
        with deterministic status labels and the shared `ThreadlinePhoenixWeb.Storybook.Fixtures`.

        The visible word names each state; color adds a cue. Static badges show fixed labels.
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
    <.threadline_preview theme="dark">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    badge = Fixtures.component_assigns("primitives").badge
    long_text = Enum.join([Fixtures.sample("long_string"), Fixtures.sample("non_ascii")], " · ")

    variants = [
      {:info, "info", "Informational badge with a word label and signal dot."},
      {:warning, "warning", "Warning badge with a word label and warning signal."},
      {:danger, "danger", "Danger badge with a word label and danger signal."},
      {:success, "success", "Success badge with a word label and success signal."},
      {:accent, "accent", "Accent badge with a visible word and accent treatment."},
      {:muted, "muted", "Muted badge with a visible word and quiet treatment."},
      {:neutral, "neutral", "Neutral badge with a visible word and neutral treatment."}
    ]

    variant_stories =
      Enum.map(variants, fn {id, variant, description} ->
        %Variation{
          id: id,
          description: description,
          note:
            if variant in badge.variants do
              "This production variant is included in the existing primitives fixture; the visible label names the state."
            else
              "This additional variant is supported by the production component API; the visible label names the state."
            end,
          attributes: %{variant: variant},
          slots: [variant]
        }
      end)

    variant_stories ++
      [
        %Variation{
          id: :long_text,
          description: "Long status label with non-ASCII text at narrow widths.",
          note:
            "Combines the existing long_string and non_ascii fixtures to inspect wrapping without changing the label's meaning.",
          attributes: %{variant: "warning"},
          slots: [long_text]
        }
      ]
  end
end
