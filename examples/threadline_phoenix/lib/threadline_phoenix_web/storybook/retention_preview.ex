defmodule ThreadlinePhoenixWeb.Storybook.RetentionPreview do
  @moduledoc false
  use Phoenix.Component

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias Threadline.OperatorSurface.Components.UnsupportedView
  alias Threadline.OperatorSurface.Live.RetentionHistoryLive.Components
  alias Threadline.OperatorSurface.Unsupported

  attr(:scene, :map, required: true)
  attr(:show_deletion, :boolean, default: true)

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
          base_path="/audit"
          static_preview
        />
      <% else %>
        <Components.retention_page
          preview={@scene.preview}
          preview_state={@scene.preview_state}
          runs_state={runs_state(@scene)}
          retention_actions={@scene.retention_actions}
          runs={@scene.runs}
          runs_count={@scene.runs_count}
          default_limit={@scene.default_limit}
          streamed={@scene.streamed}
          table_id={@scene.table_id}
          show_deletion={@show_deletion}
          window_label={Map.get(@scene, :window_label)}
          cleanup_mode={Map.get(@scene, :cleanup_mode)}
          interval_label={Map.get(@scene, :interval_label)}
          next_run_label={Map.get(@scene, :next_run_label)}
          saved_results={Map.get(@scene, :saved_results)}
          static_preview
        />
      <% end %>
    </.operator_screen>
    """
  end

  defp runs_state(%{scene: :loading}), do: :loading
  defp runs_state(%{scene: :error}), do: :error
  defp runs_state(%{runs: []}), do: :empty
  defp runs_state(_scene), do: :loaded
end
