defmodule ThreadlinePhoenixWeb.Storybook.Components.Page.ActiveFiltersStory do
  use PhoenixStorybook.Story, :component

  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.Live.TimelineLive.Filters
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc, do: nil

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Active filters component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        Applied filters are removable chips. Removing the time window returns to the default
        rolling 24 hours; removing an actor clears its kind and ID together. The examples are
        static and their controls do not change a Timeline query.
        """)
    }
  end

  def function, do: &Filters.active_filter_summary/1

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
    ordinary = Fixtures.acme_4521_transaction()

    [
      %Variation{
        id: :combined,
        description: "Request, table, actor, and explicit UTC window filters.",
        attributes: %{
          window: %{
            label: "1h",
            detail: "2026-05-26 14:00 UTC to 2026-05-26 15:00 UTC",
            title: "One hour"
          },
          filters_raw: %{
            "from" => "2026-05-26T14:00",
            "to" => "2026-05-26T15:00",
            "table" => "ticket_replies",
            "actor_kind" => "user",
            "actor_id" => ordinary.actor,
            "correlation_id" => ordinary.correlation
          },
          timeline_path: "/audit/timeline",
          static_preview: true
        }
      },
      %Variation{
        id: :default_window,
        description: "No explicit filters: the default 24-hour window has no remove control.",
        attributes: %{
          window: %{
            label: "Last 24h",
            detail: "Default rolling window",
            title: "Default rolling 24 hour window"
          },
          filters_raw: %{},
          timeline_path: "/audit/timeline",
          static_preview: true
        }
      },
      %Variation{
        id: :invalid_actor,
        description: "A requested actor kind without an ID can be removed as one filter.",
        attributes: %{
          window: %{
            label: "Not applied",
            detail: "Correct the filters before querying.",
            title: "These filters have not been applied."
          },
          filters_raw: %{
            "from" => "2026-05-26T14:00",
            "to" => "2026-05-26T15:00",
            "actor_kind" => "user"
          },
          query_invalid?: true,
          timeline_path: "/audit/timeline",
          static_preview: true
        }
      },
      %Variation{
        id: :long_request_id,
        description: "Long IDs wrap while the remove action remains reachable.",
        attributes: %{
          window: %{
            label: "1h",
            detail: "2026-05-26 14:00 UTC to 2026-05-26 15:00 UTC",
            title: "One hour"
          },
          filters_raw: %{
            "from" => "2026-05-26T14:00",
            "to" => "2026-05-26T15:00",
            "correlation_id" => Fixtures.sample("long_id")
          },
          timeline_path: "/audit/timeline",
          static_preview: true
        }
      }
    ]
  end
end
