defmodule ThreadlinePhoenixWeb.Storybook.Groups.DetailHeaderStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.UI

  def doc do
    sample = Fixtures.group_sample("detail_header")

    """
    Detail Header group

    Two production detail headers retain the transaction and ticket-reply examples
    previously shown in both the Groups and Patterns galleries. Both keep their long
    correlation reference visible through the shared reference renderer.

    Fixture identity: `#{sample.story_id}`; fixture key: `#{sample.fixture_key}`.
    No mounted product route or operator job is claimed. This static Storybook page
    does not load transaction data, navigate, or perform copy behavior.
    Accessibility: metadata keys remain paired with their values and actions are
    named buttons. Theme support: Threadline's light and dark previews.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :long_id, Fixtures.sample("long_id"))

    ~H"""
    <.threadline_preview theme="dark">
      <UI.Display.stack gap="section">
        <UI.Display.card>
          <UI.Page.detail_header title="Transaction detail group">
            <:metadata key="Audit Transaction">
              <UI.Display.ref
                value={@long_id}
                kind="correlation"
                copy_label="Copy grouped detail reference"
              />
            </:metadata>
            <:metadata key="Actor">support.operator@example.invalid</:metadata>
            <:actions>
              <UI.Actions.button type="button" variant="secondary">Compare changes</UI.Actions.button>
            </:actions>
          </UI.Page.detail_header>
        </UI.Display.card>

        <UI.Display.card>
          <UI.Page.detail_header title="Ticket reply changed">
            <:metadata key="Audit Transaction">
              <UI.Display.ref
                value={@long_id}
                kind="correlation"
                copy_label="Copy pattern Audit Transaction reference"
              />
            </:metadata>
            <:actions>
              <UI.Actions.button type="button" variant="secondary">Return</UI.Actions.button>
            </:actions>
          </UI.Page.detail_header>
        </UI.Display.card>
      </UI.Display.stack>
    </.threadline_preview>
    """
  end
end
