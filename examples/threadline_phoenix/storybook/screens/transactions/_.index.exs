defmodule ThreadlinePhoenixWeb.Storybook.Screens.TransactionsIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Transactions"

  def entry("reply_and_close"), do: [name: "Reply and close", index: 0]
  def entry("integer_user_id"), do: [name: "Actor with an integer user ID", index: 1]
  def entry("carrier_scan"), do: [name: "Carrier scan with no application action", index: 2]
  def entry("long_identifiers"), do: [name: "Translation import with long identifiers", index: 3]
  def entry("redacted_values"), do: [name: "Redacted values", index: 4]
  def entry("transaction_unavailable"), do: [name: "Transaction unavailable", index: 5]
  def entry("not_found"), do: [name: "Transaction not found", index: 6]
  def entry("deletion_recorded"), do: [name: "Deletion recorded", index: 7]
  def entry("no_captured_field_changed"), do: [name: "No captured field changed", index: 8]
  def entry("no_row_level_changes"), do: [name: "No row-level changes captured", index: 9]
  def entry("filters_not_restored"), do: [name: "Timeline filters not restored", index: 10]
  def entry("support_view"), do: [name: "Support view", index: 11]
end
