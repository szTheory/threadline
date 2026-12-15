defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.RefStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    nil
  end

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Reference component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        Click a reference to copy its complete value.
        """)
    }
  end

  def function, do: &UI.Display.ref/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" surface="transparent" class="tl-storybook-reference">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    refs = Fixtures.replydock_correlation_refs()
    null_fields = Fixtures.sample("null_fields")

    [
      %Variation{
        id: :ordinary,
        description: "ReplyDock request ID",
        attributes: %{
          value: refs.ordinary,
          kind: "correlation",
          inline: true,
          copy_label: "Copy request or job ID"
        }
      },
      %Variation{
        id: :long_id,
        description: "Long request or job ID",
        attributes: %{
          value: refs.long,
          kind: "correlation",
          inline: true,
          copy_label: "Copy request or job ID"
        }
      },
      %Variation{
        id: :non_ascii,
        description: "Unicode reference",
        attributes: %{
          value: refs.non_ascii,
          kind: "correlation",
          inline: true,
          copy_label: "Copy request or job ID"
        }
      },
      %Variation{
        id: :null_value,
        description: "Null previous value",
        attributes: %{
          value: null_fields.previous,
          kind: "correlation",
          inline: true,
          copy_label: "Copy previous Audit Change value"
        }
      }
    ]
  end
end
