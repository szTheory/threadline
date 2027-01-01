defmodule ThreadlinePhoenixWeb.Storybook.Components.Data.EmptyStateStory do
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
      header: MarkdownRenderer.markdown_to_html("Empty State component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        `Threadline.OperatorSurface.UI.Data.empty_state/1` with every variant it declares.
        Some variants no screen uses yet, and some differ only by icon and role. The words
        are the ones the mounted screens use. This page needs no fixture data.
        """)
    }
  end

  def function, do: &UI.Data.empty_state/1

  def aliases, do: [Threadline.OperatorSurface.UI]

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

  # The variation that takes focus comes first, so opening the page does not jump.
  def variations do
    [
      %Variation{
        id: :error,
        description: "A request that failed",
        attributes: %{
          variant: "error",
          role: "alert",
          icon: :warning,
          focus_heading: true,
          heading_id: "story-empty-state-error-heading"
        },
        slots: [
          "<:title>Couldn’t load changes</:title>",
          "Your filters are still applied.",
          action("Retry search")
        ]
      },
      %Variation{
        id: :no_variant,
        description: "Only a sentence",
        slots: [
          "This row snapshot did not exist at the selected time. Choose a later point in row history."
        ]
      },
      %Variation{
        id: :never,
        description: "No export started yet",
        attributes: %{variant: "never", role: "status", icon: :history},
        slots: [
          "<:title>No export jobs</:title>",
          "Start an export from Timeline to see its status here.",
          action("Open Timeline")
        ]
      },
      %Variation{
        id: :no_data,
        description: "A time window with nothing in it",
        attributes: %{variant: "no_data", role: "status", icon: :funnel},
        slots: [
          "<:title>No actor activity in this window</:title>",
          "No transactions or actions are linked to this actor in the selected time window.",
          action("Widen to 30 days")
        ]
      },
      %Variation{
        id: :permission,
        description: "Access the account does not have",
        attributes: %{variant: "permission", role: "alert", icon: :lock},
        slots: [
          "<:title>You do not have access to this audit data</:title>",
          "The audit data exists; your account needs <code>audit:read</code>."
        ]
      },
      %Variation{
        id: :unavailable,
        description: "The audit database cannot be reached",
        attributes: %{variant: "unavailable", role: "alert", icon: :cloud_off},
        slots: [
          "<:title>Audit data is temporarily unavailable</:title>",
          "This is not a permissions issue. Retry. If it fails again, check your application's logs."
        ]
      },
      %Variation{
        id: :unsupported,
        description: "A feature the app has not turned on",
        attributes: %{variant: "unsupported", role: "status", icon: :info},
        slots: [
          "<:title>Coverage isn’t turned on</:title>",
          "Your app hasn’t enabled Coverage. Run the coverage check in your app."
        ]
      }
    ]
  end

  defp action(label),
    do: "<:actions><UI.Actions.button>#{label}</UI.Actions.button></:actions>"
end
