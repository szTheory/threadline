defmodule ThreadlinePhoenixWeb.Storybook.Components.Page.ShellStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.Coverage.Snapshot
  alias Threadline.OperatorSurface.UI

  def doc do
    nil
  end

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Page Shell component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        `Threadline.OperatorSurface.UI.Page.shell/1` is the frame every screen sits in: the
        [header and navigation](/dev/storybook/components/page/surface_header), the reconnect
        notice and the main region. The page title inside is a
        [Page Header](/dev/storybook/components/page/page_header). Coverage is built with
        `Snapshot.from_coverage/2` from fictional ReplyDock table names. These previews do not
        navigate or save a display choice.
        """)
    }
  end

  def function, do: &UI.Page.shell/1

  # The shell brings its own `.threadline-ui` root, so it takes no preview
  # wrapper. The frame is the one screen previews use.
  def template do
    """
    <div data-threadline-screen-preview="true" data-threadline-static-preview="true" class="psb-shell-screen">
      <.psb-variation />
    </div>
    """
  end

  def variations do
    [
      shell(
        :with_navigation,
        "With the header and navigation",
        "Timeline",
        Map.merge(navigation(), %{
          current: :timeline,
          coverage_enabled: true,
          policy_enabled: true,
          evidence_enabled: true,
          exports_enabled: true
        })
      ),
      shell(
        :without_navigation,
        "Without a base path, so no header or navigation",
        "Results",
        %{}
      ),
      shell(
        :read_only_support,
        "Read-only support access",
        "Timeline",
        Map.merge(navigation(), %{
          current: :timeline,
          scoped: true,
          scope: %{access: :support_read_only}
        })
      ),
      shell(
        :local_time,
        "Times shown in the reader’s time zone",
        "Timeline",
        Map.merge(navigation(), %{current: :timeline, time: "local"})
      )
    ]
  end

  defp navigation do
    %{
      base_path: "/audit",
      coverage:
        Snapshot.from_coverage(
          [{:covered, "memberships"}, {:covered, "tickets"}, {:covered, "users"}],
          last_checked_at: ~U[2026-05-27 12:00:00Z]
        )
    }
  end

  # The themes are set as `operator_screen` sets them: the preview follows
  # Storybook, and the header's display choice stays on Dark.
  defp shell(id, description, title, extra) do
    attributes = %{
      theme: "storybook",
      header_theme: "dark",
      theme_mode: "storybook",
      time: "utc",
      static_preview: true,
      id_prefix: "page-shell-" <> String.replace(to_string(id), "_", "-")
    }

    %Variation{
      id: id,
      description: description,
      attributes: Map.merge(attributes, extra),
      slots: [~s|<Threadline.OperatorSurface.UI.Page.page_header title="#{title}" />|]
    }
  end
end
