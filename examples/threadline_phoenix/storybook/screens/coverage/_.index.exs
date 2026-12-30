defmodule ThreadlinePhoenixWeb.Storybook.Screens.CoverageIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Coverage"

  def entry("all_recorded"), do: [name: "Every table recorded", index: 0]
  def entry("with_warning"), do: [name: "Ready with a warning", index: 1]
  def entry("not_recorded"), do: [name: "A table isn't recorded", index: 2]
  def entry("no_primary_key"), do: [name: "Table without a primary key", index: 3]
  def entry("partitioned_not_recorded"), do: [name: "Partitioned table not recorded", index: 4]
  def entry("partition_needs_fix"), do: [name: "A partition needs a fix", index: 5]
  def entry("capture_off"), do: [name: "Capture switched off", index: 6]
  def entry("recorded_twice"), do: [name: "Recorded twice", index: 7]
  def entry("key_changed"), do: [name: "Primary key changed", index: 8]
  def entry("shared_capture"), do: [name: "Two tables share capture", index: 9]
  def entry("fix_by_hand"), do: [name: "Triggers to fix by hand", index: 10]
  def entry("long_names"), do: [name: "Long names, and a name without a command", index: 11]
  def entry("couldnt_check"), do: [name: "Couldn't check", index: 12]
  def entry("earlier_results"), do: [name: "Earlier results shown", index: 13]
  def entry("no_tables"), do: [name: "No tables found", index: 14]
  def entry("schema_not_found"), do: [name: "Schema not found", index: 15]
  def entry("not_enabled"), do: [name: "Coverage isn't turned on", index: 16]
end
