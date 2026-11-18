defmodule ThreadlinePhoenixWeb.Storybook.Components.ActionsIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Actions"
  def folder_icon, do: {:fa, "bolt", :thin}
  def folder_index, do: 0
  def folder_open?, do: true

  def entry("button"), do: [name: "Button", index: 0]
  def entry("icon_button"), do: [name: "Icon Button", index: 1]
  def entry("link"), do: [name: "Link", index: 2]
end
