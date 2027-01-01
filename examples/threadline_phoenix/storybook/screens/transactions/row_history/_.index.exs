defmodule ThreadlinePhoenixWeb.Storybook.Screens.Transactions.RowHistoryIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Row history"

  def entry("record_history"), do: [name: "Record history", index: 0]
  def entry("history_unavailable"), do: [name: "Row history unavailable", index: 1]
end
