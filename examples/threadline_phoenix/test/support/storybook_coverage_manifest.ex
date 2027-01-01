defmodule ThreadlinePhoenixWeb.StorybookCoverageManifest do
  @moduledoc """
  Everything the operator surface ships that has no story, one line each, and the
  Storybook folder of each screen.

  `pending` names the phase that writes the story: 276, for screens. A shared
  primitive, pattern or area is never pending. `exempt` says why none is
  needed. `storybook_coverage_test.exs` fails when something is missing and not
  listed here, when a listed entry gains its story, when an entry names nothing
  that exists, and when a reason is blank.

  A primitive (`UI.*`, `Components.*`) gets its story from `def function`. A
  pattern or area (`Live.*`) also counts when a components, groups or sections
  story draws it. A variant value counts when it is the default, or when such a
  story writes it in a variation or on a tag.
  """

  alias Threadline.OperatorSurface.{Live, Script, Style, UI}

  def entries, do: primitives() ++ areas() ++ screens()

  @doc """
  The folder under `storybook/screens/` that shows each route. A pending screen
  is mapped to the folder it is expected to get, so that its first story turns
  the pending entry into a failure.
  """
  def screen_folders do
    %{
      {Live.TimelineLive, :index} => "timeline",
      {Live.TransactionLive, :show} => "transactions",
      {Live.TransactionLive, :history} => "transactions/row_history",
      {Live.RowHistoryLive, :show} => "row_history",
      {Live.ActorLive, :show} => "actor_history",
      {Live.CoverageLive, :index} => "coverage",
      {Live.EvidenceLive, :index} => "evidence",
      {Live.PolicyRedactionLive, :index} => "redaction",
      {Live.RetentionHistoryLive, :index} => "retention",
      {Live.RetentionHistoryLive, :new} => "retention/start_cleanup",
      {Live.ExportStatusLive, :index} => "exports"
    }
  end

  defp primitives do
    [
      exempt(Script, :js, "Writes the copy script tag. It draws nothing."),
      exempt(Style, :css, "Writes the stylesheet tag. It draws nothing."),
      exempt(
        UI.Overlay,
        :clipboard_toast_templates,
        "Writes hidden markup that the copy script clones into UI.Overlay.toast/1, which has a story."
      ),
      {{:variant, UI.Overlay, :toast, :kind, "warning"},
       {:exempt, "The product raises no warning toast; its two toasts are clipboard feedback."}}
    ]
  end

  defp areas do
    [
      exempt(
        Live.ExportStatusLive.Components,
        :history_loading,
        "The jobs are read before the Exports page is drawn, so the mounted page never shows it."
      ),
      exempt(Live.StressLive.Sections, :ledger_metrics, "Dev-only stress harness, not product."),
      exempt(Live.StressLive.Sections, :page_header, "Dev-only stress harness, not product."),
      exempt(Live.StressLive.Sections, :story_details, "Dev-only stress harness, not product."),
      exempt(Live.StressLive.Sections, :story_sidebar, "Dev-only stress harness, not product."),
      exempt(Live.StressLive.Sections, :ui_matrix, "Dev-only stress harness, not product."),
      exempt(Live.TransactionLive, :page, "The whole page; its screen stories draw it.")
    ]
  end

  defp screens do
    [
      pending_screen(276, Live.TransactionLive, :history),
      pending_screen(276, Live.RowHistoryLive, :show),
      pending_screen(276, Live.ActorLive, :show),
      exempt_screen(
        Live.StartLive,
        :index,
        "Redirects to Timeline and renders nothing. A mounted test holds the redirect."
      ),
      exempt_screen(
        Live.StressLive,
        :index,
        "Dev and test stress harness, not an operator screen."
      )
    ]
  end

  defp exempt(module, name, reason), do: {{:component, module, name}, {:exempt, reason}}

  defp pending_screen(phase, module, action),
    do: {{:screen, module, action}, {:pending, phase}}

  defp exempt_screen(module, action, reason),
    do: {{:screen, module, action}, {:exempt, reason}}
end
