defmodule ThreadlinePhoenixWeb.Storybook.CoveragePreview do
  @moduledoc false
  use Phoenix.Component

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias Threadline.OperatorSurface.Components.UnsupportedView
  alias Threadline.OperatorSurface.Live.CoverageLive.Page
  alias Threadline.OperatorSurface.Unsupported

  attr(:scene, :map, required: true)
  attr(:id_prefix, :string, required: true)

  @doc "The Coverage screen for one scene, with inert controls."
  def screen(assigns) do
    ~H"""
    <.operator_screen
      current={:coverage}
      coverage={@scene.snapshot}
      coverage_schema={@scene.header_schema}
      coverage_enabled={@scene.scene != :not_enabled}
      policy_enabled
      evidence_enabled
      exports_enabled
      id_prefix={@id_prefix}
    >
      <%= if @scene.scene == :not_enabled do %>
        <UnsupportedView.unsupported_view
          descriptor={Unsupported.descriptor(:coverage_unavailable)}
        />
      <% else %>
        <.body scene={@scene} id_prefix={@id_prefix} />
      <% end %>
    </.operator_screen>
    """
  end

  attr(:scene, :map, required: true)
  attr(:id_prefix, :string, required: true)

  @doc "The Coverage page below the app header for one scene, with inert controls."
  def body(assigns) do
    ~H"""
    <Page.body
      schema_param={@scene.schema}
      form_error={@scene.form_error}
      public?
      snapshot={@scene.snapshot}
      available_schemas={@scene.available_schemas}
      base_path={@scene.base_path}
      open_fixes={@scene.open_fixes}
      schema_select_id={"#{@id_prefix}-schema"}
      static_preview
    />
    """
  end
end
