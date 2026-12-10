defmodule ThreadlinePhoenixWeb.Storybook.Screens.EvidenceIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Evidence"
  def entry("ordinary"), do: [name: "Saved cleanup result", index: 0]
  def entry("history"), do: [name: "Evidence history", index: 1]
  def entry("no_match"), do: [name: "No matching evidence", index: 2]
  def entry("read_failure"), do: [name: "Evidence could not load", index: 3]
  def entry("capability_disabled"), do: [name: "Evidence disabled by host", index: 4]
  def entry("invalid_selection"), do: [name: "Incomplete evidence link", index: 5]
  def entry("long_reference"), do: [name: "Long cleanup reference", index: 6]
end
