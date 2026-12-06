defmodule ThreadlinePhoenixWeb.Storybook.UserFlowsIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "User Flows"
  def folder_icon, do: {:fa, "route", :thin}
  def folder_index, do: 0
  def folder_open?, do: true

  def entry("acme_4521_investigation"), do: [name: "Investigate a missing return label", index: 0]
  def entry("operator_redaction_inspection"), do: [name: "Inspect redaction policy", index: 1]
  def entry("operator_export_status"), do: [name: "Review export status", index: 2]
end
