defmodule ThreadlinePhoenixWeb.Storybook.Components.Forms.ErrorSummaryStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Error Summary component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `UI.Form.error_summary/1` with local target fields
        so each summary link resolves inside the preview. The static story does not verify the
        mounted focus lifecycle, submit a form, or validate host data.

        Fixture provenance: the ordinary retention message uses
        `Fixtures.component_assigns("forms").error`; the long state uses
        `Fixtures.sample("long_string")`.
        """)
    }
  end

  def function, do: &UI.Form.error_summary/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme="dark">
      <.psb-variation />
      <div class="tl-field">
        <label class="tl-label" for="audit-action">Audit Action</label>
        <input id="audit-action" name="audit_action" type="text" value="ticket.reopened" class="tl-control" />
      </div>
      <div class="tl-field">
        <label class="tl-label" for="retention-policy">Retention policy</label>
        <input id="retention-policy" name="retention_policy" type="text" value="standard" class="tl-control" />
      </div>
    </.threadline_preview>
    """
  end

  def variations do
    forms = Fixtures.component_assigns("forms")
    long_error = "Retention policy review: #{Fixtures.sample("long_string")}"

    [
      %Variation{
        id: :one_error,
        description: "One linked validation message for the Audit Action field.",
        note:
          "The local Audit Action control is the target; the story makes no focus or submission claim.",
        attributes: %{errors: [{"audit-action", "Choose an Audit Action before continuing."}]}
      },
      %Variation{
        id: :multiple_errors,
        description: "Two linked messages with a custom summary title.",
        note: "Each summary link points to a visible local target control in this preview.",
        attributes: %{
          errors: [
            {"audit-action", "Choose an Audit Action before continuing."},
            {"retention-policy", forms.error}
          ]
        },
        slots: ["<:title>There is a problem with this filter</:title>"]
      },
      %Variation{
        id: :long_error,
        description: "Long retention guidance remains linked to its field.",
        note: "Uses the shared long_string sample to inspect message wrapping at narrow widths.",
        attributes: %{errors: [{"retention-policy", long_error}]},
        slots: ["<:title>Review the retention policy value</:title>"]
      }
    ]
  end
end
