defmodule ThreadlinePhoenixWeb.StorybookPrimitiveStatesTest do
  @moduledoc """
  The states of each shared primitive that `storybook_coverage_test.exs` cannot
  see. It reads `values:` attributes only and counts a default as covered; this
  file lists the rest: names, reasons, booleans, `nil` cases and slots. Where
  the library holds the list, it is read from the source, so a new entry fails.
  No browser, no database.

  Not shown on purpose: the copy-script-off fallbacks of `inline_copy` and
  `value`. That is a setting for the whole app, not a state of one preview.
  """
  use ExUnit.Case, async: true

  alias PhoenixStorybook.Rendering.{ComponentRenderer, RenderingContext}
  alias PhoenixStorybook.Stories.VariationGroup
  alias Threadline.OperatorSurface.UI

  @surface Path.expand("../../../../lib/threadline/operator_surface", __DIR__)
  @copy_button ~r/<button\b[^>]*\sdata-tl-copy=/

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

  describe "Components.Logo" do
    test "the lockup has one variation" do
      assert [_] = variations("components/display/logo")
    end
  end

  describe "UI.Display.inline_copy" do
    test "short, long and hinted values are shown" do
      shown = variations("components/display/inline_copy")
      values = values(shown, :value)

      assert Enum.any?(values, &(&1 != "" and String.length(&1) <= 20)), "no short value"
      assert Enum.any?(values, &(String.length(&1) > 56)), "no long value"
      assert Enum.any?(shown, & &1.attributes[:hint]), "no hint"
      assert Enum.all?(shown, &slot?(&1, :inner_block))
    end

    test "an empty value is plain text with nothing to copy" do
      path = "components/display/inline_copy"
      {empty, filled} = Enum.split_with(variations(path), &(&1.attributes.value == ""))

      assert empty != [], "no empty value"

      for %{slots: [text]} = variation <- empty do
        html = markup(path, variation)
        assert html =~ text
        refute html =~ @copy_button
      end

      for variation <- filled, do: assert(markup(path, variation) =~ @copy_button)
    end
  end

  describe "UI.Display.value" do
    test "every kind of value has a variation" do
      shown = variations("components/display/value")
      modifiers = Enum.map(values(shown, :token), & &1.modifier)

      assert value_modifiers() -- modifiers == [], "value kinds with no variation"
    end

    test "a long value, a time and a tooltip are shown" do
      path = "components/display/value"
      shown = variations(path)

      long =
        Enum.find(shown, fn %{attributes: %{token: token}} ->
          token.modifier == "tl-value--string" and Map.has_key?(token, :title)
        end)

      assert long, "no long string"
      assert markup(path, long) =~ "tl-full-value"

      time = Enum.find(shown, &(&1.attributes.token.modifier == "tl-value--time"))
      assert time && markup(path, time) =~ "tl-full-value"

      tooltip = Enum.find(shown, & &1.attributes[:tooltip_id])
      assert tooltip && markup(path, tooltip) =~ "tl-value-tooltip"
    end

    test "a redacted value offers neither a copy nor the full value" do
      path = "components/display/value"

      redacted =
        Enum.filter(variations(path), &(&1.attributes.token.modifier == "tl-value--redacted"))

      assert redacted != []

      for variation <- redacted do
        html = markup(path, variation)
        assert html =~ variation.attributes.token.text
        refute html =~ @copy_button
        refute html =~ "tl-full-value"
      end
    end
  end

  describe "UI.Data.empty_state" do
    test "every declared variant, and none, has a variation" do
      shown = values(variations("components/data/empty_state"), :variant)
      declared = declared_values(UI.Data, :empty_state, :variant)

      assert nil in declared
      assert declared -- shown == [], "variants with no variation"
    end

    test "is shown with and without a title, actions and an icon" do
      shown = variations("components/data/empty_state")

      for slot <- [:title, :actions] do
        assert Enum.any?(shown, &slot?(&1, slot)), "none with #{slot}"
        assert Enum.any?(shown, &(not slot?(&1, slot))), "none without #{slot}"
      end

      assert Enum.any?(values(shown, :icon), &(&1 != nil))
      assert nil in values(shown, :icon)
    end

    test "one variation moves focus to its heading" do
      assert true in values(variations("components/data/empty_state"), :focus_heading)
    end
  end

  describe "UI.Data.error_state" do
    test "shows the default title, a given title and an action" do
      shown = variations("components/data/error_state")

      assert Enum.any?(shown, &(not slot?(&1, :title))), "no default title"
      assert Enum.any?(shown, &slot?(&1, :title)), "no given title"
      assert Enum.any?(shown, &slot?(&1, :actions)), "no action"
    end
  end

  describe "UI.Data.loading_state" do
    test "shows the default text and a given text" do
      shown = variations("components/data/loading_state")

      assert Enum.any?(shown, &(not slot?(&1, :inner_block))), "no default text"
      assert Enum.any?(shown, &slot?(&1, :inner_block)), "no given text"
    end
  end

  describe "UI.Data.data_state" do
    test "every reason has a variation" do
      shown = values(variations("components/data/data_state"), :reason)

      assert data_state_reasons() -- shown == [], "reasons with no variation"
    end

    test "a reason with no clause falls back to the error state" do
      path = "components/data/data_state"
      reasons = data_state_reasons()
      unknown = Enum.reject(variations(path), &(&1.attributes.reason in reasons))

      assert unknown != []
      for variation <- unknown, do: assert(markup(path, variation) =~ "tl-empty--error")
    end

    test "pruned data is shown with and without the date" do
      dates =
        for %{attributes: %{reason: :pruned} = attributes} <-
              variations("components/data/data_state"),
            do: attributes[:as_of]

      assert nil in dates
      assert Enum.any?(dates, & &1)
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

  # Every `data_state/1` clause but the fallback names its reason literally.
  defp data_state_reasons do
    source = File.read!(Path.join(@surface, "ui/data.ex"))
    reasons = scan(source, ~r/def data_state\(%\{reason: :(\w+)\}/)

    assert length(reasons) == length(Regex.scan(~r/def data_state\(/, source)) - 1,
           "a data_state/1 clause names its reason in a way this test does not read"

    Enum.map(reasons, &String.to_atom/1)
  end

  # The classes `Presentation.value_token/1` and `change_value_token/2` give.
  defp value_modifiers do
    source = File.read!(Path.join(@surface, "presentation.ex"))
    modifiers = source |> scan(~r/"(tl-value--\w+)"/) |> Enum.uniq()

    assert modifiers != [], "presentation.ex names no value class"
    modifiers
  end

  defp declared_values(module, component, attr) do
    %{opts: opts} = Enum.find(module.__components__()[component].attrs, &(&1.name == attr))
    Keyword.fetch!(opts, :values)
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

  # Whether a variation passes the slot. Content that is not a named slot is the
  # inner block.
  defp slot?(variation, :inner_block),
    do: Enum.any?(variation.slots, &(not String.starts_with?(&1, "<:")))

  defp slot?(variation, name),
    do: Enum.any?(variation.slots, &String.starts_with?(&1, "<:#{name}>"))

  # What a variation draws, by Storybook's renderer, without the preview frame.
  defp markup(path, variation) do
    ThreadlinePhoenixWeb.Storybook
    |> RenderingContext.build(story(path), %{variation | template: false}, %{})
    |> ComponentRenderer.render()
    |> Phoenix.HTML.Safe.to_iodata()
    |> IO.iodata_to_binary()
  end
end
