defmodule ThreadlinePhoenixWeb.StorybookCoverageManifest do
  @moduledoc """
  Every shared component that has no story, one line each.

  `pending` names the phase that writes the story. `exempt` says why none is
  needed. `storybook_coverage_test.exs` fails when something is missing and not
  listed here, when a listed entry gains its story, when an entry names nothing
  that exists, and when a reason is blank.
  """

  alias Threadline.OperatorSurface.{Components, Script, Style, UI}

  def entries, do: primitives()

  def screen_folders, do: %{}

  defp primitives do
    [
      pending(274, Components.Icon, :icon),
      pending(274, Components.Logo, :compact),
      pending(274, Components.SurfaceHeader, :surface_header),
      pending(274, Components.UnsupportedView, :unsupported_view),
      pending(274, UI.Data, :data_state),
      pending(274, UI.Data, :empty_state),
      pending(274, UI.Data, :error_state),
      pending(274, UI.Data, :loading_state),
      pending(274, UI.Display, :inline_copy),
      pending(274, UI.Display, :value),
      pending(274, UI.Form, :input),
      pending(274, UI.Page, :shell),
      exempt(Script, :js, "Writes the copy script tag. It draws nothing."),
      exempt(Style, :css, "Writes the stylesheet tag. It draws nothing."),
      exempt(
        UI.Overlay,
        :clipboard_toast_templates,
        "Writes hidden markup that the copy script clones into UI.Overlay.toast/1, which has a story."
      )
    ]
  end

  defp pending(phase, module, name), do: {{:component, module, name}, {:pending, phase}}

  defp exempt(module, name, reason), do: {{:component, module, name}, {:exempt, reason}}
end
