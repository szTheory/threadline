defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.RefStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    nil
  end

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Reference component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        Click a reference, or its Copy button, to copy the complete value. A shortened
        reference with a Copy button can also be opened to show the whole value.
        """)
    }
  end

  def function, do: &UI.Display.ref/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" surface="transparent" class="tl-storybook-reference">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    refs = Fixtures.replydock_correlation_refs()
    null_fields = Fixtures.sample("null_fields")

    inline = [
      %Variation{
        id: :ordinary,
        description: "ReplyDock request ID",
        attributes: %{
          value: refs.ordinary,
          kind: "correlation",
          inline: true,
          copy_label: "Copy request or job ID"
        }
      },
      %Variation{
        id: :long_id,
        description: "Long request or job ID",
        attributes: %{
          value: refs.long,
          kind: "correlation",
          inline: true,
          copy_label: "Copy request or job ID"
        }
      },
      %Variation{
        id: :non_ascii,
        description: "Unicode reference",
        attributes: %{
          value: refs.non_ascii,
          kind: "correlation",
          inline: true,
          copy_label: "Copy request or job ID"
        }
      },
      %Variation{
        id: :null_value,
        description: "Null previous value",
        attributes: %{
          value: null_fields.previous,
          kind: "correlation",
          inline: true,
          copy_label: "Copy previous Audit Change value"
        }
      }
    ]

    inline ++ Enum.map(kind_examples(refs), &kind_variation/1) ++ [short_label(refs)]
  end

  # One reference of each kind, with its own Copy button. All values are invented.
  defp kind_examples(refs) do
    [
      uuid: {"Record ID", "0f8b7c1e-5a2d-4f5b-9c3e-7d1a2b3c4d5e", "Copy record ID"},
      correlation:
        {"Request or job ID with a Copy button", refs.ordinary, "Copy request or job ID"},
      arn:
        {"Cloud resource name", "arn:aws:iam::000000000000:role/replydock-support-retention",
         "Copy resource name"},
      actor: {"Actor", "user:maya.chen@replydock.example", "Copy actor"},
      hash:
        {"Content hash",
         "sha256:7c1f0d9a4b2e8f36c5a1d7e90b4c2f8a6d3e5b1c9f07a2d4e6b8c0a1f3d5e7b9",
         "Copy content hash"},
      path:
        {"File path", "/var/exports/replydock/2026-05/ticket-4521-audit-changes.ndjson",
         "Copy file path"},
      email:
        {"Email address", "customer.success.escalations@support.replydock.example",
         "Copy email address"},
      url:
        {"Web address",
         "https://support.replydock.example/tickets/4521/replies/return-label-delivery",
         "Copy web address"},
      timestamp: {"Recorded time", "2026-06-27T01:12:00Z", "Copy recorded time"},
      table: {"Table name", "ticket_replies", "Copy table name"}
    ]
  end

  defp kind_variation({kind, {description, value, copy_label}}) do
    %Variation{
      id: kind,
      description: description,
      attributes: %{value: value, kind: Atom.to_string(kind), copy_label: copy_label}
    }
  end

  defp short_label(refs) do
    %Variation{
      id: :short_label,
      description: "Short label that copies the complete ID",
      attributes: %{
        value: refs.long,
        display_value: "Ticket #4521 reply",
        kind: "correlation",
        inline: true,
        copy_label: "Copy request or job ID"
      }
    }
  end
end
