defmodule ThreadlinePhoenixWeb.Storybook.Components.Page.DetailHeaderStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.Presentation
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    nil
  end

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Detail Header component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations show the production Detail Header with the ReplyDock transaction fixture.
        The title remains the short page term; actor, action, and request or job ID identify the record.

        The ReplyDock fixture supplies the transaction metadata. Click a request or job ID to copy
        its complete value. Expand a truncated ID to inspect it in place. The Timeline link
        points to a local preview anchor.

        The long title is the one row history draws, a table name and a shortened record ID,
        from `Fixtures.long_record_lookup()`.
        """)
    }
  end

  def function, do: &UI.Page.detail_header/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" surface="transparent" class="tl-storybook-detail-header">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    transaction = Fixtures.acme_4521_transaction()
    long_correlation = Fixtures.replydock_correlation_refs().long
    %{table: long_table, record_id: long_record_id} = Fixtures.long_record_lookup()

    [
      %Variation{
        id: :ordinary,
        description: "Title alone",
        attributes: %{title: "Transaction"}
      },
      %Variation{
        id: :metadata,
        description: "Transaction metadata",
        attributes: %{title: "Transaction"},
        slots: [
          "<:metadata key=\"Actor\">#{transaction.actor}</:metadata>",
          "<:metadata key=\"Action\">#{transaction.audit_action}</:metadata>",
          "<:metadata key=\"Request or job ID\"><Threadline.OperatorSurface.UI.Display.ref value=\"#{transaction.correlation}\" kind=\"correlation\" copy_label=\"Copy request or job ID\" inline /></:metadata>"
        ]
      },
      %Variation{
        id: :with_actions,
        description: "Transaction header with its Timeline destination.",
        attributes: %{title: "Transaction"},
        slots: [
          "<:actions><Threadline.OperatorSurface.UI.Actions.link href=\"#storybook-detail-header-action-target\" variant=\"deep\">Open timeline</Threadline.OperatorSurface.UI.Actions.link></:actions>"
        ],
        template: detail_header_template("storybook-detail-header-action-target")
      },
      %Variation{
        id: :long_reference,
        description: "Copy a long request or job ID",
        attributes: %{title: "Transaction"},
        slots: [
          "<:metadata key=\"Request or job ID\"><Threadline.OperatorSurface.UI.Display.ref value=\"#{long_correlation}\" kind=\"correlation\" copy_label=\"Copy request or job ID\" inline /></:metadata>"
        ]
      },
      %Variation{
        id: :metadata_only,
        description: "Record details without a title",
        slots: [
          "<:metadata key=\"Actor\">#{transaction.actor}</:metadata>",
          "<:metadata key=\"Action\">#{transaction.audit_action}</:metadata>",
          "<:metadata key=\"Recorded\">Jun 27, 1:12 AM UTC</:metadata>"
        ]
      },
      %Variation{
        id: :long_title,
        description: "A long table name in a row history title",
        attributes: %{title: "#{long_table} / #{Presentation.short_id(long_record_id, 14)}"},
        slots: [
          "<:metadata key=\"Table\"><code>#{long_table}</code></:metadata>",
          "<:metadata key=\"Row id\"><Threadline.OperatorSurface.UI.Display.ref value=\"#{long_record_id}\" copy_label=\"Copy row id\" inline /></:metadata>"
        ]
      }
    ]
  end

  defp detail_header_template(target_id) do
    """
    <.threadline_preview theme_mode="storybook" surface="transparent" class="tl-storybook-detail-header" id="#{target_id}">
      <.psb-variation />
    </.threadline_preview>
    """
  end
end
