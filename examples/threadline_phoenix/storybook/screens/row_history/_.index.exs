defmodule ThreadlinePhoenixWeb.Storybook.Screens.RowHistoryIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Row history"

  def entry("record_history"), do: [name: "Record history", index: 0]
  def entry("no_history"), do: [name: "No recorded changes", index: 1]
  def entry("deleted_at_that_time"), do: [name: "Deleted at that time", index: 2]
  def entry("not_yet_created"), do: [name: "Not yet created at that time", index: 3]
  def entry("invalid_time"), do: [name: "Invalid time", index: 4]
  def entry("history_unavailable"), do: [name: "Row history unavailable", index: 5]
  def entry("table_not_set_up"), do: [name: "Table not set up", index: 6]
  def entry("key_cannot_be_read"), do: [name: "Key cannot be read", index: 7]
  def entry("long_record_id"), do: [name: "Long record ID", index: 8]
  def entry("filters_not_restored"), do: [name: "Timeline filters not restored", index: 9]
  def entry("support_view"), do: [name: "Support view", index: 10]
  def entry("nothing_in_scope"), do: [name: "Nothing in your scope", index: 11]
  def entry("nothing_in_scope_yet"), do: [name: "Nothing in your scope at that time", index: 12]
end
