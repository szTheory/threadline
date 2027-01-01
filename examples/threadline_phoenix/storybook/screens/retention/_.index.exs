defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.Index do
  use PhoenixStorybook.Index

  def folder_name, do: "Audit cleanup"

  def entry("ordinary"), do: [name: "Latest cleanup finished", index: 0]
  def entry("many"), do: [name: "Cleanups with a failure", index: 1]
  def entry("partial"), do: [name: "Cleanup queued", index: 2]
  def entry("running"), do: [name: "Cleanup running", index: 3]
  def entry("already_running"), do: [name: "Cleanup already running", index: 4]
  def entry("saved_results"), do: [name: "With cleanup results", index: 5]
  def entry("saved_results_cant_load"), do: [name: "Cleanup results can’t load", index: 6]
  def entry("cleanup_off"), do: [name: "Automatic cleanup off", index: 7]
  def entry("not_running"), do: [name: "Automatic cleanup not running", index: 8]
  def entry("empty"), do: [name: "No cleanups yet", index: 9]
  def entry("loading"), do: [name: "Loading cleanup history", index: 10]
  def entry("error"), do: [name: "Cleanup history can’t load", index: 11]
  def entry("denied"), do: [name: "Audit cleanup unavailable", index: 12]
  def entry("long_text"), do: [name: "Long IDs and large counts", index: 13]
end
