if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.TimelineFilterSummaryTest do
    use ExUnit.Case, async: true

    alias Threadline.OperatorSurface.Live.TimelineLive.Helpers

    test "removing the date window keeps the request, table, and actor filters" do
      filters = %{
        "from" => "2026-05-26T14:00",
        "to" => "2026-05-26T15:00",
        "table" => "ticket_replies",
        "actor_kind" => "user",
        "actor_id" => "maya.chen@replydock.example",
        "correlation_id" => "req_4521_reply_and_close"
      }

      path = Helpers.remove_filter_path("/audit/timeline", filters, "window")
      query = path |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()

      assert query == Map.drop(filters, ["from", "to"])
    end

    test "removing an actor clears its kind and ID while preserving other filters" do
      filters = %{
        "from" => "2026-05-26T14:00",
        "to" => "2026-05-26T15:00",
        "actor_kind" => "user",
        "actor_id" => "maya.chen@replydock.example",
        "correlation_id" => "req_4521_reply_and_close"
      }

      path = Helpers.remove_filter_path("/audit/timeline", filters, "actor")
      query = path |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()

      assert query == Map.drop(filters, ["actor_kind", "actor_id"])
    end

    test "removing the request or job ID leaves the explicit UTC window intact" do
      filters = %{
        "from" => "2026-05-26T14:00",
        "to" => "2026-05-26T15:00",
        "correlation_id" => "req_4521_reply_and_close"
      }

      path = Helpers.remove_filter_path("/audit/timeline", filters, "correlation_id")
      query = path |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()

      assert query == Map.drop(filters, ["correlation_id"])
    end

    test "malformed actor values do not crash active filter rendering" do
      assert Helpers.removable_filter_entries(%{"actor_kind" => nil, "actor_id" => nil}) == []

      assert Helpers.removable_filter_entries(%{"actor_kind" => "user", "actor_id" => nil}) ==
               [{"actor", "Actor type", "user"}]
    end
  end
end
