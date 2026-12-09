defmodule ThreadlinePhoenixWeb.Storybook.Components.OverlaysIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Overlays"
  def folder_icon, do: {:fa, "window", :thin}
  def folder_index, do: 5
  def folder_open?, do: true

  def entry("toast"), do: [name: "Toast", index: 0]
  def entry("reconnect_banner"), do: [name: "Reconnect Banner", index: 1]
  def entry("tooltip"), do: [name: "Tooltip", index: 2]
  def entry("popover"), do: [name: "Popover", index: 3]
  def entry("dropdown"), do: [name: "Dropdown", index: 4]
  def entry("accordion"), do: [name: "Accordion", index: 5]
  def entry("row_history_drawer"), do: [name: "Row History Drawer", index: 6]
end
