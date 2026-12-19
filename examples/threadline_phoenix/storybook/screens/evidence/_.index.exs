defmodule ThreadlinePhoenixWeb.Storybook.Screens.EvidenceIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Results"
  def entry("ordinary"), do: [name: "Cleanup result", index: 0]
  def entry("history"), do: [name: "All cleanup results", index: 1]
  def entry("no_match"), do: [name: "No matching results", index: 2]
  def entry("read_failure"), do: [name: "Results could not load", index: 3]
  def entry("capability_disabled"), do: [name: "Results disabled by host", index: 4]
  def entry("invalid_selection"), do: [name: "Incomplete results link", index: 5]
  def entry("long_reference"), do: [name: "Long cleanup reference", index: 6]
end
