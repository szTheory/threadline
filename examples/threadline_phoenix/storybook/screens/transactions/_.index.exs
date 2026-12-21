defmodule ThreadlinePhoenixWeb.Storybook.Screens.TransactionsIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Transactions"

  def entry("reply_and_close"), do: [name: "Reply and close", index: 0]
  def entry("integer_user_id"), do: [name: "Actor with an integer user ID", index: 1]
  def entry("carrier_scan"), do: [name: "Carrier scan with no application action", index: 2]
  def entry("long_identifiers"), do: [name: "Translation import with long identifiers", index: 3]
  def entry("redacted_values"), do: [name: "Redacted values", index: 4]
  def entry("transaction_unavailable"), do: [name: "Transaction unavailable", index: 5]
end
