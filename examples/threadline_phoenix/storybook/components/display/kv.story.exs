defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.KvStory do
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
      header: MarkdownRenderer.markdown_to_html("Key Value component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        Record details keep each label with its value as the view narrows.
        """)
    }
  end

  def function, do: &UI.Display.kv/1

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

  def variations do
    ticket = Fixtures.acme_4521_transaction()
    null_fields = Fixtures.sample("null_fields")
    timezone = Fixtures.sample("timezone_boundary")

    [
      %Variation{
        id: :populated,
        description: "ReplyDock ticket details",
        slots: [
          ~s(<:item key="Audit Action"><code>#{ticket.audit_action}</code></:item>),
          ~s(<:item key="User"><code>#{ticket.actor}</code></:item>),
          ~s(<:item key="Subject"><code>ticket:4521</code></:item>)
        ]
      },
      %Variation{
        id: :null_fields,
        description: "Null and empty values remain visibly distinct.",
        slots: [
          "<:item key=\"Previous value\"><code>null</code></:item>",
          "<:item key=\"Current value\">#{null_fields.current}</:item>",
          "<:item key=\"Empty string\"><code></code></:item>"
        ]
      },
      %Variation{
        id: :timezone_boundary,
        description: "UTC capture time and its local New York representation.",
        slots: [
          "<:item key=\"Captured at (UTC)\"><code>#{timezone.utc}</code></:item>",
          "<:item key=\"Local time\"><code>#{timezone.local}</code></:item>"
        ]
      },
      %Variation{
        id: :long_values,
        description: "Long and non-ASCII metadata values at narrow widths.",
        slots: [
          "<:item key=\"Audit summary\">#{Fixtures.sample("long_string")}</:item>",
          "<:item key=\"Actor and reason\">#{Fixtures.sample("non_ascii")}</:item>"
        ]
      }
    ]
  end
end
