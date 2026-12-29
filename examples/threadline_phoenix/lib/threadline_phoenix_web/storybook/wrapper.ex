defmodule ThreadlinePhoenixWeb.Storybook.Wrapper do
  @moduledoc false

  use Phoenix.Component

  alias Threadline.OperatorSurface.UI

  @doc false
  attr(:theme, :string, default: "dark", values: ~w(dark light system))
  attr(:theme_mode, :string, default: "fixed", values: ~w(fixed storybook))
  attr(:surface, :string, default: "theme", values: ~w(theme transparent))
  attr(:inset, :boolean, default: false)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  def threadline_preview(assigns) do
    ~H"""
    <div
      class="threadline-ui"
      data-tl-theme={if @theme_mode == "storybook", do: "storybook", else: @theme}
      data-threadline-theme-mode={@theme_mode}
      data-threadline-preview-surface={@surface}
      data-threadline-storybook-preview="true"
    >
      <Threadline.OperatorSurface.Style.css />
      <UI.Overlay.clipboard_toast_templates />
      <div class={["tl-storybook-preview", @inset && "tl-storybook-preview--inset", @class]} data-threadline-preview-container="true" {@rest}>
        <%= render_slot(@inner_block) %>
      </div>
    </div>
    """
  end

  @doc false
  attr(:base_path, :string, default: "/audit")
  attr(:current, :atom, required: true)
  attr(:coverage, :map, default: %{uncovered_count: 0})
  attr(:coverage_schema, :string, default: "public")
  attr(:coverage_enabled, :boolean, default: false)
  attr(:policy_enabled, :boolean, default: false)
  attr(:evidence_enabled, :boolean, default: false)
  attr(:exports_enabled, :boolean, default: false)
  attr(:scoped, :boolean, default: false)
  attr(:static_preview, :boolean, default: true)
  attr(:script, :boolean, default: false)
  attr(:id_prefix, :string, default: "tl")
  attr(:display_preferences, :boolean, default: false)
  attr(:time, :string, default: "utc")
  slot(:inner_block, required: true)

  def operator_screen(assigns) do
    ~H"""
    <div
      data-threadline-screen-preview="true"
      data-threadline-static-preview={@static_preview && "true"}
    >
      <UI.Page.shell
        theme="storybook"
        header_theme="dark"
        theme_mode="storybook"
        base_path={@base_path}
        current={@current}
        coverage={@coverage}
        coverage_schema={@coverage_schema}
        coverage_enabled={@coverage_enabled}
        policy_enabled={@policy_enabled}
        evidence_enabled={@evidence_enabled}
        exports_enabled={@exports_enabled}
        display_preferences_enabled={@display_preferences}
        time={@time}
        static_preview={@static_preview}
        script={@script}
        scoped={@scoped}
        scope={if @scoped, do: %{access: :support_read_only}, else: nil}
        id_prefix={@id_prefix}
      >
        <%= render_slot(@inner_block) %>
      </UI.Page.shell>
    </div>
    """
  end
end
