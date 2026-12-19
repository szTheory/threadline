if Code.ensure_loaded?(Phoenix.Component) do
  defmodule Threadline.OperatorSurface.Components.UnsupportedView do
    @moduledoc false

    use Phoenix.Component

    alias Threadline.OperatorSurface.Components.Icon

    attr(:descriptor, :map, default: nil)
    attr(:title, :string, default: "View unavailable")

    attr(
      :body,
      :string,
      default: "This view is unavailable. Use the fallback command when provided."
    )

    attr(:icon, :atom, default: :info)
    attr(:fallback_label, :string, default: nil)
    attr(:fallback_value, :string, default: nil)

    def unsupported_view(assigns) do
      descriptor = assigns[:descriptor] || %{}

      assigns =
        assigns
        |> assign(:title, Map.get(descriptor, :title, assigns[:title]))
        |> assign(:body, Map.get(descriptor, :body, assigns[:body]))
        |> assign(:icon, Map.get(descriptor, :icon, assigns[:icon]))
        |> assign(:fallback_label, Map.get(descriptor, :fallback_label, assigns[:fallback_label]))
        |> assign(:fallback_value, Map.get(descriptor, :fallback_value, assigns[:fallback_value]))

      ~H"""
      <div class="tl-page-state tl-page-state--unavailable" role="alert">
        <Icon.icon :if={@icon} name={@icon} class="tl-page-state__icon" />
        <h1 class="tl-page-state__title">{@title}</h1>
        <p class="tl-page-state__body">{@body}</p>
        <div :if={@fallback_value} class="tl-page-state__fallback">
          <p class="tl-page-state__label">{@fallback_label || "Run in your app"}</p>
          <pre class="tl-code"><code>{@fallback_value}</code></pre>
        </div>
      </div>
      """
    end
  end
end
