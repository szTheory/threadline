defmodule ThreadlinePhoenixWeb.Storybook.Sections.TimelineResultsStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.TimelineLive.Changes
  alias Threadline.OperatorSurface.Script
  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc, do: "Scan what changed, when it changed, and which actor and request were recorded."

  def render(assigns) do
    changes = InvestigationPreview.timeline_changes(Fixtures.acme_4521_transaction())
    assigns = assign(assigns, :changes, changes)

    ~H"""
    <div class="psb-user-flow">
      <section id="matching-changes" class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#matching-changes">Two changes in one request</a></h2>
          <p class="psb-user-flow__description">Select an identifier to copy it.</p>
        </header>
        <.threadline_preview theme_mode="storybook" inset>
          <Script.js />
          <Changes.change_list changes={@changes} base_path="/audit" timeline_path="/audit/timeline" static_preview />
        </.threadline_preview>
      </section>
    </div>
    """
  end
end
