defmodule ThreadlinePhoenixWeb.Storybook.Screens.TimelineIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Timeline"

  def entry("busy_shift"), do: [name: "Busy support shift", index: 0]

  def entry("several_changes_one_transaction"),
    do: [name: "Several changes in one transaction", index: 1]

  def entry("long_identifiers"), do: [name: "Long identifiers", index: 2]
  def entry("no_matches"), do: [name: "No matches", index: 3]
  def entry("first_run"), do: [name: "First run, no audit history", index: 4]
  def entry("search_unavailable"), do: [name: "Search unavailable", index: 5]
  def entry("filters_need_correction"), do: [name: "Filters need correction", index: 6]
  def entry("unknown_table"), do: [name: "Unknown table", index: 7]
  def entry("window_ahead_of_the_data"), do: [name: "Window ahead of the data", index: 8]
  def entry("more_than_10000_matches"), do: [name: "More than 10,000 matches", index: 9]
  def entry("support_view"), do: [name: "Support view", index: 10]
end
