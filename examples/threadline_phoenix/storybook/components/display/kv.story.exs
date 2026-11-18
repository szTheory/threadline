defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.KvStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Key Value component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `Threadline.OperatorSurface.UI.Display.kv/1` with
        ordinary, null-field, timezone-boundary, and long-value examples.

        Fixture provenance: null, timezone, long, and non-ASCII values come from
        `ThreadlinePhoenixWeb.Storybook.Fixtures`; ordinary values are fixed audit labels.

        The static values illustrate formatting only; they do not read host records.

        The null-field example spells the missing value as `null` and keeps an empty string as a
        separate value. The timezone example preserves both the UTC and America/New_York text.
        """)
    }
  end

  def function, do: &UI.Display.kv/1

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
    null_fields = Fixtures.sample("null_fields")
    timezone = Fixtures.sample("timezone_boundary")

    [
      %Variation{
        id: :populated,
        description: "Populated key/value metadata for an ordinary audit change.",
        note: "Fixed labels keep the production definition-list layout easy to inspect.",
        slots: [
          "<:item key=\"Audit Action\">ticket.reopened</:item>",
          "<:item key=\"Actor\">support.operator@example.invalid</:item>",
          "<:item key=\"Subject\">ticket:4521</:item>"
        ]
      },
      %Variation{
        id: :null_fields,
        description: "Null and empty values remain visibly distinct.",
        note:
          "The null marker represents null_fields.previous; the adjacent empty value is an empty string.",
        slots: [
          "<:item key=\"Previous value\"><code>null</code></:item>",
          "<:item key=\"Current value\">#{null_fields.current}</:item>",
          "<:item key=\"Empty string\"><code></code></:item>"
        ]
      },
      %Variation{
        id: :timezone_boundary,
        description: "UTC capture time and its local New York representation.",
        note:
          "Both strings come from the existing timezone_boundary fixture and retain their offsets.",
        slots: [
          "<:item key=\"Captured at (UTC)\"><code>#{timezone.utc}</code></:item>",
          "<:item key=\"Local time\"><code>#{timezone.local}</code></:item>"
        ]
      },
      %Variation{
        id: :long_values,
        description: "Long and non-ASCII metadata values at narrow widths.",
        note: "Uses the exact long_string and non_ascii fixtures; values are not shortened.",
        slots: [
          "<:item key=\"Audit summary\">#{Fixtures.sample("long_string")}</:item>",
          "<:item key=\"Actor and reason\">#{Fixtures.sample("non_ascii")}</:item>"
        ]
      }
    ]
  end
end
