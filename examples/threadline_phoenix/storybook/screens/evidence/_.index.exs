defmodule ThreadlinePhoenixWeb.Storybook.Screens.EvidenceIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Results"
  def entry("ordinary"), do: [name: "Cleanup result", index: 0]
  def entry("no_match"), do: [name: "Cleanup result not found", index: 1]
  def entry("read_failure"), do: [name: "Results could not load", index: 2]
  def entry("capability_disabled"), do: [name: "Results disabled by host", index: 3]
  def entry("invalid_selection"), do: [name: "Incomplete results link", index: 4]
  def entry("long_reference"), do: [name: "Long cleanup reference", index: 5]
end
