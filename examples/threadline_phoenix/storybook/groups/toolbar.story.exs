defmodule ThreadlinePhoenixWeb.Storybook.Groups.ToolbarStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.UI

  def doc do
    sample = Fixtures.group_sample("toolbar")

    """
    Toolbar group

    A focused production toolbar with a populated Audit Action filter and a disabled
    variation. These examples were previously shown in both the Groups and Patterns
    galleries.

    Fixture identity: `#{sample.story_id}`; fixture key: `#{sample.fixture_key}`.
    No mounted product route or operator job is claimed. This static Storybook page
    does not submit filters, query host data, or establish authorization behavior.
    Accessibility: the disabled variation uses actual disabled controls; labels stay
    associated with their fields. Theme support: Threadline's light and dark previews.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :disabled, Fixtures.sample("disabled"))

    ~H"""
    <.threadline_preview theme="light">
      <UI.Display.stack gap="section">
        <UI.Display.card>
          <UI.Page.toolbar>
            <UI.Form.field
              id="group-toolbar-filter"
              name="group_toolbar_filter"
              label="Filter Audit Actions"
              value="ticket.reopened"
              help_text="Use an exact Audit Action name, such as ticket.reopened."
            />
            <UI.Actions.button type="button" variant="primary">Apply filters</UI.Actions.button>
            <UI.Actions.button type="button" variant="secondary">Reset</UI.Actions.button>
          </UI.Page.toolbar>
        </UI.Display.card>

        <UI.Display.card>
          <UI.Page.toolbar disabled={@disabled.disabled}>
            <UI.Form.field
              id="group-toolbar-filter-disabled"
              name="group_toolbar_filter_disabled"
              label="Audit Action"
              value="ticket.reopened"
              disabled={@disabled.disabled}
            />
            <UI.Actions.button type="button" disabled={@disabled.disabled}>
              Apply filters
            </UI.Actions.button>
            <UI.Actions.button type="button" variant="secondary" disabled={@disabled.disabled}>
              Reset
            </UI.Actions.button>
          </UI.Page.toolbar>
        </UI.Display.card>
      </UI.Display.stack>
    </.threadline_preview>
    """
  end
end
