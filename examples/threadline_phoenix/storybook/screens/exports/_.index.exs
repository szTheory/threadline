defmodule ThreadlinePhoenixWeb.Storybook.Screens.ExportsIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Exports"

  def entry("ready_to_download"), do: [name: "Ready to download", index: 0]
  def entry("preparing_and_failed"), do: [name: "Preparing and failed exports", index: 1]
  def entry("file_unavailable"), do: [name: "Completed, file unavailable", index: 2]
  def entry("no_exports_yet"), do: [name: "No exports yet", index: 3]
  def entry("expired"), do: [name: "Export expired", index: 3]
  def entry("from_timeline"), do: [name: "Opened from Timeline", index: 4]

  def entry("from_timeline_invalid_filters"),
    do: [name: "Timeline filters can’t be applied", index: 5]

  def entry("from_results"), do: [name: "Opened from Results", index: 6]

  def entry("from_results_invalid_filters"),
    do: [name: "Results filters can’t be applied", index: 6]

  def entry("queued"), do: [name: "Export queued", index: 7]
  def entry("could_not_queue"), do: [name: "Export couldn’t be queued", index: 8]
  def entry("details_ready"), do: [name: "Export details", index: 9]
  def entry("details_preparing"), do: [name: "Details while preparing", index: 10]
  def entry("details_failed"), do: [name: "Details of a failed export", index: 11]
  def entry("details_file_unavailable"), do: [name: "Details without a file", index: 12]
  def entry("export_unavailable"), do: [name: "Export unavailable", index: 13]
  def entry("history_cant_load"), do: [name: "Export history can’t load", index: 14]
  def entry("signed_in_user_unknown"), do: [name: "Signed-in user unknown", index: 15]
  def entry("no_access"), do: [name: "No access to exports", index: 16]
  def entry("read_only_support_view"), do: [name: "Read-only support view", index: 17]
  def entry("long_ids_and_filters"), do: [name: "Long IDs and filters", index: 18]
end
