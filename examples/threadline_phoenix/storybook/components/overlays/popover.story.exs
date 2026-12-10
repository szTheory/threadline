defmodule ThreadlinePhoenixWeb.Storybook.Components.Overlays.PopoverStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc, do: nil

  def function, do: &UI.Overlay.popover/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" class="tl-storybook-anchored">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    long_text = Fixtures.sample("long_string")
    unicode_text = Fixtures.sample("non_ascii")

    [
      %Variation{
        id: :closed,
        description: "Policy name",
        attributes: %{id: "popover-story-single-closed"},
        slots: [
          "<:trigger>Inspect policy</:trigger>",
          "<p>Retention policy: <code>retention.default</code></p>"
        ]
      },
      %Variation{
        id: :open_preview,
        description: "Retention details",
        attributes: %{id: "popover-story-single-open-preview"},
        slots: [
          "<:trigger>Retention details</:trigger>",
          "<p>Retention policy: <code>retention.default</code></p><p>Audit records are eligible for pruning after 90 days.</p>"
        ]
      },
      %Variation{
        id: :long_content,
        description: "Long text",
        attributes: %{id: "popover-story-single-long-content"},
        slots: [
          "<:trigger>Inspect long policy context</:trigger>",
          "<p>#{long_text}</p><p>#{unicode_text}</p>"
        ]
      }
    ]
  end
end
