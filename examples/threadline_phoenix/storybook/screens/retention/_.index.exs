defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.Index do
  use PhoenixStorybook.Index

  def folder_name, do: "Audit cleanup"

  def entry("ordinary"), do: [name: "Latest cleanup finished", index: 0]
  def entry("many"), do: [name: "Cleanups with a failure", index: 1]
  def entry("partial"), do: [name: "Cleanup pending", index: 2]
  def entry("empty"), do: [name: "No cleanups yet", index: 3]
  def entry("error"), do: [name: "Cleanup history can’t load", index: 4]
  def entry("denied"), do: [name: "Audit cleanup unavailable", index: 5]
  def entry("long_text"), do: [name: "Long table names and IDs", index: 6]
end
