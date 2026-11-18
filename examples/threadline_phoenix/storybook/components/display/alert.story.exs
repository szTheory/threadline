defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.AlertStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Alert component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These examples render production `Threadline.OperatorSurface.UI.Display.alert/1` messages.
        Each alert keeps its semantic role and spells out the severity in its content.

        The long message combines deterministic samples from the shared
        `ThreadlinePhoenixWeb.Storybook.Fixtures`. Static alerts do not report a live host
        request or database result.
        """)
    }
  end

  def function, do: &UI.Display.alert/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme="dark">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    long_text = Enum.join([Fixtures.sample("long_string"), Fixtures.sample("non_ascii")], " — ")

    [
      %Variation{
        id: :info,
        description: "Informational alert with an explicit information label.",
        note: "This fixture demonstrates the production info severity and role=alert semantics.",
        attributes: %{variant: "info"},
        slots: ["Info: The audit transaction is ready to review."]
      },
      %Variation{
        id: :warning,
        description: "Warning alert with an explicit warning label.",
        note:
          "This fixture demonstrates the production warning severity without simulating refresh.",
        attributes: %{variant: "warning"},
        slots: ["Warning: The source is reconnecting; the last known timeline remains visible."]
      },
      %Variation{
        id: :success,
        description: "Success alert with a completed export message.",
        note:
          "This fixture demonstrates the production success severity; no download is started.",
        attributes: %{variant: "success"},
        slots: ["Success: The Evidence export is ready for review."]
      },
      %Variation{
        id: :error,
        description: "Error alert with an explicit error label and next step.",
        note:
          "This fixture demonstrates the production error severity and retains a useful next step.",
        attributes: %{variant: "error"},
        slots: ["Error: The audit record could not be loaded. Retry from the mounted screen."]
      },
      %Variation{
        id: :long_text,
        description: "Long alert with Unicode content and natural wrapping.",
        note:
          "Combines the existing long_string and non_ascii fixtures; this static message does not claim a host request failed.",
        attributes: %{variant: "warning"},
        slots: ["Warning: #{long_text}"]
      }
    ]
  end
end
