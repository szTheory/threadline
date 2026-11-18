defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.AvatarStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  @embedded_avatar "data:image/svg+xml,%3Csvg%20xmlns%3D%22http%3A%2F%2Fwww.w3.org%2F2000%2Fsvg%22%20width%3D%2248%22%20height%3D%2248%22%20viewBox%3D%220%200%2048%2048%22%3E%3Ccircle%20cx%3D%2224%22%20cy%3D%2224%22%20r%3D%2224%22%20fill%3D%22%234781E6%22%2F%3E%3C%2Fsvg%3E"

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Avatar component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `Threadline.OperatorSurface.UI.Display.avatar/1`
        with a deterministic, single-color embedded SVG placeholder.

        The default empty alt is decorative. The named variation uses descriptive alt text; no
        remote image request is made.

        The examples render a local fixture image and do not load host profile data.
        """)
    }
  end

  def function, do: &UI.Display.avatar/1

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
    [
      %Variation{
        id: :default,
        description: "Decorative avatar with an empty alt attribute.",
        note:
          "Reuses the embedded circular placeholder; empty alt keeps this decorative image out of the accessibility tree.",
        attributes: %{src: @embedded_avatar, alt: ""}
      },
      %Variation{
        id: :descriptive_alt,
        description: "Avatar with descriptive alternative text.",
        note:
          "Reuses the embedded circular placeholder; the alternative text identifies it as a placeholder.",
        attributes: %{src: @embedded_avatar, alt: "Support operator avatar placeholder"}
      }
    ]
  end
end
