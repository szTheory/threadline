defmodule ThreadlinePhoenixWeb.Storybook.Components.PageIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Page"
  def folder_icon, do: {:fa, "window-maximize", :thin}
  def folder_index, do: 4
  def folder_open?, do: true

  def entry("page_header"), do: [name: "Page Header", index: 0]
  def entry("pager"), do: [name: "Pager", index: 1]
  def entry("toolbar"), do: [name: "Toolbar", index: 2]
  def entry("detail_header"), do: [name: "Detail Header", index: 3]
  def entry("tabs"), do: [name: "Tabs", index: 4]
  def entry("segmented_control"), do: [name: "Segmented Control", index: 5]
end
