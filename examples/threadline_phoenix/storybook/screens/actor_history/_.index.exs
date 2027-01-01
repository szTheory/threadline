defmodule ThreadlinePhoenixWeb.Storybook.Screens.ActorHistoryIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Actor activity"

  def entry("activity"), do: [name: "Recent activity", index: 0]
  def entry("older_pages"), do: [name: "More activity than one page", index: 1]
  def entry("never_active"), do: [name: "No recorded activity", index: 2]
  def entry("quiet_window"), do: [name: "Quiet in this window", index: 3]
  def entry("quiet_30_days"), do: [name: "Quiet for 30 days", index: 4]
  def entry("invalid_reference"), do: [name: "Invalid actor reference", index: 5]
  def entry("activity_unavailable"), do: [name: "Activity unavailable", index: 6]
  def entry("long_actor_id"), do: [name: "Long actor ID", index: 7]
  def entry("support_view"), do: [name: "Support view", index: 8]
end
