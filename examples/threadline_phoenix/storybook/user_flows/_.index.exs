defmodule ThreadlinePhoenixWeb.Storybook.UserFlowsIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "User Flows"
  def folder_icon, do: {:fa, "route", :thin}
  def folder_index, do: 0
  def folder_open?, do: true

  def entry("acme_4521_investigation"), do: [name: "Investigate Acme ticket #4521", index: 0]
  def entry("operator_redaction_inspection"), do: [name: "Inspect redaction policy", index: 1]
  def entry("operator_export_status"), do: [name: "Download an investigation export", index: 2]
  def entry("evidence_first_review"), do: [name: "Check an audit cleanup result", index: 3]
  def entry("evidence_repeat_review"), do: [name: "Review the same evidence again", index: 4]
end
