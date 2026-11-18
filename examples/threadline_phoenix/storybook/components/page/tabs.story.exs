defmodule ThreadlinePhoenixWeb.Storybook.Components.Page.TabsStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Tabs component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations show the production Tabs component with an associated panel for every
        tab and one selected panel per example.

        Fixture provenance: the selected Audit Action panel uses the shared `long_string` sample.
        Selection is a rendered state; these static examples do not establish mounted navigation
        or keyboard focus.
        """)
    }
  end

  def function, do: &UI.Page.tabs/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    tabs_template(
      "<div id=\"storybook-panel-action\" role=\"tabpanel\" aria-labelledby=\"storybook-tab-action\">Audit Action details</div>"
    )
  end

  def variations do
    long_content = Fixtures.sample("long_string")

    [
      %Variation{
        id: :default,
        description: "Tabs with Audit Action selected and its matching panel shown.",
        note:
          "The existing Storybook tab IDs and aria-controls relationships stay intact; inactive panel context is hidden.",
        attributes: %{"aria-label": "Audit navigation"},
        slots: [
          "<:tab id=\"storybook-tab-action\" controls=\"storybook-panel-action\" active>Audit Action</:tab>",
          "<:tab id=\"storybook-tab-change\" controls=\"storybook-panel-change\">Audit Change</:tab>",
          "<:tab id=\"storybook-tab-actor\" controls=\"storybook-panel-actor\">Actor</:tab>"
        ],
        template:
          tabs_template("""
          <div id="storybook-panel-action" role="tabpanel" aria-labelledby="storybook-tab-action">
            #{long_content}
          </div>
          <div id="storybook-panel-change" role="tabpanel" aria-labelledby="storybook-tab-change" hidden>
            The recorded row changes belong to this Audit Transaction.
          </div>
          <div id="storybook-panel-actor" role="tabpanel" aria-labelledby="storybook-tab-actor" hidden>
            The support operator initiated this action.
          </div>
          """)
      },
      %Variation{
        id: :alternate_selected,
        description: "Tabs with Audit Change selected and its matching panel shown.",
        note:
          "The active tab is the only tab at tabindex zero; no click handler or mounted route is simulated.",
        attributes: %{"aria-label": "Audit navigation"},
        slots: [
          "<:tab id=\"storybook-tab-action-alternate\" controls=\"storybook-panel-action-alternate\">Audit Action</:tab>",
          "<:tab id=\"storybook-tab-change-alternate\" controls=\"storybook-panel-change-alternate\" active>Audit Change</:tab>",
          "<:tab id=\"storybook-tab-actor-alternate\" controls=\"storybook-panel-actor-alternate\">Actor</:tab>"
        ],
        template:
          tabs_template("""
          <div id="storybook-panel-action-alternate" role="tabpanel" aria-labelledby="storybook-tab-action-alternate" hidden>
            Audit Action details.
          </div>
          <div id="storybook-panel-change-alternate" role="tabpanel" aria-labelledby="storybook-tab-change-alternate">
            The selected panel shows recorded row changes.
          </div>
          <div id="storybook-panel-actor-alternate" role="tabpanel" aria-labelledby="storybook-tab-actor-alternate" hidden>
            The support operator initiated this action.
          </div>
          """)
      },
      %Variation{
        id: :long_labels,
        description: "Tabs with longer labels and the execution context tab selected.",
        note:
          "Long labels remain complete and can wrap at narrow widths; panel IDs remain connected to their tabs.",
        attributes: %{"aria-label": "Audit navigation"},
        slots: [
          "<:tab id=\"storybook-tab-action-long\" controls=\"storybook-panel-action-long\">Audit Action context</:tab>",
          "<:tab id=\"storybook-tab-change-long\" controls=\"storybook-panel-change-long\">Audit Change history</:tab>",
          "<:tab id=\"storybook-tab-actor-long\" controls=\"storybook-panel-actor-long\" active>Actor and request context</:tab>"
        ],
        template:
          tabs_template("""
          <div id="storybook-panel-action-long" role="tabpanel" aria-labelledby="storybook-tab-action-long" hidden>
            Audit Action context.
          </div>
          <div id="storybook-panel-change-long" role="tabpanel" aria-labelledby="storybook-tab-change-long" hidden>
            Audit Change history.
          </div>
          <div id="storybook-panel-actor-long" role="tabpanel" aria-labelledby="storybook-tab-actor-long">
            The selected panel shows the actor and request context.
          </div>
          """)
      }
    ]
  end

  defp tabs_template(panel_markup) do
    """
    <.threadline_preview theme="dark">
      <.psb-variation />
      #{panel_markup}
    </.threadline_preview>
    """
  end
end
