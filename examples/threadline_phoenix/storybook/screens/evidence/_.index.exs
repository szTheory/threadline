defmodule ThreadlinePhoenixWeb.Storybook.Screens.EvidenceIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Results"

  def entry("cleanup_completed"), do: [name: "Cleanup completed", index: 0]
  def entry("still_running"), do: [name: "Cleanup still running", index: 1]
  def entry("long_reference"), do: [name: "Long job reference", index: 2]
  def entry("not_found"), do: [name: "Result not found", index: 3]
  def entry("could_not_load"), do: [name: "Result couldn’t load", index: 4]
  def entry("not_enabled"), do: [name: "Results aren’t turned on", index: 5]
  def entry("saved_results"), do: [name: "Saved results", index: 6]
  def entry("history"), do: [name: "One run’s history", index: 7]
  def entry("failed_cleanup"), do: [name: "Failed cleanup", index: 8]
  def entry("none_yet"), do: [name: "No results yet", index: 9]
  def entry("invalid_link"), do: [name: "Link not recognized", index: 10]
  def entry("every_kind"), do: [name: "Every kind of result", index: 11]
  def entry("failed_export"), do: [name: "Failed export", index: 12]
  def entry("unsupported_result"), do: [name: "Unsupported result", index: 13]
end
