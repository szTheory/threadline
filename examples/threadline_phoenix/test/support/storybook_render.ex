defmodule ThreadlinePhoenixWeb.StorybookRender do
  @moduledoc """
  Draws a story without a browser and reads what it shows: its words, its
  element ids and how many tags match a selector. Shared by the area states test
  and the screen states test.
  """
  alias PhoenixStorybook.Rendering.{ComponentRenderer, RenderingContext}
  alias PhoenixStorybook.Stories.VariationGroup

  require Phoenix.LiveViewTest

  @step ~r/<section\b[^>]*\bclass="[^"]*\bpsb-user-flow__step\b[^"]*"[^>]*>/
  @caption ~r/<(h2|p)\b[^>]*\bclass="psb-user-flow__(?:step-title|description)"[^>]*>(.*?)<\/\1>/s

  @opening_tag ~r/<([a-z][\w-]*)((?:[^>"']|"[^"]*"|'[^']*')*)>/
  @selector ~r/\A([a-z][\w-]*)?((?:\.[\w-]+|\[[\w-]+(?:="[^"]*")?\])*)\z/

  @doc """
  A story's states and the element ids on its page. A page story's states are
  its `psb-user-flow__step` sections; a component story's are its variations.
  """
  def read_story(path) do
    with {:ok, story} <- load(path), do: {:ok, read_story(story.storybook_type(), story)}
  end

  @doc "A page story drawn whole, with the element ids on it."
  def render_page(path) do
    with {:ok, story} <- load(path),
         :page <- story.storybook_type() do
      html = draw_page(story)

      {:ok, %{html: html, ids: element_ids(html)}}
    else
      _ -> :error
    end
  end

  defp load(path) do
    case ThreadlinePhoenixWeb.Storybook.load_story(path) do
      {:ok, story} -> {:ok, story}
      _ -> :error
    end
  end

  defp draw_page(story) do
    fn assigns -> story.render(assigns) end
    |> Phoenix.LiveViewTest.render_component(%{})
    |> on_page()
  end

  defp read_story(:page, story) do
    html = draw_page(story)

    %{states: page_states(html), ids: element_ids(html)}
  end

  defp read_story(:component, story) do
    states =
      Map.new(variations(story), fn variation ->
        {Atom.to_string(variation.id),
         %{
           captions: List.wrap(variation.description),
           preview: story |> markup(variation) |> on_page()
         }}
      end)

    %{states: states, ids: states |> Map.values() |> Enum.flat_map(&element_ids(&1.preview))}
  end

  @doc "Styles, scripts and inert templates draw nothing."
  def on_page(html),
    do: String.replace(html, ~r/<(style|script|template)\b[^>]*>.*?<\/\1>/s, "")

  def element_ids(html),
    do: ~r/\sid="([^"]*)"/ |> Regex.scan(html, capture: :all_but_first) |> List.flatten()

  @doc "The `psb-user-flow__step` sections of a page, by id."
  def page_states(html) do
    starts = for [{at, _}] <- Regex.scan(@step, html, return: :index), do: at
    ends = Enum.drop(starts, 1) ++ [byte_size(html)]

    starts
    |> Enum.zip(ends)
    |> Map.new(fn {from, to} ->
      section = binary_part(html, from, to - from)
      [_, id] = Regex.run(~r/\A<section\b[^>]*?\sid="([^"]*)"/, section)
      captions = for [_, _, text] <- Regex.scan(@caption, section), do: plain_text(text)

      {id, %{captions: captions, preview: String.replace(section, @caption, "")}}
    end)
  end

  defp variations(story) do
    Enum.flat_map(story.variations(), fn
      %VariationGroup{variations: grouped} -> grouped
      variation -> [variation]
    end)
  end

  defp markup(story, variation) do
    ThreadlinePhoenixWeb.Storybook
    |> RenderingContext.build(story, %{variation | template: false}, %{})
    |> ComponentRenderer.render()
    |> Phoenix.HTML.Safe.to_iodata()
    |> IO.iodata_to_binary()
  end

  @doc "The words a preview shows. A text field shows its value, so that counts too."
  def screen_text(html) do
    html
    |> String.replace(~r/<input\b[^>]*>/, fn input ->
      with true <- Regex.match?(~r/\stype="(text|datetime-local)"/, input),
           [_, value] <- Regex.run(~r/\svalue="([^"]*)"/, input) do
        " #{value} "
      else
        _ -> ""
      end
    end)
    |> plain_text()
  end

  @doc "The words on screen: no tags, entities decoded, spaces collapsed."
  def plain_text(html) do
    html
    |> String.replace(~r/<[^>]*>/, "")
    |> unescape()
    |> String.replace(~r/\s+/, " ")
    |> String.trim()
  end

  @doc "The entities HTML escaping writes, decoded."
  def unescape(text) do
    text
    |> String.replace("&#39;", "'")
    |> String.replace("&quot;", ~s("))
    |> String.replace("&lt;", "<")
    |> String.replace("&gt;", ">")
    |> String.replace("&amp;", "&")
  end

  @doc "How many opening tags match a tag, classes and attributes."
  def match_count(html, selector) do
    [_, tag, rest] =
      Regex.run(@selector, selector) ||
        ExUnit.Assertions.flunk("#{selector} is not a selector this test can read")

    attributes = Regex.scan(~r/\[([\w-]+)(?:="([^"]*)")?\]/, rest)

    classes =
      ~r/\.([\w-]+)/
      |> Regex.scan(String.replace(rest, ~r/\[[^\]]*\]/, ""), capture: :all_but_first)
      |> List.flatten()

    Enum.count(Regex.scan(@opening_tag, html), fn [_, name, body] ->
      (tag == "" or tag == name) and classes -- class_list(body) == [] and
        Enum.all?(attributes, &attribute?(body, &1))
    end)
  end

  defp class_list(body) do
    case Regex.run(~r/\sclass="([^"]*)"/, body) do
      [_, classes] -> String.split(classes)
      nil -> []
    end
  end

  defp attribute?(body, [_, name]), do: Regex.match?(~r/\s#{name}(?=[\s=\/]|\z)/, body)
  defp attribute?(body, [_, name, value]), do: String.contains?(body, ~s( #{name}="#{value}"))
end
