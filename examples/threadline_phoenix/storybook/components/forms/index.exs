defmodule ThreadlinePhoenixWeb.Storybook.Components.FormsIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Forms"
  def folder_icon, do: {:fa, "rectangle-list", :thin}
  def folder_index, do: 2
  def folder_open?, do: true

  def entry("label"), do: [name: "Label", index: 0]
  def entry("help"), do: [name: "Help", index: 1]
  def entry("error"), do: [name: "Error", index: 2]
  def entry("input"), do: [name: "Input", index: 3]
  def entry("field"), do: [name: "Field", index: 4]
end
