defmodule ThreadlinePhoenixWeb.Storybook.RetentionPreview do
  @moduledoc false
  use Phoenix.Component

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias Threadline.OperatorSurface.Components.UnsupportedView
  alias Threadline.OperatorSurface.Live.RetentionHistoryLive.Components
  alias Threadline.OperatorSurface.{UI, Unsupported}

  attr(:scene, :map, required: true)

  def screen(assigns) do
    ~H"""
    <.operator_screen
      current={:retention}
      policy_enabled={@scene.scene != :denied}
      id_prefix={@scene.table_id}
    >
      <%= if @scene.scene == :denied do %>
        <UnsupportedView.unsupported_view
          descriptor={Unsupported.descriptor(:retention_unavailable)}
          base_path="/audit"
          static_preview
        />
      <% else %>
        <Components.retention_page
          preview={@scene.preview}
          preview_state={@scene.preview_state}
          runs_state={runs_state(@scene)}
          retention_summary={@scene.retention_summary}
          retention_actions={@scene.retention_actions}
          runs={@scene.runs}
          runs_count={@scene.runs_count}
          default_limit={@scene.default_limit}
          streamed={@scene.streamed}
          table_id={@scene.table_id}
          static_preview
        >
          <:preview_action>
            <UI.Actions.button variant={if @scene.preview_state == :ready, do: "secondary", else: "primary"} disabled>
              {if @scene.preview_state == :ready, do: "Refresh estimate", else: "Preview retention"}
            </UI.Actions.button>
          </:preview_action>
          <:review_action>
            <UI.Actions.button variant="primary" disabled>Review and confirm</UI.Actions.button>
          </:review_action>
          <:refresh_action>
            <UI.Actions.button disabled>Refresh retention history</UI.Actions.button>
          </:refresh_action>
        </Components.retention_page>
      <% end %>
    </.operator_screen>
    """
  end

  defp runs_state(%{scene: :loading}), do: :loading
  defp runs_state(%{scene: :error}), do: :error
  defp runs_state(%{runs: []}), do: :empty
  defp runs_state(_scene), do: :loaded
end
