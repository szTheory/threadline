defmodule ThreadlinePhoenixWeb.Storybook.Screens.ExportsIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Exports"

  def entry("ready_to_download"), do: [name: "Ready to download", index: 0]
  def entry("preparing_and_failed"), do: [name: "Preparing and failed exports", index: 1]
  def entry("file_unavailable"), do: [name: "Completed, file unavailable", index: 2]
  def entry("no_exports_yet"), do: [name: "No exports yet", index: 3]
  def entry("history_cant_load"), do: [name: "Export history can’t load", index: 4]
  def entry("no_access"), do: [name: "No access to exports", index: 5]
  def entry("read_only_support_view"), do: [name: "Read-only support view", index: 6]
  def entry("long_ids_and_filters"), do: [name: "Long IDs and filters", index: 7]
end
