defmodule ThreadlinePhoenixWeb.Storybook.Components.Actions.ButtonStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Button component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `Threadline.OperatorSurface.UI.Actions.button/1`
        function with deterministic examples. Fixture provenance is
        `ThreadlinePhoenixWeb.Storybook.Fixtures`.

        Static buttons are unbound previews. Host authorization, submissions, route transitions,
        and mutations remain owned by mounted application screens.
        """)
    }
  end

  def function, do: &UI.Actions.button/1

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
    button = Fixtures.component_assigns("primitives").button
    long_label = Fixtures.sample("long_string")

    [
      %Variation{
        id: :primary,
        description: "Primary button for opening an audit transaction.",
        note:
          "Uses the existing primary_label fixture. The preview has no host mutation attached.",
        attributes: %{id: "button-primary", variant: "primary"},
        slots: [button.primary_label]
      },
      %Variation{
        id: :secondary,
        description: "Secondary button for refreshing a timeline.",
        note:
          "Uses a stable operator-facing label; no refresh request is issued from this preview.",
        attributes: %{id: "button-secondary", variant: "secondary"},
        slots: ["Refresh Timeline"]
      },
      %Variation{
        id: :quiet_primary,
        description: "Quiet primary action for reviewing an audit action.",
        note: "Uses the production quiet-primary variant without adding a host action.",
        attributes: %{id: "button-quiet-primary", variant: "quiet-primary"},
        slots: ["Review Audit Action"]
      },
      %Variation{
        id: :danger,
        description: "Danger action shown beside a destructive operation.",
        note: "The preview button is inert and does not invoke retention or deletion.",
        attributes: %{id: "button-danger", variant: "danger"},
        slots: ["Prune old Audit Changes"]
      },
      %Variation{
        id: :ghost,
        description: "Low-emphasis ghost action for dismissing a local choice.",
        note: "The label is illustrative; this static button does not dismiss a host workflow.",
        attributes: %{id: "button-ghost", variant: "ghost"},
        slots: ["Cancel"]
      },
      %Variation{
        id: :icon,
        description: "Compact icon action with an explicit accessible name.",
        note:
          "The icon is decorative; the accessible name is supplied by the host as More actions.",
        attributes: %{id: "button-icon", variant: "icon", "aria-label": "More actions"},
        slots: [
          ~s|<svg aria-hidden="true" class="tl-icon" viewBox="0 0 24 24"><circle cx="5" cy="12" r="1.5"/><circle cx="12" cy="12" r="1.5"/><circle cx="19" cy="12" r="1.5"/></svg>|
        ]
      },
      %Variation{
        id: :compact,
        description: "Compact-spacing button that retains the standard hit area.",
        note: "Uses the production compact modifier without changing the component contract.",
        attributes: %{id: "button-compact", compact: true},
        slots: ["Quick filters"]
      },
      %Variation{
        id: :disabled,
        description: "Disabled refresh button while its source is unavailable.",
        note:
          "Uses the existing disabled_label fixture; disabled state is a real native attribute, not a simulated request failure.",
        attributes: %{id: "button-disabled", variant: "secondary", disabled: true},
        slots: [button.disabled_label]
      },
      %Variation{
        id: :long_label,
        description: "Primary button with a long audit transaction label.",
        note:
          "Uses the long_string fixture to check wrapping at narrow widths; it remains an inert static preview.",
        attributes: %{id: "button-long-label", variant: "primary"},
        slots: [long_label]
      }
    ]
  end
end
