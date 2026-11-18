defmodule ThreadlinePhoenixWeb.Storybook.Components.Forms.SwitchStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Switch component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `UI.Form.switch/1` as a native checkbox with
        switch semantics and an associated label. Disabled means the control cannot be changed.
        The static examples do not update Timeline settings.

        Fixture provenance: `Fixtures.component_assigns("forms").switch` and
        `Fixtures.sample("disabled")`.
        """)
    }
  end

  def function, do: &UI.Form.switch/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    switch_template("Show stale Timeline entries", "switch-story-single-checked")
  end

  def variations do
    switch = Fixtures.component_assigns("forms").switch
    disabled = Fixtures.sample("disabled")

    [
      %Variation{
        id: :checked,
        description: "Checked switch for showing stale Timeline entries.",
        note: "The current checked state and name come from the shared forms fixture.",
        attributes: %{id: "switch-story-single-checked", name: switch.name, value: true},
        template: switch_template(switch.label, "switch-story-single-checked")
      },
      %Variation{
        id: :unchecked,
        description: "Unchecked switch while hiding stale Timeline entries.",
        note: "The unchecked state remains a native checkbox with `aria-checked=false`.",
        attributes: %{id: "switch-story-single-unchecked", name: switch.name, value: false},
        template: switch_template(switch.label, "switch-story-single-unchecked")
      },
      %Variation{
        id: :disabled,
        description: "Disabled switch while the source is reconnecting.",
        note:
          "Uses the existing disabled boundary fixture without implying a mounted connection.",
        attributes: %{
          id: "switch-story-single-disabled",
          name: switch.name,
          value: switch.checked,
          disabled: disabled.disabled
        },
        template: switch_template(switch.label, "switch-story-single-disabled")
      }
    ]
  end

  defp switch_template(label, input_id) do
    """
    <.threadline_preview theme="dark">
      <label class="tl-switch-story-label" for="#{input_id}">#{label}</label>
      <.psb-variation />
    </.threadline_preview>
    """
  end
end
