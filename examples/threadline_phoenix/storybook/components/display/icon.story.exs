defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.IconStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.Components.Icon
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  @groups [
    {:navigation, "Moving around",
     [:arrow_left, :arrow_right, :chevron_down, :chevron_right, :kebab, :close]},
    {:actions, "Working with results",
     [:search, :funnel, :filter_x, :copy, :download, :refresh, :trash]},
    {:states, "Reporting a state",
     [:check, :success, :info, :warning, :error, :cloud_off, :eye_off, :lock]},
    {:records, "Records and time", [:archive, :evidence, :history, :clock, :calendar, :shield]},
    {:display, "Display settings", [:globe, :monitor, :moon, :sun]}
  ]

  def doc do
    nil
  end

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Icon component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        Every name `Threadline.OperatorSurface.Components.Icon.icon/1` draws, grouped by what it
        is used for. The glyphs are decorative and hidden from assistive technology, so the
        control or message beside one carries the words. This page needs no fixture data.
        """)
    }
  end

  def function, do: &Icon.icon/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def variations do
    for {id, description, names} <- @groups do
      %VariationGroup{
        id: id,
        description: description,
        template: group_template(names),
        variations:
          for(
            name <- names,
            do: %Variation{id: name, description: inspect(name), attributes: %{name: name}}
          )
      }
    end
  end

  # One preview per group. The glyphs fill one column and these names the other,
  # both in the order of the group's list.
  defp group_template(names) do
    """
    <.threadline_preview theme_mode="storybook" surface="transparent">
      <div class="tl-storybook-icons">
        <.psb-variation-group />
        #{Enum.map_join(names, "\n", &"<code>#{&1}</code>")}
      </div>
    </.threadline_preview>
    """
  end
end
