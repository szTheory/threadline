defmodule ThreadlinePhoenixWeb.StorybookCoverageManifest do
  @moduledoc """
  Everything the operator surface ships that has no story, one line each, the
  Storybook folder of each screen, and how many states each screen's stories show.

  `exempt` says why no story is needed. `storybook_coverage_test.exs` fails when
  something is missing and not listed here, when a listed entry gains its story,
  when an entry names nothing that exists, and when a reason is blank. It also
  fails on a `pending` entry: every story this manifest once waited for is
  written.

  A primitive (`UI.*`, `Components.*`) gets its story from `def function`. A
  pattern or area (`Live.*`) also counts when a components, groups or sections
  story draws it. A variant value counts when it is the default, or when such a
  story writes it in a variation or on a tag.
  """

  alias Threadline.OperatorSurface.{Live, Script, Style, UI}

  def entries, do: primitives() ++ areas() ++ screens()

  @doc """
  The folder under `storybook/screens/` that shows each route.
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

  @doc """
  How many states the table in `storybook_screen_states_test.exs` holds for each
  screen folder. Change a number only when you add a situation, or when the
  product can no longer reach one.
  """
  def screen_state_counts do
    %{
      "timeline" => 11,
      "transactions" => 12,
      "transactions/row_history" => 2,
      "row_history" => 13,
      "actor_history" => 9,
      "coverage" => 17,
      "evidence" => 14,
      "redaction" => 10,
      "retention" => 14,
      "retention/start_cleanup" => 9,
      "exports" => 21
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
      exempt(Live.ActorLive, :page, "The whole page; its screen stories draw it."),
      exempt(Live.ExportStatusLive, :page, "The whole page; its screen stories draw it."),
      exempt(
        Live.RowHistoryLive,
        :header,
        "The page behind the drawer; its screen stories draw it."
      ),
      exempt(Live.TransactionLive, :page, "The whole page; its screen stories draw it.")
    ]
  end

  defp screens do
    [
      exempt_screen(
        Live.StartLive,
        :index,
        "Redirects to Timeline and renders nothing. `start_live_test.exs` holds the redirect."
      ),
      exempt_screen(
        Live.StressLive,
        :index,
        "Dev and test stress harness, not an operator screen."
      )
    ]
  end

  defp exempt(module, name, reason), do: {{:component, module, name}, {:exempt, reason}}

  defp exempt_screen(module, action, reason),
    do: {{:screen, module, action}, {:exempt, reason}}
end
