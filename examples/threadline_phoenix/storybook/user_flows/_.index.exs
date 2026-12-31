defmodule ThreadlinePhoenixWeb.Storybook.UserFlowsIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "User Flows"
  def folder_icon, do: {:fa, "route", :thin}
  def folder_index, do: 0
  def folder_open?, do: true

  def entry("acme_4521_investigation"), do: [name: "Investigate Acme ticket #4521", index: 0]
  def entry("operator_redaction_inspection"), do: [name: "Check redaction is working", index: 1]
  def entry("operator_export_status"), do: [name: "Download an investigation export", index: 2]
  def entry("audit_cleanup"), do: [name: "Audit cleanup", index: 3]
  def entry("coverage_fix"), do: [name: "Fix a table that isn't recorded", index: 4]
end
