defmodule ThreadlinePhoenixWeb.Storybook.Components.PageIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Page"
  def folder_icon, do: {:fa, "window-maximize", :thin}
  def folder_index, do: 4
  def folder_open?, do: true

  def entry("page_header"), do: [name: "Page Header", index: 0]
  def entry("breadcrumbs"), do: [name: "Breadcrumbs", index: 1]
  def entry("active_filters"), do: [name: "Active Filters", index: 2]
  def entry("pager"), do: [name: "Pager", index: 3]
  def entry("toolbar"), do: [name: "Toolbar", index: 4]
  def entry("detail_header"), do: [name: "Detail Header", index: 5]
  def entry("tabs"), do: [name: "Tabs", index: 6]
  def entry("segmented_control"), do: [name: "Segmented Control", index: 7]
  def entry("unsupported_view"), do: [name: "Unavailable View", index: 8]
  def entry("surface_header"), do: [name: "Surface Header", index: 9]
  def entry("shell"), do: [name: "Page Shell", index: 10]
end
