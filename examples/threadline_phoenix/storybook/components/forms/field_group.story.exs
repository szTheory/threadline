defmodule ThreadlinePhoenixWeb.Storybook.Components.Forms.FieldGroupStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Field Group component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `UI.Form.field_group/1` with related native
        checkbox controls. The examples are static and do not submit form data.

        Fixture provenance: the ordinary checkbox label comes from
        `Fixtures.component_assigns("forms").checkbox`; the long legend uses
        `Fixtures.sample("long_string")`.
        """)
    }
  end

  def function, do: &UI.Form.field_group/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme="dark">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    checkbox = Fixtures.component_assigns("forms").checkbox
    long_legend = Fixtures.sample("long_string")

    [
      %Variation{
        id: :ordinary,
        description: "Related export controls inside an ordinary filter group.",
        note: "The production fieldset and legend provide the group name; controls stay local.",
        attributes: %{legend: "Export options"},
        slots: [checkbox_slot("field-group-story-single-ordinary", checkbox.label)]
      },
      %Variation{
        id: :long_legend,
        description: "Long legend wraps while keeping the checkbox in its group.",
        note: "Uses the shared long_string sample as the legend text.",
        attributes: %{legend: long_legend},
        slots: [checkbox_slot("field-group-story-single-long-legend", checkbox.label)]
      }
    ]
  end

  defp checkbox_slot(id, label) do
    """
    <label class="tl-radio__label" for="#{id}-checkbox">
      <input id="#{id}-checkbox" name="include_redacted" type="checkbox" class="tl-checkbox" />
      #{label}
    </label>
    """
  end
end
