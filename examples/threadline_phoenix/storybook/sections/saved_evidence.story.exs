defmodule ThreadlinePhoenixWeb.Storybook.Sections.SavedEvidenceStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias Threadline.OperatorSurface.Live.EvidenceLive
  alias Threadline.OperatorSurface.Script
  alias ThreadlinePhoenixWeb.Storybook.EvidenceFixtures

  def doc do
    "Read a saved cleanup result: its outcome, the run it records, and when it was recorded."
  end

  def source_doc do
    """
    Saved result

    Production presentation: `EvidenceLive.saved_evidence/1`, the block the Results
    screen renders for each saved result. The status chip carries the outcome, the
    run identifier is the block's title and copies the full reference, and the facts
    band carries when and how it was recorded.

    Fixture: `EvidenceFixtures.history/0`, `EvidenceFixtures.failed/0` and
    `EvidenceFixtures.long_reference/0`.
    Static state: it does not query host data or establish authorization.
    """
  end

  def render(assigns) do
    [%{rows: [completed, started]}] = EvidenceFixtures.history().groups
    [%{rows: [long_reference]}] = EvidenceFixtures.long_reference().groups
    [%{rows: [failed]}] = EvidenceFixtures.failed().groups

    examples = [
      {"completed", "Cleanup completed", [completed], true},
      {"running", "Cleanup still running when recorded", [started], true},
      {"failed", "Cleanup failed", [failed], true},
      {"long-reference", "Result with a long job reference", [long_reference], true},
      {"history", "Two results in a history list", [completed, started], false}
    ]

    assigns = assign(assigns, :examples, examples)

    ~H"""
    <div class="psb-user-flow psb-section-states">
      <section :for={{id, heading, rows, show_reference} <- @examples} id={id} class="psb-user-flow__step">
        <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href={"#" <> id}>{heading}</a></h2>
        <.threadline_preview theme_mode="storybook" inset>
          <Script.js />
          <div class="tl-record-list">
            <EvidenceLive.saved_evidence
              :for={row <- rows}
              row={row}
              show_reference={show_reference}
              static_preview
            />
          </div>
        </.threadline_preview>
      </section>
    </div>
    """
  end
end
