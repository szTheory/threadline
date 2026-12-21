defmodule ThreadlinePhoenixWeb.Storybook.Screens.EvidenceIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Results"

  def entry("cleanup_completed"), do: [name: "Cleanup completed", index: 0]
  def entry("still_running"), do: [name: "Cleanup still running", index: 1]
  def entry("long_reference"), do: [name: "Long job reference", index: 2]
  def entry("not_found"), do: [name: "Result not found", index: 3]
  def entry("could_not_load"), do: [name: "Result couldn’t load", index: 4]
  def entry("not_enabled"), do: [name: "Results aren’t turned on", index: 5]
end
