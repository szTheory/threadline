defmodule ThreadlinePhoenixWeb.Storybook.Components.LinkAdapter do
  @moduledoc """
  Keeps PhoenixStorybook's generated component name distinct from Phoenix.Component.link/1
  while delegating rendering to Threadline's production UI.Actions.link/1 component.
  """

  alias Threadline.OperatorSurface.UI

  def threadline_link(assigns), do: UI.Actions.link(assigns)
end
