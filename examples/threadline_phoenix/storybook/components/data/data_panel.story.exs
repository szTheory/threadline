defmodule ThreadlinePhoenixWeb.Storybook.Components.Data.DataPanelStory do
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
      header: MarkdownRenderer.markdown_to_html("Data Panel component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `UI.Data.data_panel/1` in populated, loading,
        first-run empty, filter no-data, error, permission, unavailable, and stale states. The
        populated data slot and pager render only when the state supports them; loading retains
        its status and busy semantics.

        Fixture provenance: `Fixtures.sample("pagination_boundary")` and
        `Fixtures.sample("stale")`. Each preview uses fixed data and does not issue a database
        read, refresh a source, or establish mounted authorization.
        """)
    }
  end

  def function, do: &UI.Data.data_panel/1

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
    boundary = Fixtures.sample("pagination_boundary")
    stale = Fixtures.sample("stale")

    [
      %Variation{
        id: :populated,
        description: "Populated data region with its data content and matching pager.",
        attributes: %{id: "data-panel-story-single-populated", state: :ok},
        slots: [data_slot(), pager_slot(boundary)]
      },
      %Variation{
        id: :loading,
        description: "Loading data",
        attributes: %{id: "data-panel-story-single-loading", state: :loading},
        slots: [data_slot()]
      },
      %Variation{
        id: :empty,
        description: "First-run empty region before any Audit Changes are captured.",
        attributes: %{id: "data-panel-story-single-empty", state: :empty},
        slots: [data_slot()]
      },
      %Variation{
        id: :error,
        description: "Data couldn’t load",
        attributes: %{id: "data-panel-story-single-error", state: :error},
        slots: [data_slot()]
      },
      %Variation{
        id: :stale,
        description: "Last-known data remains visible with its stale timestamp and pager.",
        attributes: %{
          id: "data-panel-story-single-stale",
          state: :ok,
          as_of: stale.as_of
        },
        slots: [data_slot(), pager_slot(boundary)]
      },
      %Variation{
        id: :no_data,
        description: "No matching changes for the current filters.",
        attributes: %{id: "data-panel-story-single-no-data", state: :no_data}
      },
      %Variation{
        id: :permission,
        description: "Audit data exists but the viewer lacks the required capability.",
        attributes: %{
          id: "data-panel-story-single-permission",
          state: :permission,
          reason: :unauthorized
        }
      },
      %Variation{
        id: :unavailable,
        description: "The audit source is temporarily unavailable; recovery guidance is shown.",
        attributes: %{
          id: "data-panel-story-single-unavailable",
          state: :unavailable,
          reason: :source_down
        }
      }
    ]
  end

  defp data_slot do
    """
    <:data>
      <Threadline.OperatorSurface.UI.Display.kv>
        <:item key="Audit Action">ticket.reopened</:item>
        <:item key="Actor">maya.chen@replydock.example</:item>
      </Threadline.OperatorSurface.UI.Display.kv>
    </:data>
    """
  end

  defp pager_slot(boundary) do
    """
    <:pager>
      <Threadline.OperatorSurface.UI.Page.pager
        shown={#{boundary.shown}}
        match_count={#{boundary.match_count}}
        has_older={#{boundary.has_older}}
        has_newer={#{boundary.has_newer}}
        label="Data panel pagination"
      />
    </:pager>
    """
  end
end
