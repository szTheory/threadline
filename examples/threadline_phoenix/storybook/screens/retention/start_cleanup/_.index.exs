defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.StartCleanup.Index do
  use PhoenixStorybook.Index

  def folder_name, do: "Start a cleanup"
  def folder_index, do: 0

  def entry("zero"), do: [name: "Nothing to delete", index: 0]
  def entry("loading"), do: [name: "Counting", index: 1]
end
