defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.Index do
  use PhoenixStorybook.Index

  def entry("ordinary"), do: [name: "Latest cleanup finished", index: 0]
  def entry("many"), do: [name: "Cleanups with a failure", index: 1]
  def entry("partial"), do: [name: "Cleanup pending", index: 2]
  def entry("empty"), do: [name: "No cleanups yet", index: 3]
  def entry("zero"), do: [name: "Start a cleanup: nothing to delete", index: 4]
  def entry("loading"), do: [name: "Start a cleanup: counting", index: 5]
  def entry("error"), do: [name: "Cleanup history can’t load", index: 6]
  def entry("denied"), do: [name: "Audit cleanup unavailable", index: 7]
  def entry("long_text"), do: [name: "Long table names and IDs", index: 8]
end
