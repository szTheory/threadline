defmodule ThreadlinePhoenixWeb.Storybook.SectionsIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Sections"
  def folder_icon, do: {:fa, "objects-column", :thin}
  def folder_index, do: 2
  def entry("timeline_header"), do: [name: "Timeline header", index: 0]
  def entry("timeline_record_lookup"), do: [name: "Timeline record lookup", index: 0]
  def entry("timeline_results"), do: [name: "Timeline results", index: 1]
  def entry("search_tools"), do: [name: "Search tools", index: 1]
  def entry("delete_saved_search"), do: [name: "Delete saved search", index: 1]
  def entry("export_job_history"), do: [name: "Export job history", index: 2]
  def entry("export_job_details"), do: [name: "Export details", index: 2]
  def entry("coverage_table"), do: [name: "Coverage by table", index: 4]
  def entry("coverage_check"), do: [name: "Coverage check result", index: 3]
  def entry("coverage_page"), do: [name: "Coverage page", index: 3]
  def entry("redaction_inspection"), do: [name: "Redaction inspection", index: 5]
  def entry("results_page"), do: [name: "Results page", index: 9]
  def entry("exports"), do: [name: "Export history states", index: 6]
  def entry("coverage_verdict"), do: [name: "Coverage readiness", index: 3]
  def entry("audit_changes"), do: [name: "Audit changes", index: 7]
  def entry("field_comparison"), do: [name: "Field comparison", index: 7]
  def entry("audit_cleanup"), do: [name: "Audit cleanup", index: 10]
  def entry("cleanup_history"), do: [name: "Cleanup history", index: 10]
  def entry("start_cleanup"), do: [name: "Start a cleanup", index: 10]
  def entry("saved_evidence"), do: [name: "Saved result", index: 9]
  def entry("transaction_summary"), do: [name: "Transaction summary", index: 8]
end
