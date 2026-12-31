defmodule ThreadlinePhoenixWeb.StorybookPrimitiveStatesTest do
  @moduledoc """
  The states of each shared primitive that `storybook_coverage_test.exs` cannot
  see. It reads `values:` attributes only and counts a default as covered; this
  file lists the rest: names, reasons, booleans, `nil` cases and slots. Where
  the library holds the list, it is read from the source, so a new entry fails.
  No browser, no database.
  """
  use ExUnit.Case, async: true

  alias PhoenixStorybook.Stories.VariationGroup

  @surface Path.expand("../../../../lib/threadline/operator_surface", __DIR__)

  describe "Components.Icon" do
    test "every icon name has a variation" do
      shown = values(variations("components/display/icon"), :name)

      assert icon_names() -- shown == [], "icon names with no variation"
    end

    test "each icon's name is written beside its glyph" do
      unnamed =
        for %VariationGroup{template: template, variations: grouped} <-
              story("components/display/icon").variations(),
            %{attributes: %{name: name}} <- grouped,
            not String.contains?(template, "<code>#{name}</code>"),
            do: name

      assert unnamed == []
    end
  end

  # Every `paths/1` clause but the catch-all names its icon literally.
  defp icon_names do
    source = File.read!(Path.join(@surface, "components/icon.ex"))
    names = scan(source, ~r/defp paths\(:(\w+)\)/)

    assert length(names) == length(Regex.scan(~r/defp paths\(/, source)) - 1,
           "a paths/1 clause in icon.ex names its icon in a way this test does not read"

    Enum.map(names, &String.to_atom/1)
  end

  defp scan(source, pattern),
    do: pattern |> Regex.scan(source, capture: :all_but_first) |> List.flatten()

  defp story(path) do
    loaded = ThreadlinePhoenixWeb.Storybook.load_story(path)
    assert match?({:ok, _}, loaded), "there is no story at #{path}"
    elem(loaded, 1)
  end

  # A story's variations, with variation groups opened.
  defp variations(path) do
    Enum.flat_map(story(path).variations(), fn
      %VariationGroup{variations: grouped} -> grouped
      variation -> [variation]
    end)
  end

  # What the variations set `attr` to. A variation that leaves it out gives nil.
  defp values(variations, attr), do: Enum.map(variations, &Map.get(&1.attributes, attr))
end
