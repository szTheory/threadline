defmodule ThreadlinePhoenixWeb.Storybook.RetentionPreview do
  @moduledoc false
  use Phoenix.Component

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias Threadline.OperatorSurface.Components.UnsupportedView
  alias Threadline.OperatorSurface.Live.RetentionHistoryLive.Components
  alias Threadline.OperatorSurface.UI
  alias Threadline.OperatorSurface.Unsupported

  attr(:scene, :map, required: true)

  def screen(assigns) do
    ~H"""
    <.operator_screen
      current={:retention}
      evidence_enabled={is_binary(@scene.retention_actions.evidence_path)}
      policy_enabled={@scene.scene != :denied}
      id_prefix={@scene.table_id}
    >
      <%= if @scene.scene == :denied do %>
        <UnsupportedView.unsupported_view
          descriptor={Unsupported.descriptor(:retention_unavailable)}
        />
      <% else %>
        <Components.retention_page
          runs_state={runs_state(@scene)}
          retention_actions={@scene.retention_actions}
          runs={@scene.runs}
          runs_count={@scene.runs_count}
          default_limit={@scene.default_limit}
          streamed={@scene.streamed}
          table_id={@scene.table_id}
          show_deletion={Map.get(@scene, :cleanup_mode) not in [:off, :stopped]}
          start_path="/audit/policy/retention/new"
          window_label={Map.get(@scene, :window_label)}
          cleanup_mode={Map.get(@scene, :cleanup_mode)}
          interval_label={Map.get(@scene, :interval_label)}
          next_run_label={Map.get(@scene, :next_run_label)}
          latest_failure_id={Map.get(@scene, :latest_failure_id)}
          saved_results={Map.get(@scene, :saved_results)}
          static_preview
        >
          <%!-- What the mounted page puts here after a start, from its flash. --%>
          <:notice :if={Map.get(@scene, :flash)}>
            <UI.Display.alert :if={@scene.flash[:error]} variant="error">
              {@scene.flash[:error]}
            </UI.Display.alert>
            <UI.Display.alert :if={@scene.flash[:info]} variant="success">
              {@scene.flash[:info]}
            </UI.Display.alert>
          </:notice>
          <:refresh_action>
            <button type="button" class="tl-button tl-button--secondary">
              <Threadline.OperatorSurface.Components.Icon.icon name={:refresh} class="tl-button__icon" />
              Refresh cleanup history
            </button>
          </:refresh_action>
        </Components.retention_page>
      <% end %>
    </.operator_screen>
    """
  end

  attr(:scene, :map, required: true)

  @doc """
  The screen that opens from Start a cleanup: estimate, then confirm. A scene
  with `:flash` shows why the cleanup didn't start, one with `:confirm` has the
  confirmation dialog open, and one with `:cleanup_active` holds the start.
  """
  def start_screen(assigns) do
    assigns = assign(assigns, :active, Map.get(assigns.scene, :cleanup_active, false))

    ~H"""
    <.operator_screen
      current={:retention}
      evidence_enabled={is_binary(@scene.retention_actions.evidence_path)}
      policy_enabled
      id_prefix={@scene.table_id}
    >
      <Components.start_cleanup_page
        preview={@scene.preview}
        preview_state={@scene.preview_state}
        window_label={Map.get(@scene, :window_label)}
        history_path="/audit/policy/retention"
        cleanup_active={@active}
        static_preview
      >
        <:notice :if={Map.get(@scene, :flash)}>
          <UI.Display.alert variant="error">{@scene.flash.error}</UI.Display.alert>
        </:notice>
        <%!-- The mounted page fills these slots with live buttons; the static
              preview shows the same controls without handlers. --%>
        <:preview_action>
          <button type="button" class="tl-button tl-button--secondary" disabled={@active}>Estimate deletions</button>
        </:preview_action>
        <:review_action>
          <button
            type="button"
            class="tl-button tl-button--primary"
            disabled={@active}
            aria-describedby={if @active, do: "start-cleanup-blocked"}
          >
            Start the cleanup
          </button>
        </:review_action>
      </Components.start_cleanup_page>
      <%!-- The dialog covers the preview, as it covers the mounted page. --%>
      <div :if={Map.get(@scene, :confirm)} class="psb-static-modal">
        <Components.prune_modal
          id={"#{@scene.table_id}-confirm"}
          policy_name={@scene.confirm.policy_name}
          preview={@scene.preview}
          confirmation_error={@scene.confirm.error}
          static_preview
        />
      </div>
    </.operator_screen>
    """
  end

  defp runs_state(%{scene: :loading}), do: :loading
  defp runs_state(%{scene: :error}), do: :error
  defp runs_state(%{runs: []}), do: :empty
  defp runs_state(_scene), do: :loaded
end
