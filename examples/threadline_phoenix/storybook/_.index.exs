defmodule ThreadlinePhoenixWeb.Storybook.Index do
  use PhoenixStorybook.Index

  def folder_name, do: "Threadline"
  def folder_icon, do: {:fa, "book-open", :light, "psb:mr-1"}
  def folder_open?, do: true

  def entry("foundations"), do: [name: "Foundations", index: 0]
  def entry("components"), do: [name: "Components", index: 1]
  def entry("states"), do: [name: "States", index: 2]
  def entry("groups"), do: [name: "Groups", index: 3]
  def entry("screens"), do: [name: "Screens", index: 4]
  def entry("user_flows"), do: [name: "User Flows", index: 5]
end
