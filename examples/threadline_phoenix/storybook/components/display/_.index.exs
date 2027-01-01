defmodule ThreadlinePhoenixWeb.Storybook.Components.DisplayIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Display"
  def folder_icon, do: {:fa, "rectangle-list", :thin}
  def folder_index, do: 1
  def folder_open?, do: true

  def entry("badge"), do: [name: "Badge", index: 0]
  def entry("alert"), do: [name: "Alert", index: 1]
  def entry("divider"), do: [name: "Divider", index: 2]
  def entry("spinner"), do: [name: "Spinner", index: 3]
  def entry("avatar"), do: [name: "Avatar", index: 4]
  def entry("card"), do: [name: "Card", index: 5]
  def entry("stack"), do: [name: "Stack", index: 6]
  def entry("cluster"), do: [name: "Cluster", index: 7]
  def entry("stat_tile"), do: [name: "Stat Tile", index: 8]
  def entry("ref"), do: [name: "Reference", index: 9]
  def entry("full_value"), do: [name: "Full Value", index: 10]
  def entry("kv"), do: [name: "Key Value", index: 11]
  def entry("code_block"), do: [name: "Code Block", index: 12]
  def entry("icon"), do: [name: "Icon", index: 13]
  def entry("logo"), do: [name: "Logo", index: 14]
  def entry("inline_copy"), do: [name: "Inline Copy", index: 15]
  def entry("value"), do: [name: "Value", index: 16]
end
