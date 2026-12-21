defmodule ThreadlinePhoenixWeb.Storybook.GroupsIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Patterns"
  def folder_icon, do: {:fa, "objects-column", :thin}
  def folder_index, do: 3
  def entry("app_shell"), do: [name: "App shell", index: 2]
  def entry("timeline_filters"), do: [name: "Timeline filters", index: 0]
  def entry("clipboard_feedback"), do: [name: "Clipboard feedback", index: 3]
  def entry("toast_notifications"), do: [name: "Toast notifications", index: 4]
end
