defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.AvatarStory do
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
      header: MarkdownRenderer.markdown_to_html("Avatar component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `Threadline.OperatorSurface.UI.Display.avatar/1`
        with local initials artwork. Named avatars show the same name on hover and focus.
        Decorative avatars may use empty alternative text when a name is visible nearby.
        """)
    }
  end

  def function, do: &UI.Display.avatar/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" surface="transparent">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    [
      %Variation{
        id: :default,
        description: "Decorative initials",
        attributes: %{src: initials("MC", "#E7ECF4", "#0F1728"), alt: ""}
      },
      %Variation{
        id: :descriptive_alt,
        description: "Maya Chen",
        attributes: %{
          src: initials("MC", "#1557C0", "#FFFFFF"),
          alt: "Maya Chen",
          tooltip_id: "avatar-maya-chen-name"
        }
      },
      %Variation{
        id: :slate,
        description: "Zoe Nunez",
        attributes: %{
          src: initials("ZN", "#23304A", "#D7DEEA"),
          alt: "Zoe Nunez",
          tooltip_id: "avatar-zoe-nunez-name"
        }
      }
    ]
  end

  defp initials(label, background, foreground) do
    svg = """
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 40">
      <rect width="40" height="40" fill="#{background}"/>
      <text x="20" y="20" text-anchor="middle" dominant-baseline="central"
            font-family="system-ui, sans-serif" font-size="13" font-weight="600"
            fill="#{foreground}">#{label}</text>
    </svg>
    """

    "data:image/svg+xml," <> URI.encode(svg, &URI.char_unreserved?/1)
  end
end
