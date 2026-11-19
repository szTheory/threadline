defmodule ThreadlinePhoenixWeb.Storybook.UserFlowsIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "User Flows"
  def folder_icon, do: {:fa, "route", :thin}
  def folder_index, do: 5
  def folder_open?, do: true
end
