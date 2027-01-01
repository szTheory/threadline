defmodule ThreadlinePhoenixWeb.Storybook.Components.Data.DataStateStory do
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
      header: MarkdownRenderer.markdown_to_html("Data State component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        `Threadline.OperatorSurface.UI.Data.data_state/1` turns a typed reason into its own
        icon, role and words, so that missing access never reads as missing data. It writes all
        the text shown here. A reason it does not know falls back to the error state. No screen
        mounts it yet. This page needs no fixture data.
        """)
    }
  end

  def function, do: &UI.Data.data_state/1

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

  # The two variations that take focus come first, so opening the page does not jump.
  def variations do
    [
      %Variation{
        id: :unauthorized,
        description: "Access the account does not have",
        attributes: %{reason: :unauthorized}
      },
      %Variation{
        id: :other_reason,
        description: "A failure with no reason of its own",
        attributes: %{reason: :timed_out}
      },
      %Variation{
        id: :loading,
        description: "Still loading",
        attributes: %{reason: :loading}
      },
      %Variation{
        id: :no_data,
        description: "Filters that match nothing",
        attributes: %{reason: :no_data}
      },
      %Variation{
        id: :source_down,
        description: "The audit database cannot be reached",
        attributes: %{reason: :source_down}
      },
      %Variation{
        id: :redacted,
        description: "A value hidden by an audit field rule",
        attributes: %{reason: :redacted}
      },
      %Variation{
        id: :pruned,
        description: "Deleted by cleanup",
        attributes: %{reason: :pruned}
      },
      %Variation{
        id: :pruned_on_a_date,
        description: "Deleted by cleanup on a known date",
        attributes: %{reason: :pruned, as_of: "2026-05-26"}
      }
    ]
  end
end
