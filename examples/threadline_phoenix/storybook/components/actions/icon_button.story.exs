defmodule ThreadlinePhoenixWeb.Storybook.Components.Actions.IconButtonStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias Phoenix.LiveView.JS
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    nil
  end

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Icon Button component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        Timeline uses this icon button to delete a saved search. In the preview, the button
        removes a sample search locally and lets you restore it. The full action stays in
        the button's accessible name.
        """)
    }
  end

  def function, do: &UI.Actions.icon_button/1

  def aliases, do: [JS]

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template, do: search_template(:default)

  def variations do
    icon =
      ~s|<Threadline.OperatorSurface.Components.Icon.icon name={:trash} />|

    [
      %Variation{
        id: :default,
        description: "Delete a saved Timeline search",
        attributes: %{
          "aria-label" => "Delete ReplyDock follow-up",
          class: "tl-button--ghost tl-button--danger",
          "phx-click":
            JS.hide(to: "#icon-button-search-default")
            |> JS.show(to: "#icon-button-reset-default", display: "inline-flex")
            |> JS.focus(to: "#icon-button-reset-default")
        },
        slots: [icon]
      },
      %Variation{
        id: :disabled,
        description: "Saved-search deletion paused",
        attributes: %{
          "aria-label" => "Delete ReplyDock follow-up",
          disabled: true,
          class: "tl-button--ghost tl-button--danger"
        },
        slots: [icon],
        template: search_template(:disabled)
      }
    ]
  end

  defp search_template(variant) do
    """
    <.threadline_preview theme_mode="storybook" surface="transparent">
      <div class="tl-stack">
        <div id="icon-button-search-#{variant}" class="tl-toolbar__saved-item">
          <div class="tl-saved-search__content">
            <strong class="tl-saved-search__name">ReplyDock follow-up</strong>
            <span class="tl-saved-search__summary">Ticket replies over the past 7 days</span>
          </div>
          <.psb-variation />
        </div>
        <button
          id="icon-button-reset-#{variant}"
          type="button"
          class="tl-button tl-button--secondary"
          style="display: none"
          phx-click={JS.show(to: "#icon-button-search-#{variant}", display: "grid") |> JS.hide(to: "#icon-button-reset-#{variant}") |> JS.focus(to: "#icon-button-story-single-#{variant}")}
        >
          Restore sample search
        </button>
      </div>
    </.threadline_preview>
    """
  end
end
