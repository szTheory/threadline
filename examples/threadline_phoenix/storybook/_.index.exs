defmodule ThreadlinePhoenixWeb.Storybook.Index do
  use PhoenixStorybook.Index

  def folder_name, do: "Threadline"
  def folder_icon, do: {:fa, "book-open", :light, "psb:mr-1"}
  def folder_open?, do: true

  def entry("user_flows"), do: [name: "User Flows", index: 0]
  def entry("screens"), do: [name: "Screens", index: 1]
  def entry("sections"), do: [name: "Sections", index: 2]
  def entry("groups"), do: [name: "Patterns", index: 3]
  def entry("components"), do: [name: "Primitives", index: 4]
end
