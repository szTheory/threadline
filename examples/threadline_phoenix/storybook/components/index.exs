defmodule ThreadlinePhoenixWeb.Storybook.ComponentsIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Components"
  def folder_icon, do: {:fa, "cube", :thin}
  def folder_index, do: 9
  def folder_open?, do: true

  def entry("actions"), do: [name: "Actions", index: 0]
  def entry("display"), do: [name: "Display", index: 1]
  def entry("forms"), do: [name: "Forms", index: 2]
  def entry("data"), do: [name: "Data", index: 3]
  def entry("page"), do: [name: "Page", index: 4]
  def entry("overlays"), do: [name: "Overlays", index: 5]
end
