defmodule ThreadlinePhoenixWeb.Storybook.Foundations.IndexStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.UI

  def doc do
    """
    Foundation rules

    Focused samples for the dark and light themes, headline and reading type, identifier text,
    and the status colors used by production components. The dark Threadline preview appears
    first; the light preview follows. These static examples document visual contracts. The page
    does not read active host settings.

    fixture provenance: the body and identifier samples come from
    ThreadlinePhoenixWeb.Storybook.Fixtures. accessibility notes: each status includes a word
    label, and the identifier remains selectable code. theme support is rendered by
    threadline_preview, .threadline-ui, and data-tl-theme.

    Browse focused owners: [Badge](/dev/storybook/components/display/badge),
    [Alert](/dev/storybook/components/display/alert),
    [Reference](/dev/storybook/components/display/ref),
    [Key Value](/dev/storybook/components/display/kv), and
    [Code Block](/dev/storybook/components/display/code_block).

    Internal helpers `UI.Display.full_value/1` and `UI.Display.value/1` are exercised through
    Reference and Key Value. `UI.Page.shell/1` is the application shell covered by mounted screens.
    These are not separate user-facing component samples.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :fixtures, Fixtures.component_assigns("foundations"))

    ~H"""
    <.threadline_preview theme="dark" id="foundation-theme-dark">
      <UI.Page.page_header title="Follow what happened">
        <:lede>Review the table, the record, what changed, who changed it and when.</:lede>
      </UI.Page.page_header>

      <UI.Display.card>
        <:title>Typography and status samples</:title>
        <p data-testid="foundation-body-sample">
          A support operator reopened ticket:4521 after reviewing the history.
        </p>
        <UI.Display.badge variant="success">Recorded</UI.Display.badge>
        <UI.Display.kv>
          <:item key="Actor"><%= @fixtures.typography_sample %></:item>
          <:item key="Identifier"><code><%= @fixtures.long_string %></code></:item>
        </UI.Display.kv>
        <UI.Display.code_block>Threadline.OperatorSurface.UI.Display.badge/1</UI.Display.code_block>
      </UI.Display.card>
    </.threadline_preview>

    <.threadline_preview theme="light" id="foundation-theme-light">
      <UI.Display.alert variant="info">
        Audit history is available for this workspace.
      </UI.Display.alert>
      <UI.Display.badge variant="info">Informational</UI.Display.badge>
    </.threadline_preview>
    """
  end
end
