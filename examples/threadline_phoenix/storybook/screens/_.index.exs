defmodule ThreadlinePhoenixWeb.Storybook.ScreensIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Screens"
  def folder_icon, do: {:fa, "display", :thin}
  def folder_index, do: 4

  def entry("coverage"), do: [name: "Coverage", index: 0]
  def entry("transactions"), do: [name: "Transactions", index: 1]
  def entry("redaction"), do: [name: "Redaction", index: 3]
end
