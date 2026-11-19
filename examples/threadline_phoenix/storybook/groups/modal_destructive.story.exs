defmodule ThreadlinePhoenixWeb.Storybook.Groups.ModalDestructiveStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.UI

  def doc do
    sample = Fixtures.group_sample("modal_destructive")

    """
    Destructive Modal group

    The production modal keeps the existing retention warning and destructive action
    together. These examples were previously shown in both the Groups and Patterns
    galleries.

    Fixture identity: `#{sample.story_id}`; fixture key: `#{sample.fixture_key}`.
    No mounted product route or operator job is claimed. The modal is a static,
    already-visible preview; its button does not run retention or mutate data.
    Accessibility: the modal has a named heading and description.
    Theme support: Threadline's light and dark previews.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :modal_sample, Fixtures.group_sample("modal_destructive"))

    ~H"""
    <.threadline_preview theme="dark">
      <UI.Display.card variant="danger">
        <UI.Overlay.modal id="group-destructive-modal" show>
          <UI.Display.stack>
            <h2 id="group-destructive-modal-title" class="tl-detail-header__title">
              Prune retention window permanently?
            </h2>
            <p id="group-destructive-modal-description" class="tl-page__lede">
              <%= @modal_sample.body %>
            </p>
            <UI.Actions.button type="button" variant="danger">
              Prune records permanently
            </UI.Actions.button>
          </UI.Display.stack>
        </UI.Overlay.modal>
      </UI.Display.card>
    </.threadline_preview>
    """
  end
end
