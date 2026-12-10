defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.Index do
  use PhoenixStorybook.Index

  def entry("ordinary"), do: [name: "Estimate ready", index: 0]
  def entry("many"), do: [name: "Cleanups with a failure", index: 1]
  def entry("partial"), do: [name: "Cleanup pending", index: 2]
  def entry("empty"), do: [name: "No runs yet", index: 3]
  def entry("zero"), do: [name: "Nothing eligible for deletion", index: 4]
  def entry("loading"), do: [name: "Loading estimate and history", index: 5]
  def entry("error"), do: [name: "Cleanup data could not load", index: 6]
  def entry("denied"), do: [name: "Audit cleanup unavailable", index: 7]
  def entry("long_text"), do: [name: "Long run details", index: 8]
end
