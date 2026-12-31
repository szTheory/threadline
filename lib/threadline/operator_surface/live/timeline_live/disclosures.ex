if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.TimelineLive.Disclosures do
    @moduledoc false

    # The coverage poll patches the page every 30 seconds, and a patch removes
    # `open` from a `<details>` the server rendered closed. The LiveView holds
    # which Timeline disclosures are open, and still opens them for the two
    # reasons the page has: a lookup error and an active advanced filter.

    import Phoenix.Component, only: [assign: 3]

    alias Threadline.OperatorSurface.Live.TimelineLive.Helpers

    @doc false
    def init(socket),
      do: assign(socket, :disclosures, %{"lookup" => false, "more-filters" => false})

    # Only a name the page already holds can change, so a made-up one adds nothing.
    @doc false
    def toggle(socket, %{"name" => name}) do
      case socket.assigns.disclosures do
        %{^name => open?} -> put(socket, name, not open?)
        _ -> socket
      end
    end

    def toggle(socket, _params), do: socket

    # A changed filter set decides More filters again. The same filters leave the
    # operator's choice alone. Call this before the new filters are assigned.
    @doc false
    def filters_changed(socket, filters_raw) do
      if filters_raw == socket.assigns.filters_raw,
        do: socket,
        else: put(socket, "more-filters", Helpers.advanced_filter_count(filters_raw) > 0)
    end

    @doc false
    def lookup_failed(socket), do: put(socket, "lookup", true)

    defp put(socket, name, open?),
      do: assign(socket, :disclosures, %{socket.assigns.disclosures | name => open?})
  end
end
