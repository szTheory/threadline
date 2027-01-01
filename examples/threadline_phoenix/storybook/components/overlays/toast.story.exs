defmodule ThreadlinePhoenixWeb.Storybook.Components.Overlays.ToastStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc, do: nil

  def source_doc do
    """
    [Clipboard feedback](/dev/storybook/groups/clipboard_feedback) shows the confirmation
    pinned open and after copying a value.
    [Toast notifications](/dev/storybook/groups/toast_notifications#two-notifications) shows
    two distinct messages arriving in the same corner.
    """
  end

  def function, do: &UI.Overlay.toast/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" class="tl-storybook-toast">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    stale = Fixtures.sample("stale")

    [
      %Variation{
        id: :info,
        description: "Information",
        attributes: %{
          id: "toast-story-single-info",
          kind: "info",
          title: "Audit transaction ready"
        },
        slots: ["Open the transaction to review its row changes."]
      },
      %Variation{
        id: :success,
        description: "Success",
        attributes: %{
          id: "toast-story-single-success",
          kind: "success",
          title: "Export ready"
        },
        slots: ["Download the file from Exports."]
      },
      %Variation{
        id: :warning,
        description: "Warning",
        attributes: %{
          id: "toast-story-single-warning",
          kind: "warning",
          title: "Timeline couldn’t refresh"
        },
        slots: ["Showing changes as of #{stale.as_of}."]
      },
      %Variation{
        id: :error,
        description: "Error",
        attributes: %{id: "toast-story-single-error", kind: "error", title: "Export failed"},
        slots: ["Reopen the source search and try the export again."]
      },
      %Variation{
        id: :long_message,
        description: "Long message",
        attributes: %{
          id: "toast-story-single-long-message",
          kind: "info",
          title: "Audit context"
        },
        slots: [Fixtures.sample("long_string")]
      },
      %Variation{
        id: :no_title,
        description: "A message with no title",
        attributes: %{id: "toast-story-single-no-title", kind: "success"},
        slots: ["Copied to clipboard"]
      }
    ]
  end
end
