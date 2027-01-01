defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.ValueStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.{Presentation, UI}
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    nil
  end

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Value component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        `Threadline.OperatorSurface.UI.Display.value/1` shows one captured value. Every token
        here comes from `Presentation.value_token/1` or `Presentation.change_value_token/2`,
        as on the mounted screens. The long reply comes from `Fixtures.sample/1`.
        """)
    }
  end

  def function, do: &UI.Display.value/1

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
    replied_at = ~U[2026-05-26 14:30:00Z]

    return_label = %{"carrier" => "Yamato", "city" => "東京", "status" => "requested"}

    [
      variation(:text, "A short text value", "ticket status", token("Replacement sent")),
      variation(
        :long_text,
        "A long reply, shortened with the full text underneath",
        "reply body",
        token(Fixtures.sample("long_string"))
      ),
      variation(:number, "A number", "reply count", token(3)),
      variation(:no_value, "Nothing recorded", "closed at", token(nil)),
      variation(:time, "A time, with the exact one underneath", "replied at", token(replied_at)),
      variation(
        :time_with_tooltip,
        "The exact time on hover and focus",
        "captured at",
        token(replied_at),
        %{tooltip_id: "story-value-captured-at"}
      ),
      variation(:structured, "Structured data", "return label", token(return_label)),
      variation(
        :redacted,
        "Hidden by an audit field rule",
        "customer email",
        token("[REDACTED]")
      ),
      variation(
        :omitted,
        "No earlier value captured",
        "status before",
        Presentation.change_value_token(%{}, :before)
      ),
      variation(
        :absent,
        "No later value captured",
        "status after",
        Presentation.change_value_token(%{}, :after)
      )
    ]
  end

  defp token(value), do: Presentation.value_token(value)

  # Mounted screens offer what `copyable_value/1` allows, and nothing else.
  defp variation(id, description, label, token, extra \\ %{}) do
    attributes = %{token: token, label: label, copy_value: Presentation.copyable_value(token)}

    %Variation{id: id, description: description, attributes: Map.merge(attributes, extra)}
  end
end
