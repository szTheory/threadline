defmodule ThreadlinePhoenixWeb.Storybook.Components.Forms.InputControlStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    nil
  end

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Control component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        `Threadline.OperatorSurface.UI.Form.input/1` is the control on its own, with no label,
        error message or help text. [Text input](/dev/storybook/components/forms/input) and the
        other form stories show it with those, through `UI.Form.field/1`. A control used alone
        needs an accessible name, given here with `aria-label`. Request IDs come from
        `Fixtures.replydock_correlation_refs/0`.
        """)
    }
  end

  def function, do: &UI.Form.input/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" surface="transparent" class="tl-storybook-layout-row">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    refs = Fixtures.replydock_correlation_refs()
    request = %{name: "filter[correlation_id]", "aria-label": "Request or job ID"}

    reviewed = %{
      type: "checkbox",
      name: "scope_reviewed",
      "aria-label": "I reviewed the export’s scope"
    }

    note =
      "Kept ticket #4521 open while the carrier reissued the return label.\n" <>
        "Order 東京-42 is waiting for the corrected label."

    [
      %Variation{
        id: :text,
        description: "Text, with a value",
        attributes: Map.put(request, :value, refs.ordinary)
      },
      %Variation{
        id: :select,
        description: "A list of choices, with one selected",
        attributes: %{
          type: "select",
          name: "filter[table]",
          "aria-label": "Table",
          value: "ticket_replies",
          options: [
            {"Choose table", ""},
            {"tickets", "tickets"},
            {"ticket_replies", "ticket_replies"}
          ]
        }
      },
      %Variation{
        id: :textarea,
        description: "Several lines of text",
        attributes: %{
          type: "textarea",
          name: "review_note",
          "aria-label": "Review note",
          value: note
        }
      },
      %Variation{
        id: :date_and_time,
        description: "A date and time, with its calendar button",
        attributes: %{
          type: "datetime-local",
          name: "filter[to]",
          "aria-label": "To",
          value: "2026-05-28T00:00"
        }
      },
      %Variation{
        id: :unchecked,
        description: "A checkbox, unchecked",
        attributes: Map.put(reviewed, :value, false)
      },
      %Variation{
        id: :checked,
        description: "A checkbox, checked",
        attributes: Map.put(reviewed, :value, true)
      },
      %Variation{
        id: :disabled,
        description: "Unavailable while reconnecting",
        attributes: Map.merge(request, %{value: refs.ordinary, disabled: true})
      },
      %Variation{
        id: :invalid,
        description: "A required name is missing",
        attributes: %{
          name: "name",
          "aria-label": "Saved search name",
          "aria-invalid": "true",
          value: ""
        }
      }
    ]
  end
end
