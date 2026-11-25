defmodule ThreadlinePhoenixWeb.Storybook.Components.DataIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Data"
  def folder_icon, do: {:fa, "table", :thin}
  def folder_index, do: 3
  def folder_open?, do: true

  def entry("data_table"), do: [name: "Data Table", index: 0]
  def entry("data_panel"), do: [name: "Data Panel", index: 1]
  def entry("stale_banner"), do: [name: "Stale Banner", index: 2]
  def entry("coverage_verdict"), do: [name: "Coverage Verdict", index: 3]
  def entry("empty_state"), do: [name: "Empty State", index: 4]
  def entry("error_state"), do: [name: "Error State", index: 5]
  def entry("loading_state"), do: [name: "Loading State", index: 6]
  def entry("export_job_history"), do: [name: "Export Job History", index: 7]
end
