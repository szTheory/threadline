defmodule ThreadlinePhoenixWeb.StorybookCoverage do
  @moduledoc false

  def compare(_inventory, _covered, _manifest), do: []
  def report(_problems), do: ""
  def subject(component), do: {:component, component.module, component.name}
  def env(_preview_sources), do: %{}
  def read_story(path, _source, _env), do: %{path: path, declares: nil}
  def covered_components(_components, _stories), do: MapSet.new()
  def read_tree, do: %{components: [], stories: []}
end
