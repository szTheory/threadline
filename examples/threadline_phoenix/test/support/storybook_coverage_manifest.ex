defmodule ThreadlinePhoenixWeb.StorybookCoverageManifest do
  @moduledoc """
  Everything the operator surface ships that has no story, one line each, and the
  Storybook folder of each screen.

  `pending` names the phase that writes the story: 274 primitives and their
  variants, 275 patterns and areas, 276 screens. `exempt` says why none is
  needed. `storybook_coverage_test.exs` fails when something is missing and not
  listed here, when a listed entry gains its story, when an entry names nothing
  that exists, and when a reason is blank.

  A primitive (`UI.*`, `Components.*`) gets its story from `def function`. A
  pattern or area (`Live.*`) also counts when a components, groups or sections
  story draws it. A variant value counts when it is the default, or when such a
  story writes it in a variation or on a tag.
  """

  alias Threadline.OperatorSurface.{Components, Live, Script, Style, UI}

  def entries, do: primitives() ++ primitive_variants() ++ areas() ++ screens()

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
      pending(274, Components.Icon, :icon),
      pending(274, Components.Logo, :compact),
      pending(274, Components.SurfaceHeader, :surface_header),
      pending(274, Components.UnsupportedView, :unsupported_view),
      pending(274, UI.Data, :data_state),
      pending(274, UI.Data, :empty_state),
      pending(274, UI.Data, :error_state),
      pending(274, UI.Data, :loading_state),
      pending(274, UI.Display, :inline_copy),
      pending(274, UI.Display, :value),
      pending(274, UI.Form, :input),
      pending(274, UI.Page, :shell),
      exempt(Script, :js, "Writes the copy script tag. It draws nothing."),
      exempt(Style, :css, "Writes the stylesheet tag. It draws nothing."),
      exempt(
        UI.Overlay,
        :clipboard_toast_templates,
        "Writes hidden markup that the copy script clones into UI.Overlay.toast/1, which has a story."
      )
    ]
  end

  defp primitive_variants do
    [
      pending(274, UI.Actions, :button, variant: "icon"),
      pending(274, UI.Actions, :link, variant: "back"),
      pending(274, UI.Data, :empty_state, variant: "error"),
      pending(274, UI.Data, :empty_state, variant: "never"),
      pending(274, UI.Data, :empty_state, variant: "unsupported"),
      pending(274, UI.Data, :empty_state, variant: "no_data"),
      pending(274, UI.Data, :empty_state, variant: "permission"),
      pending(274, UI.Data, :empty_state, variant: "unavailable"),
      pending(274, UI.Display, :stat_tile, status: "warning"),
      pending(274, UI.Display, :stat_tile, status: "success"),
      pending(274, UI.Display, :stat_tile, status: "info"),
      pending(274, UI.Display, :stat_tile, status: "signal"),
      pending(274, UI.Overlay, :drawer, motion: :immediate),
      pending(274, UI.Page, :page_header, variant: "display"),
      pending(274, UI.Page, :shell, theme_mode: "fixed"),
      pending(274, UI.Page, :shell, theme_mode: "storybook"),
      pending(274, UI.Page, :shell, time: "utc"),
      pending(274, UI.Page, :shell, time: "local")
    ]
  end

  defp areas do
    [
      pending(275, Live.CoverageLive.Components, :check_announcement),
      pending(275, Live.CoverageLive.Components, :coverage_alert),
      pending(275, Live.CoverageLive.Page, :body),
      pending(275, Live.CoverageLive.Page, :invalid_schema),
      pending(275, Live.EvidenceLive, :presentation),
      pending(275, Live.ExportStatusLive.Components, :job_detail),
      pending(275, Live.PolicyRedactionLive, :inspection),
      pending(275, Live.RetentionHistoryLive.Components, :retention_page),
      pending(275, Live.RetentionHistoryLive.Components, :retention_page,
        cleanup_mode: :scheduled
      ),
      pending(275, Live.RetentionHistoryLive.Components, :retention_page, cleanup_mode: :stopped),
      pending(275, Live.RetentionHistoryLive.Components, :retention_page, cleanup_mode: :off),
      pending(275, Live.RetentionHistoryLive.Components, :retention_preview),
      pending(275, Live.RetentionHistoryLive.Components, :start_cleanup_page),
      pending(275, Live.TimelineLive.Filters, :results_feedback),
      pending(275, Live.TimelineLive.Filters, :timeline_command),
      pending(275, Live.TimelineLive.Filters, :timeline_filter_drawer),
      pending(275, Live.TimelineLive.SavedSearchModal, :saved_search_delete_modal),
      pending(275, Live.TransactionLive, :field_comparison),
      exempt(Live.StressLive.Sections, :ledger_metrics, "Dev-only stress harness, not product."),
      exempt(Live.StressLive.Sections, :page_header, "Dev-only stress harness, not product."),
      exempt(Live.StressLive.Sections, :story_details, "Dev-only stress harness, not product."),
      exempt(Live.StressLive.Sections, :story_sidebar, "Dev-only stress harness, not product."),
      exempt(Live.StressLive.Sections, :ui_matrix, "Dev-only stress harness, not product.")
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

  defp pending(phase, module, name), do: {{:component, module, name}, {:pending, phase}}

  defp pending(phase, module, name, [{attr, value}]),
    do: {{:variant, module, name, attr, value}, {:pending, phase}}

  defp exempt(module, name, reason), do: {{:component, module, name}, {:exempt, reason}}

  defp pending_screen(phase, module, action),
    do: {{:screen, module, action}, {:pending, phase}}

  defp exempt_screen(module, action, reason),
    do: {{:screen, module, action}, {:exempt, reason}}
end
