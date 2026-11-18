defmodule ThreadlinePhoenixWeb.Storybook.Components.Overlays.ToastStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Toast component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `UI.Overlay.toast/1` with info, warning, error, and
        long-message content. The warning retains the fixture's exact stale timestamp.

        Fixture provenance: `Fixtures.sample("stale")` and `Fixtures.sample("long_string")`.
        The preview container establishes a local containing block for the fixed toast so it stays
        within this story's sample. The Close control dismisses only the local preview; it does not
        establish a host notification or lifecycle.
        """)
    }
  end

  def function, do: &UI.Overlay.toast/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme="dark" style="transform: translateZ(0); min-height: 16rem;">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    stale = Fixtures.sample("stale")
    long_message = Fixtures.sample("long_string")

    [
      %Variation{
        id: :info,
        description: "Informational toast confirming an audit action is ready.",
        note: "Static sample; it does not follow a mounted operation or action result.",
        attributes: %{id: "toast-story-single-info", kind: "info", title: "Audit action ready"},
        slots: ["The audit transaction is ready to review."]
      },
      %Variation{
        id: :warning,
        description: "Warning toast for a stale Timeline refresh.",
        note: "Uses the stale fixture's exact UTC timestamp; no refresh request runs here.",
        attributes: %{
          id: "toast-story-single-warning",
          kind: "warning",
          title: "Timeline stale"
        },
        slots: [
          "Could not refresh - showing last known Timeline entries from #{stale.as_of}. Retry."
        ]
      },
      %Variation{
        id: :error,
        description: "Error toast with a clear retry and logging next step.",
        note: "Static error content; the retry guidance does not trigger a host request.",
        attributes: %{id: "toast-story-single-error", kind: "error", title: "Export failed"},
        slots: ["The Evidence export could not be prepared. Retry, then check operator logs."]
      },
      %Variation{
        id: :long_message,
        description: "Long audit summary wraps inside the contained fixed toast.",
        note: "Uses the complete long_string fixture to check narrow preview wrapping.",
        attributes: %{id: "toast-story-single-long-message", kind: "info", title: "Audit context"},
        slots: [long_message]
      }
    ]
  end
end
