if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.StartLive do
    @moduledoc false

    use Phoenix.LiveView

    Module.register_attribute(__MODULE__, :ui_form_policy, persist: true)
    @ui_form_policy :formless

    # Keep the mount entry and its authorization hook for existing links.
    def handle_params(_params, uri, socket) do
      %{path: path, query: query} = URI.parse(uri)
      timeline_path = String.trim_trailing(path, "/") <> "/timeline"
      location = URI.to_string(%URI{path: timeline_path, query: query})

      {:noreply, redirect(socket, to: location)}
    end

    def render(assigns), do: ~H""
  end
end
