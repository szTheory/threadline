defmodule ThreadlinePhoenixWeb.Storybook.Groups.DetailHeaderStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.UI

  def doc, do: "Review the transaction and the reply it captured."

  def source_doc do
    sample = Fixtures.group_sample("detail_header")

    """
    Detail Header group

    The transaction header and the changed reply share the ReplyDock ticket #4521 fixture.
    Click the request or job ID to copy it. Its full value is available on hover.

    Fixture identity: `#{sample.story_id}`; fixture key: `#{sample.fixture_key}`.
    The example uses local fixture values and does not read a mounted record.
    Theme support: Threadline's light and dark previews.
    """
  end

  def render(assigns) do
    transaction = Fixtures.acme_4521_transaction()
    [reply | _] = transaction.changes
    [body | _] = reply.fields

    assigns =
      assign(assigns,
        transaction: transaction,
        body: body,
        correlation: Fixtures.replydock_correlation_refs().long
      )

    ~H"""
    <.threadline_preview theme_mode="storybook" class="tl-storybook-detail-header" inset>
      <UI.Display.stack gap="section">
        <UI.Page.detail_header title={@transaction.ticket}>
          <:metadata key="Actor">{@transaction.actor}</:metadata>
          <:metadata key="Action"><code>{@transaction.audit_action}</code></:metadata>
          <:metadata key="Request or job ID">
            <UI.Display.ref value={@correlation} kind="correlation" copy_label="Copy request or job ID" inline />
          </:metadata>
        </UI.Page.detail_header>
        <UI.Display.card>
          <:title>Reply added</:title>
          {@body.after_value}
        </UI.Display.card>
      </UI.Display.stack>
    </.threadline_preview>
    """
  end
end
