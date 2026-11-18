defmodule ThreadlinePhoenixWeb.Storybook.Components.Forms.HelpStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Help component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These examples render the production `UI.Form.help/1` function with a local textbox whose
        `aria-describedby` points to the rendered help text. This static example does not validate
        or submit host form data.

        Fixture provenance: the ordinary guidance comes from `component_assigns("forms")`; long
        and non-ASCII examples use `Fixtures.sample("long_string")` and
        `Fixtures.sample("non_ascii")`.
        """)
    }
  end

  def function, do: &UI.Form.help/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    help_template("storybook-help-target-ordinary", "help-story-single-ordinary")
  end

  def variations do
    forms = Fixtures.component_assigns("forms")

    [
      %Variation{
        id: :ordinary,
        description: "Help text for the ordinary Audit Action field.",
        note: "The field's `aria-describedby` references this help component's ID.",
        slots: [forms.help],
        template: help_template("storybook-help-target-ordinary", "help-story-single-ordinary")
      },
      %Variation{
        id: :long_text,
        description: "Long guidance associated with a text field.",
        note: "Uses the shared `long_string` sample to inspect wrapping at narrow widths.",
        slots: [Fixtures.sample("long_string")],
        template: help_template("storybook-help-target-long", "help-story-single-long-text")
      },
      %Variation{
        id: :non_ascii,
        description: "Guidance containing names and non-ASCII text.",
        note: "Uses the shared `non_ascii` sample; the paired textbox remains an inert example.",
        slots: [Fixtures.sample("non_ascii")],
        template: help_template("storybook-help-target-non-ascii", "help-story-single-non-ascii")
      }
    ]
  end

  defp help_template(input_id, help_id) do
    """
    <.threadline_preview theme="dark">
      <div class="tl-field">
        <label class="tl-label" for="#{input_id}">Audit Action</label>
        <input id="#{input_id}" name="audit_action" type="text" value="ticket.reopened" aria-describedby="#{help_id}" class="tl-control" />
        <.psb-variation />
      </div>
    </.threadline_preview>
    """
  end
end
