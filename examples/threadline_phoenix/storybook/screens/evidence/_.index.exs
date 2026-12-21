defmodule ThreadlinePhoenixWeb.Storybook.Screens.EvidenceIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Results"
  def entry("cleanup_results"), do: [name: "Cleanup results", index: 0]
end
