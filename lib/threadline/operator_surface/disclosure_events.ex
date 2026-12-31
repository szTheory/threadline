if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.DisclosureEvents do
    @moduledoc false

    # Bindings for a disclosure whose open state the LiveView holds.
    #
    # LiveView drops a click on an element still waiting for its reply, while the
    # browser toggles the `<details>` anyway. So the `<details>` sends the event
    # and its summary only asks it to. The summary is never left waiting, every
    # toggle is reported, and LiveView holds patches to the element until the
    # last reply.

    alias Phoenix.LiveView.JS

    @attribute "data-tl-toggle"

    @doc false
    # Goes on the `<details>`, under `data-tl-toggle`.
    def toggle(event, value), do: JS.push(event, value: value)

    @doc false
    # Goes on the summary's `phx-click`, with the `<details>` element's id.
    def ask(id), do: JS.exec(@attribute, to: "#" <> id)
  end
end
