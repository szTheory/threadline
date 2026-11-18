defmodule ThreadlinePhoenixWeb.Storybook.StatesIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "States"
  def folder_icon, do: {:fa, "signal-stream", :thin}
  def folder_index, do: 3
  def folder_open?, do: true

  def entry("data_state"), do: [name: "Data States", index: 0]
  def entry("loading"), do: [name: "Loading", index: 1]
  def entry("no_data"), do: [name: "No Data", index: 2]
  def entry("permission"), do: [name: "Permission", index: 3]
  def entry("unavailable"), do: [name: "Unavailable", index: 4]
  def entry("redacted"), do: [name: "Redacted", index: 5]
  def entry("pruned"), do: [name: "Pruned", index: 6]
  def entry("fallback"), do: [name: "Fallback Error", index: 7]
end
