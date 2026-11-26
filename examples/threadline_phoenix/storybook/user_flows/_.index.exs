defmodule ThreadlinePhoenixWeb.Storybook.UserFlowsIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "User Flows"
  def folder_icon, do: {:fa, "route", :thin}
  def folder_index, do: 5
  def folder_open?, do: true

  def entry("operator_export_status"), do: [name: "Review Export status", index: 4]
  def entry("operator_redaction_inspection"), do: [name: "Inspect redaction policy", index: 3]
end
