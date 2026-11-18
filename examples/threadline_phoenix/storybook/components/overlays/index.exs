defmodule ThreadlinePhoenixWeb.Storybook.Components.OverlaysIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Overlays"
  def folder_icon, do: {:fa, "window", :thin}
  def folder_index, do: 4
  def folder_open?, do: true

  def entry("toast"), do: [name: "Toast", index: 0]
  def entry("reconnect_banner"), do: [name: "Reconnect Banner", index: 1]
end
