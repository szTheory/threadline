defmodule ThreadlinePhoenixWeb.Storybook.EvidencePreview do
  @moduledoc false

  use Phoenix.Component

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias Threadline.OperatorSurface.Live.EvidenceLive

  attr(:fixture, :map, required: true)

  @doc false
  def screen(assigns) do
    ~H"""
    <.operator_screen
      current={:evidence}
      evidence_enabled={@fixture.evidence_enabled}
      policy_enabled
      exports_enabled={@fixture.exports_enabled}
      id_prefix="evidence-screen"
    >
      <EvidenceLive.presentation
        evidence_enabled={@fixture.evidence_enabled}
        base_path={@fixture.base_path}
        request={@fixture.request}
        groups={@fixture.groups}
        read_unavailable={@fixture.read_unavailable}
        form_error={@fixture.form_error}
        exports_enabled={@fixture.exports_enabled}
        static_preview={true}
      />
    </.operator_screen>
    """
  end
end
