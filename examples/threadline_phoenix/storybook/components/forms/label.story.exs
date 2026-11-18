defmodule ThreadlinePhoenixWeb.Storybook.Components.Forms.LabelStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Label component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These examples render the production `UI.Form.label/1` function with a local native
        textbox for each label's `for` relationship. The controls do not submit to the host app.

        Fixture provenance: the ordinary label comes from `component_assigns("forms")`; long and
        non-ASCII labels use `Fixtures.sample("long_string")` and `Fixtures.sample("non_ascii")`.
        """)
    }
  end

  def function, do: &UI.Form.label/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    label_template("storybook-label-target-ordinary")
  end

  def variations do
    forms = Fixtures.component_assigns("forms")

    [
      %Variation{
        id: :ordinary,
        description: "Label for the ordinary Audit Action text field.",
        note: "The label points to a local textbox so its native `for` relationship is visible.",
        attributes: %{for: "storybook-label-target-ordinary"},
        slots: [forms.field.label],
        template: label_template("storybook-label-target-ordinary")
      },
      %Variation{
        id: :long_text,
        description: "Long audit context used as a form label.",
        note: "Uses the shared `long_string` sample to inspect wrapping at narrow widths.",
        attributes: %{for: "storybook-label-target-long"},
        slots: [Fixtures.sample("long_string")],
        template: label_template("storybook-label-target-long")
      },
      %Variation{
        id: :non_ascii,
        description: "Label containing names and non-ASCII text.",
        note: "Uses the shared `non_ascii` sample; the paired textbox remains an inert example.",
        attributes: %{for: "storybook-label-target-non-ascii"},
        slots: [Fixtures.sample("non_ascii")],
        template: label_template("storybook-label-target-non-ascii")
      }
    ]
  end

  defp label_template(input_id) do
    """
    <.threadline_preview theme="dark">
      <div class="tl-field">
        <.psb-variation />
        <input id="#{input_id}" name="audit_action" type="text" value="ticket.reopened" class="tl-control" />
      </div>
    </.threadline_preview>
    """
  end
end
