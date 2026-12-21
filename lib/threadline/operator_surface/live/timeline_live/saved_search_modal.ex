if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.TimelineLive.SavedSearchModal do
    @moduledoc false
    use Phoenix.Component

    alias Threadline.OperatorSurface.UI

    attr(:view, :map, required: true)
    attr(:error, :string, default: nil)

    def saved_search_delete_modal(assigns) do
      ~H"""
      <UI.Overlay.modal id="saved-search-delete-confirm" show={true} on_cancel={Phoenix.LiveView.JS.push("close-delete-view")}>
        <h2 id="saved-search-delete-confirm-title" class="tl-modal__title">Delete saved search</h2>
        <p id="saved-search-delete-confirm-description" class="tl-modal__body">
          Delete saved search “<%= @view.name %>”? This removes it from your saved searches.
        </p>
        <UI.Display.alert :if={@error} variant="error"><%= @error %></UI.Display.alert>
        <div class="tl-modal__actions">
          <button type="button" class="tl-button tl-button--secondary" phx-click="close-delete-view">
            Keep saved search
          </button>
          <button type="button" class="tl-button tl-button--danger" phx-click="confirm-delete-view" data-tl-mutating>
            <Threadline.OperatorSurface.Components.Icon.icon name={:trash} class="tl-button__icon" />
            Delete search
          </button>
        </div>
      </UI.Overlay.modal>
      """
    end
  end
end
