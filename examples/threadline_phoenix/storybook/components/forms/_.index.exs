defmodule ThreadlinePhoenixWeb.Storybook.Components.FormsIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Forms"
  def folder_icon, do: {:fa, "rectangle-list", :thin}
  def folder_index, do: 2
  def folder_open?, do: true

  def entry("label"), do: [name: "Label", index: 0]
  def entry("help"), do: [name: "Help", index: 1]
  def entry("error"), do: [name: "Error", index: 2]
  def entry("input"), do: [name: "Text input", index: 3]
  def entry("field"), do: [name: "Field", index: 4]
  def entry("error_summary"), do: [name: "Error Summary", index: 5]
  def entry("field_group"), do: [name: "Field Group", index: 6]
  def entry("radio"), do: [name: "Radio", index: 7]
  def entry("select"), do: [name: "Select", index: 8]
  def entry("date_time"), do: [name: "Date and time", index: 9]
  def entry("checkbox"), do: [name: "Checkbox", index: 10]
  def entry("textarea"), do: [name: "Textarea", index: 11]
  def entry("input_control"), do: [name: "Control", index: 12]
end
