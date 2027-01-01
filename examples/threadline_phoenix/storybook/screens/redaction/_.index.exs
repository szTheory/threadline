defmodule ThreadlinePhoenixWeb.Storybook.Screens.RedactionIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Redaction"

  def entry("policy_matches"), do: [name: "Policy matches", index: 0]

  def entry("tables_not_configured"),
    do: [name: "Tables with no policy to compare", index: 0]

  def entry("missing_trigger"), do: [name: "Missing deployed trigger", index: 1]
  def entry("partial_inspection"), do: [name: "One table couldn’t be inspected", index: 2]
  def entry("no_policy"), do: [name: "No policy configured", index: 3]
  def entry("inspection_unavailable"), do: [name: "Inspection unavailable", index: 4]
  def entry("schema_unavailable"), do: [name: "Schema unavailable", index: 5]
  def entry("table_not_in_database"), do: [name: "Table isn’t in the database", index: 6]
  def entry("long_names"), do: [name: "Long table names", index: 7]
  def entry("not_turned_on"), do: [name: "Audit field rules aren’t turned on", index: 8]
end
