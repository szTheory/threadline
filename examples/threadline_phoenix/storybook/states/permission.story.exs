defmodule ThreadlinePhoenixWeb.Storybook.States.PermissionStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Permission semantic state"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render `UI.Data.data_state/1` with `reason: :unauthorized`. The
        production renderer preserves alert semantics and names the missing capability.
        This static example does not simulate an authorization decision.

        Fixture provenance: `Fixtures.sample("permission_denied").capability` and a longer
        capability label derived from that fixture value.
        """)
    }
  end

  def function, do: &UI.Data.data_state/1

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
    permission = Fixtures.sample("permission_denied")

    [
      %Variation{
        id: :audit_read_required,
        description: "The ordinary permission state names its missing audit:read capability.",
        note: "Uses the existing permission fixture and does not make an access check.",
        attributes: %{
          id: "permission-story-single-audit-read-required",
          reason: :unauthorized,
          capability: permission.capability
        }
      },
      %Variation{
        id: :long_capability,
        description: "A long capability label remains visible inside the alert copy.",
        note:
          "Extends the permission fixture value to inspect wrapping; no authorization is run.",
        attributes: %{
          id: "permission-story-single-long-capability",
          reason: :unauthorized,
          capability: permission.capability <> ":organization:ticket-history:evidence-export"
        }
      }
    ]
  end
end
