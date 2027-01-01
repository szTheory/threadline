defmodule ThreadlinePhoenixWeb.Storybook.Sections.StartCleanupStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias Threadline.OperatorSurface.Live.RetentionHistoryLive.Components
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  # What the mounted page shows when it refuses to start a cleanup.
  @refused "The cleanup didn’t start because your request couldn’t be recorded."

  def doc do
    "See what Start a cleanup shows before you confirm, and when it can't estimate or start."
  end

  def source_doc do
    """
    Job: `job.operator-retention-operations`. Route: `route.retention`.

    The previews render `RetentionHistoryLive.Components.start_cleanup_page/1`,
    the screen below the app header, with `retention_preview/1`, its estimate,
    and `prune_modal/1`, the confirmation dialog, drawn open. The Start a cleanup
    screen stories show the same situations inside the app.

    Fixtures: `Fixtures.operations_retention/1` with `:ordinary`, `:zero`,
    `:loading`, `:error` and `:empty`, `operations_retention_confirming/1` and
    `operations_retention_with_large_estimate/0`.

    Static previews: they do not check permissions, read the database or delete
    anything, and their buttons do nothing.
    """
  end

  def render(assigns) do
    states = [
      state(
        "records_to_delete",
        "Audit changes to delete",
        Fixtures.operations_retention(:ordinary)
      ),
      state(
        "confirmation_estimate",
        "The estimate in the confirmation",
        Fixtures.operations_retention(:ordinary)
      ),
      state(
        "confirmation",
        "The confirmation",
        Fixtures.operations_retention_confirming()
      ),
      state(
        "name_did_not_match",
        "The typed name did not match",
        Fixtures.operations_retention_confirming(:name_did_not_match)
      ),
      state("nothing_to_delete", "Nothing to delete", Fixtures.operations_retention(:zero)),
      state("estimating", "Estimating", Fixtures.operations_retention(:loading)),
      state("failed", "The estimate failed", Fixtures.operations_retention(:error)),
      state(
        "start_refused",
        "The cleanup couldn't start",
        Fixtures.operations_retention(:empty),
        @refused
      ),
      state("large_count", "A large count", Fixtures.operations_retention_with_large_estimate())
    ]

    assigns = assign(assigns, :states, states)

    ~H"""
    <div class="psb-user-flow psb-section-states">
      <section :for={state <- @states} id={state.id} class="psb-user-flow__step">
        <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href={"#" <> state.id}>{state.title}</a></h2>
        <%= if confirm = state.scene[:confirm] do %>
          <.threadline_preview theme_mode="storybook" class="tl-storybook-contained-dialog">
            <Components.prune_modal
              id={"start-cleanup-" <> state.id}
              policy_name={confirm.policy_name}
              preview={state.scene.preview}
              confirmation_error={confirm.error}
              static_preview
            />
          </.threadline_preview>
        <% else %>
          <.threadline_preview theme_mode="storybook" inset>
            <Components.retention_preview
              :if={state.id == "confirmation_estimate"}
              preview={state.scene.preview}
              state={:ready}
            />
            <%!-- The mounted page fills these slots with live buttons; the
                  preview shows the same controls without handlers. --%>
            <Components.start_cleanup_page
              :if={state.id != "confirmation_estimate"}
              preview={state.scene.preview}
              preview_state={state.scene.preview_state}
              window_label={state.scene.window_label}
              history_path="/audit/policy/retention"
              static_preview
            >
              <:notice :if={state.notice}>
                <UI.Display.alert variant="error">{state.notice}</UI.Display.alert>
              </:notice>
              <:preview_action>
                <button type="button" class="tl-button tl-button--secondary">Estimate deletions</button>
              </:preview_action>
              <:review_action>
                <button type="button" class="tl-button tl-button--primary">Start the cleanup</button>
              </:review_action>
            </Components.start_cleanup_page>
          </.threadline_preview>
        <% end %>
      </section>
    </div>
    """
  end

  defp state(id, title, scene, notice \\ nil),
    do: %{id: id, title: title, scene: scene, notice: notice}
end
