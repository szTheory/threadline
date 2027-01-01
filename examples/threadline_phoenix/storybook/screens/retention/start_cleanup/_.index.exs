defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.StartCleanup.Index do
  use PhoenixStorybook.Index

  def folder_name, do: "Start a cleanup"
  def folder_index, do: 0

  def entry("records_to_delete"), do: [name: "Changes to delete", index: 0]
  def entry("loading"), do: [name: "Counting", index: 1]
  def entry("zero"), do: [name: "Nothing to delete", index: 2]
  def entry("estimate_failed"), do: [name: "Estimate failed", index: 3]
  def entry("confirm"), do: [name: "Confirmation", index: 4]
  def entry("name_did_not_match"), do: [name: "Confirmation error", index: 5]
  def entry("start_refused"), do: [name: "Cleanup didn’t start", index: 6]
  def entry("start_unconfirmed"), do: [name: "Cleanup request not confirmed", index: 7]
  def entry("cleanup_active"), do: [name: "Another cleanup is active", index: 8]
end
