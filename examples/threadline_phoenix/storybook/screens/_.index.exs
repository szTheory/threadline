defmodule ThreadlinePhoenixWeb.Storybook.ScreensIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Screens"
  def folder_icon, do: {:fa, "display", :thin}
  def folder_index, do: 1

  def entry("timeline"), do: [name: "Timeline", index: 0]
  def entry("transactions"), do: [name: "Transactions", index: 1]
  def entry("row_history"), do: [name: "Row history", index: 2]
  def entry("actor_history"), do: [name: "Actor activity", index: 3]
  def entry("coverage"), do: [name: "Coverage", index: 4]
  def entry("evidence"), do: [name: "Results", index: 5]
  def entry("redaction"), do: [name: "Redaction", index: 6]
  def entry("retention"), do: [name: "Audit cleanup", index: 7]
  def entry("exports"), do: [name: "Exports", index: 8]
end
