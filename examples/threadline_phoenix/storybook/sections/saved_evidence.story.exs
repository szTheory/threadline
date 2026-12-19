defmodule ThreadlinePhoenixWeb.Storybook.Sections.SavedEvidenceStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias Threadline.OperatorSurface.Live.EvidenceLive
  alias Threadline.OperatorSurface.Script
  alias ThreadlinePhoenixWeb.Storybook.EvidenceFixtures

  def doc, do: "Read a saved cleanup result and copy the reference used to identify it."

  def render(assigns) do
    [%{rows: [completed, started]}] = EvidenceFixtures.history().groups
    [%{rows: [long_reference]}] = EvidenceFixtures.long_reference().groups

    examples = [
      {"completed", "Cleanup completed", completed},
      {"running", "Cleanup still running when recorded", started},
      {"long-reference", "Result with a long job reference", long_reference}
    ]

    assigns = assign(assigns, :examples, examples)

    ~H"""
    <div class="psb-user-flow psb-section-states">
      <section :for={{id, heading, row} <- @examples} id={id} class="psb-user-flow__step">
        <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href={"#" <> id}>{heading}</a></h2>
        <.threadline_preview theme_mode="storybook" inset>
          <Script.js />
          <EvidenceLive.saved_evidence row={row} static_preview />
        </.threadline_preview>
      </section>
    </div>
    """
  end
end
