defmodule ThreadlinePhoenixWeb.Storybook.Components.Page.UnsupportedViewStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.Components.UnsupportedView
  alias Threadline.OperatorSurface.Unsupported
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    nil
  end

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Unavailable View component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        `Threadline.OperatorSurface.Components.UnsupportedView.unsupported_view/1` takes the
        whole page when a screen cannot be shown. Every message and command here comes from
        `Threadline.OperatorSurface.Unsupported`, as on the mounted screens. The filter values in
        the export command are fictional ReplyDock values.
        """)
    }
  end

  def function, do: &UnsupportedView.unsupported_view/1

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
    filters = %{
      "table" => "ticket_replies",
      "from" => "2026-05-26T00:00",
      "to" => "2026-05-28T00:00"
    }

    [
      variation(
        :coverage_off,
        "Coverage is not turned on",
        Unsupported.descriptor(:coverage_unavailable)
      ),
      variation(
        :field_rules_off,
        "Audit field rules are not turned on",
        Unsupported.descriptor(:policy_redaction_unavailable)
      ),
      variation(
        :results_off,
        "Results are not turned on",
        Unsupported.descriptor(:evidence_unavailable)
      ),
      variation(
        :cleanup_off,
        "Audit cleanup is not turned on",
        Unsupported.descriptor(:retention_unavailable)
      ),
      variation(
        :export_access,
        "Export access needed",
        Unsupported.export_denied_descriptor()
      ),
      variation(
        :export_access_with_filters,
        "Export access needed, with the current filters in the command",
        Unsupported.export_denied_descriptor(filters)
      ),
      %Variation{
        id: :no_command,
        description: "No reason given and no command to offer",
        attributes: %{}
      },
      %Variation{
        id: :no_icon,
        description: "No icon above the title",
        attributes: %{icon: nil}
      }
    ]
  end

  defp variation(id, description, descriptor) do
    %Variation{id: id, description: description, attributes: %{descriptor: descriptor}}
  end
end
