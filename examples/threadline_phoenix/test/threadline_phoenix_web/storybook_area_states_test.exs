defmodule ThreadlinePhoenixWeb.StorybookAreaStatesTest do
  @moduledoc """
  The normal, empty, loading, error and long cases of each reused pattern and
  area (CAT-03). `storybook_coverage_test.exs` sees that an area has a story, not
  what the story shows. No browser, no database.

  ## The table

  A row names the components it speaks for and gives every case either the
  states that show it, each `{story, state id, [words in the preview]}`, or
  `{:cannot, reason}`. A state is a `psb-user-flow__step` section of a page
  story, or a variation of a component story. Screen and user-flow stories
  cannot hold a case.

  A number of two or more in a step title, step description or variation
  description needs a `counts` entry `{story, state id, number, selector}`, and
  the preview must hold that many matches. An entry also holds a total that a
  preview prints. The selector is a tag, classes and attributes, such as
  `tr.tl-table__row--uncovered` or `[data-testid="export-job"]`. `#4521` is a
  reference, not a number.

  `new` lists the stories this phase adds, or draws more operator chrome on.
  None may repeat an element `id`.

  Every pattern and area, the stress harness aside, is named by exactly one row.
  A row for a pattern built from shared primitives names those instead.
  """
  use ExUnit.Case, async: true

  require Phoenix.LiveViewTest

  alias PhoenixStorybook.Rendering.{ComponentRenderer, RenderingContext}
  alias PhoenixStorybook.Stories.VariationGroup
  alias Threadline.OperatorSurface.Components.SurfaceHeader
  alias Threadline.OperatorSurface.Live.CoverageLive
  alias Threadline.OperatorSurface.Live.EvidenceLive
  alias Threadline.OperatorSurface.Live.ExportStatusLive.Components, as: ExportComponents
  alias Threadline.OperatorSurface.Live.PolicyRedactionLive
  alias Threadline.OperatorSurface.Live.RetentionHistoryLive.Components, as: RetentionComponents
  alias Threadline.OperatorSurface.Live.RowHistoryView
  alias Threadline.OperatorSurface.Live.StressLive
  alias Threadline.OperatorSurface.Live.TimelineLive.{Changes, Filters, RecordLookup}
  alias Threadline.OperatorSurface.Live.TimelineLive.SavedSearchModal
  alias Threadline.OperatorSurface.Live.TransactionLive
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.StorybookCoverage
  alias ThreadlinePhoenixWeb.StorybookCoverageManifest

  @cases [:normal, :empty, :loading, :error, :long]
  @levels ~w(components groups sections)

  @long_schema "replydock_support_archive_carrier_return_label_delivery_history"
  @long_table "customer_satisfaction_survey_response_attachment_archive_2019"
  @long_off_table "outbound_carrier_return_label_delivery_attempt_history"
  @long_masked "respondent_personal_email_address_at_time_of_survey_submission"
  @long_left_out "internal_escalation_notes_visible_only_to_support_supervisors"
  @long_reference "walk-retention-" <> String.duplicate("north-america-warehouse-", 7)
  # A long request or job ID, as the export pages cut it.
  @cut_correlation "The first retur...om the carrier."
  @long_record_table "customer_support_ticket_reply_translations"
  @long_record_id "survey-response-attachment-4521-fr-CA-c786935f20e84a2d8cf5bd62be498113"
  @long_actor "enterprise-support-translation-sync@integrations.acme.example.com"
  @long_request "acme-enterprise-support-translation-sync-2026-05-26-apac-import-260491"
  @long_search_name "enterprise-support-translation-import-review-apac-customer-support-ticket-replies"
  @long_audit_action "customer_support_ticket_reply_translations.import_completed"
  # The long request or job ID, as the transaction summary cuts it.
  @cut_request "acme-enterprise...c-import-260491"
  @drawer "components/overlays/row_history_drawer"
  @copy_script Path.expand(
                 "../../../../lib/threadline/operator_surface/interactions.js",
                 __DIR__
               )
  # What the copy script writes when a copy fails.
  @copy_failed "Copy failed. Select the value and copy it manually."
  @copy_request "req_4521_reply_and_close_bfac351956d64c14bf24d063114c90f8"
  # The same ID, as a short reference cuts it.
  @cut_copy_request "req_4521_reply_...f24d063114c90f8"
  @toast "components/overlays/toast"
  @header "components/page/detail_header"

  @areas [
    %{
      area: "Coverage check result",
      components: [
        {CoverageLive.Components, :check_announcement},
        {CoverageLive.Components, :coverage_alert}
      ],
      new: ["sections/coverage_check"],
      normal: {"sections/coverage_check", "succeeded", ["public: Ready"]},
      empty: [
        {"sections/coverage_check", "no_tables", ["support_archive: No tables found"]},
        {"sections/coverage_check", "failed_after_no_tables",
         ["Couldn't check support_archive", "No tables were found at"]}
      ],
      loading:
        {:cannot,
         "Neither the alert nor the announcement has a waiting form. The check answers " <>
           "before they are drawn again; only the Check again button reads Checking… meanwhile."},
      error: [
        {"sections/coverage_check", "never_checked",
         ["Couldn't check public", "There is no result for this schema."]},
        {"sections/coverage_check", "earlier_results",
         ["Couldn't check public", "Showing results from"]}
      ],
      long: {"sections/coverage_check", "long_schema", ["Couldn't check #{@long_schema}"]}
    },
    %{
      area: "Coverage page",
      components: [{CoverageLive.Page, :body}, {CoverageLive.Page, :invalid_schema}],
      new: ["sections/coverage_page"],
      normal:
        {"sections/coverage_page", "not_ready",
         ["Not ready", "No capture, so changes aren't recorded."]},
      empty:
        {"sections/coverage_page", "no_tables",
         ["Schema support_archive has no tables to check. Choose another schema."]},
      loading:
        {:cannot,
         "The page reads the schema before it is drawn and has no waiting form; " <>
           "only the Check again button reads Checking… meanwhile."},
      error: [
        {"sections/coverage_page", "couldnt_check",
         ["Couldn't check public", "There is no result for this schema."]},
        {"sections/coverage_page", "schema_not_found",
         ["Schema support_2019 was not found.", "Use public schema"]},
        {"sections/coverage_page", "schema_not_found_no_public",
         ["Schema support_2019 was not found.", "Choose a schema from the list."]}
      ],
      long: {"sections/coverage_page", "long_names", [@long_table, @long_off_table]}
    },
    %{
      area: "Coverage verdict",
      components: [{CoverageLive.Components, :coverage_verdict}],
      new: [],
      normal: [
        {"sections/coverage_verdict", "tracked_ready", ["Coverage for public", "Ready"]},
        {"sections/coverage_verdict", "warnings",
         ["1 table has a warning. It does not block Ready."]}
      ],
      empty:
        {"sections/coverage_verdict", "empty",
         ["No tables found", "Schema support_archive has no tables to check."]},
      loading:
        {:cannot,
         "The verdict is drawn from a finished check; it has no clause for a running one."},
      error:
        {"sections/coverage_verdict", "earlier_results",
         ["Coverage for public", "Couldn't check"]},
      long: {"sections/coverage_verdict", "long_schema", ["Coverage for #{@long_schema}"]}
    },
    %{
      area: "Coverage by table",
      components: [{CoverageLive.Rows, :coverage_table}],
      new: [],
      normal: [
        {"sections/coverage_table", "needs_fix", ["Needs a fix", "Not covered", "Expected gap"]},
        {"sections/coverage_table", "covered", ["Changes are listed under each partition."]},
        {"sections/coverage_table", "warning", ["Optional fix"]},
        {"sections/coverage_table", "partitioned",
         ["Add capture to public.ticket_events to cover this partition"]},
        {"sections/coverage_table", "partition_fault",
         ["Fix partition public.ticket_events_2026_12."]}
      ],
      empty: {:cannot, "No table is drawn for a schema with no tables; the verdict says so."},
      loading:
        {:cannot, "The table is drawn from a finished check; it has no clause for a running one."},
      error:
        {:cannot,
         "The table has no error form: a failed check keeps the earlier table as it was, " <>
           "or draws none, and the check result says why."},
      long: {"sections/coverage_table", "long_names", [@long_table, @long_off_table]}
    },
    %{
      area: "Redaction page",
      components: [{PolicyRedactionLive, :inspection}, {PolicyRedactionLive, :inspection_results}],
      new: ["sections/redaction_inspection"],
      normal: [
        {"sections/redaction_inspection", "ordinary",
         ["Configured policy matches deployed trigger policy"]},
        {"sections/redaction_inspection", "drift", ["Redaction drift detected"]},
        {"sections/redaction_inspection", "partial", ["Deployed policy could not be inspected"]}
      ],
      empty:
        {"sections/redaction_inspection", "no_policy",
         [
           "No configured policy to compare",
           "No configured redaction policies were found for this inspection."
         ]},
      loading:
        {:cannot, "The policy is compared before the page is drawn, so it has no waiting form."},
      error: [
        {"sections/redaction_inspection", "unavailable",
         ["Policy inspection is unavailable for schema support."]},
        {"sections/redaction_inspection", "invalid_schema",
         ["Could not load redaction policy for missing", "Choose a schema from the list."]}
      ],
      long:
        {"sections/redaction_inspection", "long_names",
         ["Redaction policy", @long_table, @long_masked, @long_left_out]}
    },
    %{
      area: "Results page",
      components: [{EvidenceLive, :presentation}],
      new: ["sections/results_page"],
      normal: [
        {"sections/results_page", "saved_results",
         ["See only Audit cleanup", "walk-retention-globex-weekly"]},
        {"sections/results_page", "history", ["All cleanup results", "Back to latest results"]}
      ],
      empty: [
        {"sections/results_page", "none_yet",
         ["No results yet", "Saved results will appear here when your app records them."]},
        {"sections/results_page", "not_found",
         ["Cleanup result not found", "This result doesn’t exist or may have been removed."]}
      ],
      loading:
        {:cannot, "Saved results are read before the page is drawn, so it has no waiting form."},
      error: [
        {"sections/results_page", "invalid_link",
         ["Link not recognized", "This link doesn’t point to a saved result."]},
        {"sections/results_page", "unavailable", ["Results unavailable", "Retry"]}
      ],
      long: {"sections/results_page", "long_reference", [@long_reference]}
    },
    %{
      area: "Saved result row",
      components: [{EvidenceLive, :saved_evidence}],
      new: ["sections/saved_evidence"],
      normal: {"sections/saved_evidence", "completed", ["Completed"]},
      empty:
        {:cannot,
         "A row is one saved result; with none, no row is drawn and the page shows its empty state."},
      loading: {:cannot, "A row is drawn from a result already read; it has no waiting form."},
      error: {"sections/saved_evidence", "failed", ["Failed", "walk-retention-globex-monthly"]},
      long: {"sections/saved_evidence", "long-reference", [@long_reference]},
      counts: [{"sections/saved_evidence", "history", 2, "article.tl-evidence__record"}]
    },
    %{
      area: "Cleanup history",
      components: [{RetentionComponents, :run_history}],
      new: [],
      normal: [
        {"sections/cleanup_history", "completed", ["Completed", "Automatic"]},
        {"sections/cleanup_history", "queued",
         ["Queued", "Not started", "No start time recorded"]},
        {"sections/cleanup_history", "running", ["Running", "2500 recorded so far"]}
      ],
      empty:
        {:cannot,
         "The page draws no list with no cleanups; it says No cleanups recorded instead."},
      loading:
        {:cannot,
         "The page reads the cleanups before it draws the list; waiting and a failed " <>
           "read are shown by the page, not the list."},
      error: [
        {"sections/cleanup_history", "mixed",
         [
           "Couldn’t finish: error while deleting.",
           "continues from here.",
           "4200 before it stopped",
           "Run cleanup again"
         ]},
        {"sections/cleanup_history", "invalid_policy",
         [
           "Couldn’t finish: invalid retention settings.",
           "Ask your developers to fix the retention settings."
         ]},
        {"sections/cleanup_history", "disabled",
         ["Couldn’t finish: cleanup was off.", "Ask your developers to turn cleanup on."]},
        {"sections/cleanup_history", "abandoned",
         [
           "Couldn’t finish: interrupted.",
           "continues from here.",
           "1500 before it stopped",
           "Run cleanup again"
         ]}
      ],
      long: [
        {"sections/cleanup_history", "capped", ["Showing the latest 40 cleanups."]},
        {"sections/cleanup_history", "long_id", ["req_4...98113", "9999999999"]}
      ],
      counts: [{"sections/cleanup_history", "capped", 40, "tr[data-status]"}]
    },
    %{
      area: "Audit cleanup page",
      components: [{RetentionComponents, :retention_page}],
      new: ["sections/audit_cleanup"],
      normal: [
        {"sections/audit_cleanup", "scheduled",
         ["Automatic cleanup", "Every hour", "Next cleanup", "Start a cleanup"]},
        {"sections/audit_cleanup", "stopped",
         [
           "Automatic cleanup isn't running",
           "Audit history keeps growing until your app starts the cleanup job."
         ]},
        {"sections/audit_cleanup", "off",
         [
           "Automatic cleanup is off",
           "Audit history keeps growing until you turn cleanup on in your app configuration."
         ]},
        {"sections/audit_cleanup", "with_results",
         ["Cleanup results", "Recorded by your app, separate from the cleanup log."]}
      ],
      empty: {"sections/audit_cleanup", "no_cleanups", ["No cleanups recorded"]},
      loading: {"sections/audit_cleanup", "loading", ["Loading cleanup history…"]},
      error: [
        {"sections/audit_cleanup", "history_failed",
         ["Cleanup history could not be loaded", "Refresh cleanup history"]},
        {"sections/audit_cleanup", "results_failed", ["Cleanup results could not be loaded"]}
      ],
      long: {"sections/audit_cleanup", "long_values", ["req_4...98113", "9999999999"]}
    },
    %{
      area: "Start a cleanup",
      components: [
        {RetentionComponents, :start_cleanup_page},
        {RetentionComponents, :retention_preview}
      ],
      new: ["sections/start_cleanup"],
      normal: [
        {"sections/start_cleanup", "records_to_delete",
         ["Estimated audit changes to delete: 14", "Start the cleanup"]},
        {"sections/start_cleanup", "confirmation_estimate",
         ["Estimated audit changes to delete: 14"]}
      ],
      empty:
        {"sections/start_cleanup", "nothing_to_delete",
         ["Nothing to delete. No audit changes are eligible for cleanup."]},
      loading: {"sections/start_cleanup", "estimating", ["Estimating deletions…"]},
      error: [
        {"sections/start_cleanup", "failed",
         ["The deletion estimate isn’t available.", "Estimate deletions"]},
        {"sections/start_cleanup", "start_refused",
         [
           "The cleanup didn’t start because your request couldn’t be recorded.",
           "Estimate deletions"
         ]}
      ],
      long:
        {"sections/start_cleanup", "large_count",
         ["Estimated audit changes to delete: 12480315", "Start the cleanup"]}
    },
    %{
      area: "Export history",
      components: [
        {ExportComponents, :job_history},
        {ExportComponents, :history_loading},
        {ExportComponents, :history_empty},
        {ExportComponents, :history_error},
        {ExportComponents, :scoped_history_unavailable}
      ],
      new: [],
      normal: [
        {"sections/export_job_history", "ready", ["Ready to download", "Download export"]},
        {"sections/export_job_history", "failed", ["Processing", "Failed"]},
        {"sections/export_job_history", "unavailable", ["File unavailable"]}
      ],
      empty:
        {"sections/export_job_history", "no_exports",
         ["No export jobs", "Start an export from Timeline to see its status here."]},
      loading:
        {:cannot,
         "The jobs are read before the page is drawn, so the mounted page never shows its " <>
           "loading text."},
      error: [
        {"sections/exports/error", "could_not_load",
         ["Export history could not be loaded.", "Refresh export history"]},
        {"sections/exports/error", "actor_unavailable",
         [
           "Export history isn’t available because Threadline can’t tell who you are. " <>
             "Ask your developers to identify signed-in users."
         ]}
      ],
      long:
        {"sections/export_job_history", "long_values", ["Request or job ID", @cut_correlation]}
    },
    %{
      area: "Export details",
      components: [{ExportComponents, :job_detail}, {ExportComponents, :job_unavailable}],
      new: ["sections/export_job_details"],
      normal: [
        {"sections/export_job_details", "ready",
         ["Completed", "Download export", "View in Timeline"]},
        {"sections/export_job_details", "preparing", ["Processing", "ticket_replies"]}
      ],
      empty:
        {:cannot,
         "Details open one chosen export, so there is no empty form; an id that " <>
           "matches none shows Export unavailable."},
      loading:
        {:cannot,
         "The export is read before its details are drawn, so they have no waiting form."},
      error: [
        {"sections/export_job_details", "failed",
         ["Failed", "Export failed. Return to Timeline to try again with the same filters."]},
        {"sections/export_job_details", "file_unavailable", ["File unavailable"]},
        {"sections/export_job_details", "expired", ["Export expired", "Expires"]},
        {"sections/export_job_details", "unavailable",
         ["Export unavailable", "Choose another export from the list."]}
      ],
      long:
        {"sections/export_job_details", "long_values",
         ["Export details", "Request or job ID", @cut_correlation]}
    },
    %{
      area: "Timeline results",
      components: [
        {Changes, :change_list},
        {Filters, :results_feedback},
        {Filters, :results_empty},
        {Filters, :results_error}
      ],
      new: [],
      normal: [
        {"sections/timeline_results", "busy-support-shift",
         ["Showing 50 of 50 matching changes"]},
        {"sections/timeline_results", "matching-changes", ["Showing 2 of 2 matching changes"]}
      ],
      empty: [
        {"sections/timeline_results", "no-matches",
         ["No changes match these filters", "Clear filters"]},
        {"sections/timeline_results", "first-run",
         ["No captured changes in this window", "Reset to last 24h"]},
        {"sections/timeline_results", "future-window",
         ["No captured changes in this time window", "Threadline has audit data outside it."]},
        {"sections/timeline_results", "unknown-table",
         [
           "No audited table named “ticket_archive” in the public schema.",
           "Audited tables: ticket_replies, tickets"
         ]}
      ],
      loading:
        {:cannot,
         "Changes are read before Timeline is drawn, so the results have no waiting form; " <>
           "only the Apply button reads Applying filters… meanwhile."},
      error:
        {"sections/timeline_results", "search-unavailable",
         ["Couldn’t load changes", "Your filters are still applied.", "Retry search"]},
      long: [
        # The list cuts both in the middle.
        {"sections/timeline_results", "long-identifiers",
         ["customer_supp..._translations", "enterprise-supp...cme.example.com"]},
        {"sections/timeline_results", "large-export", ["Large export — will stream in chunks."]},
        {"sections/timeline_results", "truncated-export",
         ["CSV, JSON and NDJSON downloads stop at 10,000 rows."]}
      ],
      counts: [
        {"sections/timeline_results", "busy-support-shift", 50, ~s([data-testid="timeline-row"])},
        {"sections/timeline_results", "matching-changes", 2, ~s([data-testid="timeline-row"])}
      ]
    },
    %{
      area: "Timeline header",
      components: [{Filters, :timeline_command}, {Filters, :active_filter_summary}],
      new: ["sections/timeline_header"],
      normal: [
        {"sections/timeline_header", "default_window",
         [
           "Timeline",
           "Active filters",
           "Time window",
           "24h",
           "2026-05-26T12:00",
           "2026-05-27T12:00"
         ]},
        {"sections/timeline_header", "filtered",
         [
           "Time window",
           "1h",
           "ticket_replies",
           "req_4521_reply_and_close",
           "maya.chen@replydock.example (user)"
         ]}
      ],
      empty:
        {:cannot,
         "The header always draws its title, the search form and the Active filters line, " <>
           "so it is never empty."},
      loading:
        {:cannot,
         "The header is drawn from the applied filters and has no waiting form; " <>
           "only the Apply button reads Applying filters… meanwhile."},
      error:
        {"sections/timeline_header", "needs_correction",
         ["Requested filters", "Not applied", "Enter an actor ID to apply this filter."]},
      long: {"sections/timeline_header", "long_values", [@long_actor, @long_request]}
    },
    %{
      area: "Filter form",
      components: [{Filters, :filter_form}, {Filters, :results_validation}],
      new: [],
      normal: [
        {"groups/timeline_filters", "filters-start", ["Search Timeline", "More filters"]},
        {"groups/timeline_filters", "filters-selected",
         ["ticket_replies", "req_4521_reply_and_close", "maya.chen@replydock.example"]}
      ],
      empty:
        {:cannot, "Every field is optional, so a blank field is not a separate empty state."},
      loading:
        {:cannot,
         "The form has no waiting form; only the Apply button reads Applying filters… " <>
           "while the server works."},
      error:
        {"groups/timeline_filters", "filters-need-correction",
         ["Enter an actor ID to apply this filter."]},
      long:
        {"groups/timeline_filters", "filters-long",
         [@long_record_table, @long_actor, @long_request]}
    },
    %{
      area: "Record lookup",
      components: [{RecordLookup, :lookup}],
      new: [],
      normal:
        {"sections/timeline_record_lookup", "lookup",
         ["Look up a record", "ticket_replies", "be1762ea-4371-406c-af82-cbbe4dd27126"]},
      empty: {:cannot, "With no audited tables the lookup draws nothing at all."},
      loading:
        {:cannot, "Opening a record goes to its history page; the lookup has no waiting form."},
      error:
        {"sections/timeline_record_lookup", "validation",
         ["Choose a table to open record history."]},
      long: {"sections/timeline_record_lookup", "long", [@long_record_table, @long_record_id]}
    },
    %{
      area: "Search tools",
      components: [{Filters, :timeline_filter_drawer}],
      new: ["sections/search_tools"],
      normal:
        {"sections/search_tools", "saved_searches",
         [
           "Save, share, or export the applied Timeline search.",
           "Ticket #4521 reply",
           "Carry to Exports",
           "Export changes",
           "Copy search URL"
         ]},
      empty: [
        {"sections/search_tools", "no_saved_searches",
         ["No saved searches", "Save the applied Timeline filters to return to this search."]},
        {"sections/search_tools", "anonymous_session", ["Coverage", "Copy search URL"]}
      ],
      loading:
        {:cannot,
         "Search tools is drawn with the page, from searches already read; it has no waiting form."},
      error: [
        {"sections/search_tools", "needs_correction",
         ["Fix the Timeline filters before sharing this search."]},
        {"sections/search_tools", "save_failed", ["Could not save this search. Try again."]}
      ],
      long: {"sections/search_tools", "long_names", [@long_search_name, @long_actor]}
    },
    %{
      area: "Delete saved search",
      components: [{SavedSearchModal, :saved_search_delete_modal}],
      new: ["sections/delete_saved_search"],
      normal:
        {"sections/delete_saved_search", "confirm",
         [
           "Delete saved search “Ticket #4521 reply”? This removes it from your saved searches.",
           "Keep saved search",
           "Delete search"
         ]},
      empty: {:cannot, "The dialog opens for one saved search; it has no empty form."},
      loading:
        {:cannot, "The dialog is drawn from a search already read; it has no waiting form."},
      error: [
        {"sections/delete_saved_search", "could_not_delete",
         ["Could not delete this saved search. Try again."]},
        {"sections/delete_saved_search", "no_longer_available",
         ["This saved search is no longer available."]}
      ],
      long: {"sections/delete_saved_search", "long_name", [@long_search_name]}
    },
    %{
      area: "Row history drawer",
      components: [{RowHistoryView, :drawer}],
      new: [],
      normal: [
        {@drawer, "ordinary",
         ["Row history: ticket_replies", "internal_note_body [REDACTED]", "Row timeline"]},
        {@drawer, "deleted_snapshot",
         ["This row snapshot was deleted at the selected time.", "DELETE"]}
      ],
      empty: {@drawer, "empty_timeline", ["No changes are recorded for this record."]},
      loading:
        {:cannot,
         "The history and snapshot are read before the drawer is drawn, so it has no waiting form."},
      error: [
        {@drawer, "unavailable",
         [
           "Row history is unavailable. Retry row history or return to Timeline.",
           "Retry row history"
         ]},
        {@drawer, "invalid_snapshot_time", ["This snapshot time is invalid."]}
      ],
      long:
        {@drawer, "long_values",
         ["customer_support_ticket_replies_archive", "return-label-4521-東京-warehouse-04"]}
    },
    %{
      area: "Transaction summary",
      components: [{TransactionLive, :transaction_summary}, {TransactionLive, :load_error}],
      new: [],
      normal: [
        {"sections/transaction_summary", "ticket-reply",
         ["Acme ticket #4521", "Audit action", "walk-acme-4521-close"]},
        {"sections/transaction_summary", "integer-actor-id", ["user/8431905117"]}
      ],
      empty: {"sections/transaction_summary", "capture-only", ["Shipment PX-8012", "Unknown"]},
      loading:
        {:cannot,
         "The transaction is read before the page is drawn, so the summary has no waiting form."},
      error:
        {"sections/transaction_summary", "transaction-unavailable",
         ["Transaction details unavailable", "Retry or return to Timeline."]},
      long:
        {"sections/transaction_summary", "long-references",
         [@long_actor, @long_audit_action, @cut_request]}
    },
    %{
      area: "Audit changes",
      components: [{TransactionLive, :change_list}],
      new: [],
      normal: [
        {"sections/audit_changes", "reply-and-close",
         ["2 audit changes", "Inserted into ticket_replies", "Updated tickets"]},
        {"sections/audit_changes", "similar-ticket-updates",
         ["3 audit changes", "Record ID 4817"]}
      ],
      empty: [
        {"sections/audit_changes", "deleted-reply",
         [
           "Deleted from ticket_replies",
           "Deletion recorded",
           "Any earlier values of this record are in Row history."
         ]},
        {"sections/audit_changes", "unchanged-save",
         ["Updated tickets", "No captured field changed"]}
      ],
      loading:
        {:cannot,
         "The changes are read with the transaction before the list is drawn, so it has no " <>
           "waiting form."},
      error:
        {"sections/audit_changes", "transaction-unavailable", ["Transaction details unavailable"]},
      long:
        {"sections/audit_changes", "composite-record-key",
         [
           "customer_support_ticket_reply_translations",
           "Show full translated_reply_body after value"
         ]},
      counts: [
        {"sections/audit_changes", "reply-and-close", 2,
         ~s([data-testid="transaction-change-row"])},
        {"sections/audit_changes", "similar-ticket-updates", 3,
         ~s([data-testid="transaction-change-row"])}
      ]
    },
    %{
      area: "Field comparison",
      components: [{TransactionLive, :field_comparison}],
      new: ["sections/field_comparison"],
      normal: [
        {"sections/field_comparison", "insert",
         ["I've sent a new return lab", "internal_note_body [REDACTED]"]},
        {"sections/field_comparison", "update", ["status Before open After closed"]}
      ],
      empty: [
        {"sections/field_comparison", "not_stored", ["status closed"]},
        {"sections/field_comparison", "redacted", ["Before [REDACTED] After [REDACTED]"]},
        {"sections/field_comparison", "null_value", ["After null"]},
        {"sections/field_comparison", "omitted", ["Before (omitted) After high"]},
        {"sections/field_comparison", "absent", ["Before normal After (absent)"]}
      ],
      loading:
        {:cannot,
         "Values are read with the transaction before they are drawn; a field has no waiting form."},
      error:
        {:cannot,
         "A field has no error form: when the read fails, the transaction says its details " <>
           "are unavailable and no field is drawn."},
      long: [
        {"sections/field_comparison", "json", ["Show full delivery_details after value"]},
        {"sections/field_comparison", "long_text",
         ["Show full customer_support_message_body after value"]}
      ]
    },
    %{
      area: "App shell",
      components: [{UI.Page, :shell}, {SurfaceHeader, :surface_header}],
      new: ["groups/app_shell"],
      normal: [
        {"groups/app_shell", "full-access", ["public: Ready", "Investigate", "Audit cleanup"]},
        {"groups/app_shell", "support-access", ["Read-only support access", "Timeline"]}
      ],
      empty: {"components/page/surface_header", "no_tables", ["public: No tables found"]},
      loading:
        {:cannot,
         "The top bar is drawn with the page, from a check already read; it has no waiting form."},
      error: {"groups/app_shell", "coverage-check-failed", ["public: Couldn't check"]},
      long: {"groups/app_shell", "long-schema", ["#{@long_schema}: Ready"]}
    },
    %{
      area: "Clipboard feedback",
      components: [{UI.Display, :ref}, {UI.Display, :inline_copy}],
      new: ["groups/clipboard_feedback"],
      normal: [
        {"groups/clipboard_feedback", "pinned", ["Copied to clipboard"]},
        {"groups/clipboard_feedback", "copy-a-reference", ["Delivery reference", "Ticket ID"]}
      ],
      empty:
        {:cannot, "Feedback is drawn only after a copy; before one there is nothing to show."},
      loading:
        {:cannot,
         "The notification is drawn once the copy has answered, so it has no waiting form. A " <>
           "button with a status line reads Copying… for that moment, which only the copy script writes."},
      error: {"groups/clipboard_feedback", "copy-failed", [@copy_failed, @copy_request]},
      long:
        {"groups/clipboard_feedback", "long-value", [@cut_copy_request, "Copied to clipboard"]}
    },
    %{
      area: "Toast notifications",
      components: [{UI.Overlay, :toast}],
      new: [],
      normal: [
        {@toast, "success", ["Copied to clipboard"]},
        {"groups/clipboard_feedback", "pinned", ["Copied to clipboard"]}
      ],
      empty: {:cannot, "With no message, no toast is drawn."},
      loading: {:cannot, "A toast reports something that has happened; it has no waiting form."},
      error: [
        {@toast, "error", [@copy_failed]},
        {"groups/clipboard_feedback", "copy-failed", [@copy_failed]}
      ],
      long:
        {:cannot,
         "The product raises two toasts, each with a fixed sentence; neither carries a long value."}
    },
    %{
      area: "Detail header",
      components: [{UI.Page, :detail_header}],
      new: [],
      normal: [
        {@header, "ordinary", ["Transaction"]},
        {@header, "metadata", ["maya.chen@replydock.example", "Request or job ID"]}
      ],
      empty:
        {:cannot,
         "Both pages that draw the header, row history and actor history, always give it a title."},
      loading: {:cannot, "The header is drawn with the page; it has no waiting form."},
      error:
        {:cannot,
         "The header has no error form. Row history reports a failed read below it; actor " <>
           "history has no failed-read state, so no header is drawn."},
      long: [
        {@header, "long_title", ["#{@long_record_table} / "]},
        {@header, "long_reference", ["Request or job ID"]}
      ]
    }
  ]

  # What each row holds: how many states show its normal, empty, loading, error
  # and long cases (0 where a case cannot happen), how many components it names
  # and how many counts it checks. The checks below cannot see a row built only
  # from primitives disappear, or a case lose one of several states.
  @held [
    {"Coverage check result", [1, 2, 0, 2, 1], 2, 0},
    {"Coverage page", [1, 1, 0, 3, 1], 2, 0},
    {"Coverage verdict", [2, 1, 0, 1, 1], 1, 0},
    {"Coverage by table", [5, 0, 0, 0, 1], 1, 0},
    {"Redaction page", [3, 1, 0, 2, 1], 2, 0},
    {"Results page", [2, 2, 0, 2, 1], 1, 0},
    {"Saved result row", [1, 0, 0, 1, 1], 1, 1},
    {"Cleanup history", [3, 0, 0, 4, 2], 1, 1},
    {"Audit cleanup page", [4, 1, 1, 2, 1], 1, 0},
    {"Start a cleanup", [2, 1, 1, 2, 1], 2, 0},
    {"Export history", [3, 1, 0, 2, 1], 5, 0},
    {"Export details", [2, 0, 0, 4, 1], 2, 0},
    {"Timeline results", [2, 4, 0, 1, 3], 4, 2},
    {"Timeline header", [2, 0, 0, 1, 1], 2, 0},
    {"Filter form", [2, 0, 0, 1, 1], 2, 0},
    {"Record lookup", [1, 0, 0, 1, 1], 1, 0},
    {"Search tools", [1, 2, 0, 2, 1], 1, 0},
    {"Delete saved search", [1, 0, 0, 2, 1], 1, 0},
    {"Row history drawer", [2, 1, 0, 2, 1], 1, 0},
    {"Transaction summary", [2, 1, 0, 1, 1], 2, 0},
    {"Audit changes", [2, 2, 0, 1, 1], 1, 2},
    {"Field comparison", [2, 5, 0, 0, 2], 1, 0},
    {"App shell", [2, 1, 0, 1, 1], 2, 0},
    {"Clipboard feedback", [2, 0, 0, 1, 1], 2, 0},
    {"Toast notifications", [2, 0, 0, 2, 0], 1, 0},
    {"Detail header", [2, 0, 0, 0, 2], 1, 0}
  ]

  describe "the case table" do
    # Dropping a row or an entry on purpose means changing @held with it.
    test "holds every row, state, component and count" do
      assert Enum.map(@areas, &held/1) == @held
    end

    test "has no problem" do
      assert problems(@areas) == []
    end

    test "has every pattern and area in exactly one row" do
      shipped =
        for %{module: module, name: name} <- StorybookCoverage.components(), do: {module, name}

      assert component_problems(@areas, shipped) == []
    end

    test "leaves no pattern or area waiting for a story" do
      waiting =
        for {{:component, module, name}, {:pending, _phase}} <-
              StorybookCoverageManifest.entries(),
            do: {module, name}

      assert waiting == []
    end

    test "gives the failed copy the words the copy script writes" do
      assert File.read!(@copy_script) =~ ~s("#{@copy_failed}")
    end

    test "the succeeded check draws no alert" do
      {:ok, story} = read_story("sections/coverage_check")

      refute story.states["succeeded"].preview =~ "tl-alert"
    end

    test "with nothing to delete there is no button to start a cleanup" do
      {:ok, story} = read_story("sections/start_cleanup")

      refute story.states["nothing_to_delete"].preview =~ "Start the cleanup"
    end

    test "with no identifiable user, Search tools has no saved searches" do
      {:ok, story} = read_story("sections/search_tools")

      assert story.states["no_saved_searches"].preview =~ "Saved searches"
      refute story.states["anonymous_session"].preview =~ "Saved searches"
      refute story.states["anonymous_session"].preview =~ "Save search"
    end

    test "with no history, the drawer lists no changes" do
      {:ok, story} = read_story(@drawer)

      assert story.states["ordinary"].preview =~ "tl-subview__timeline"
      refute story.states["empty_timeline"].preview =~ "tl-subview__timeline"
    end

    test "a transaction without an action or request ID draws neither" do
      {:ok, story} = read_story("sections/transaction_summary")
      preview = story.states["capture-only"].preview

      refute preview =~ "Audit action"
      refute preview =~ "Request or job ID"
    end

    test "a new row, and a table without earlier values, show no Before column" do
      {:ok, story} = read_story("sections/field_comparison")

      assert story.states["update"].preview =~ "tl-diff__axis-label"
      refute story.states["insert"].preview =~ "tl-diff__axis-label"
      refute story.states["not_stored"].preview =~ "tl-diff__axis-label"
    end

    test "the long schema name is as long as PostgreSQL allows" do
      assert String.length(@long_schema) == 63
    end
  end

  # Made-up stories, so each kind of problem is shown to be reported without
  # depending on a real story having the fault. The made row is sound; each test
  # breaks one thing.
  describe "problems/1 reports" do
    @counted "sections/made"

    setup do
      states = %{
        "plain" => %{captions: ["A plain state"], preview: "<p>Tickets &amp; replies</p>"},
        "counted" => %{
          captions: ["Three tickets, 2 of them open, about ticket #4521"],
          preview:
            ~s(<ul><li class="row a" data-kind="t">one</li><li class="row">two</li><li>x</li></ul>)
        }
      }

      read = fn
        "sections/made" -> {:ok, %{states: states, ids: ["a", "b", "a"]}}
        _ -> :error
      end

      row = %{
        area: "Made",
        components: [],
        new: [],
        normal: {@counted, "plain", ["Tickets & replies"]},
        empty: {:cannot, "Nothing to be empty of."},
        loading: {:cannot, "Read before it is drawn."},
        error: {:cannot, "Nothing to fail."},
        long: {:cannot, "Fixed words."},
        counts: [{@counted, "counted", 3, "li"}, {@counted, "counted", 2, "li.row"}]
      }

      %{row: row, read: read}
    end

    test "nothing for a sound row", %{row: row, read: read} do
      assert problems([row], read) == []
    end

    test "a missing case", %{row: row, read: read} do
      for broken <- [Map.delete(row, :long), %{row | long: []}] do
        assert problems([broken], read) == [{:missing_case, "Made", :long}]
      end
    end

    test "a blank reason", %{row: row, read: read} do
      assert problems([%{row | empty: {:cannot, "  \n"}}], read) ==
               [{:blank_reason, "Made", :empty}]
    end

    test "a story that does not load", %{row: row, read: read} do
      broken = %{row | error: {"sections/gone", "plain", ["x"]}}

      assert problems([broken], read) == [{:no_story, "Made", :error, "sections/gone"}]
    end

    test "a screen or user-flow story", %{row: row, read: read} do
      for path <- ["screens/coverage/all_recorded", "user_flows/coverage_fix"] do
        broken = %{row | error: {path, "plain", ["x"]}}

        assert problems([broken], read) == [{:wrong_level, "Made", :error, path}]
      end
    end

    test "an unknown state id", %{row: row, read: read} do
      broken = %{row | error: {@counted, "gone", ["x"]}}

      assert problems([broken], read) == [{:unknown_state, @counted, "gone"}]
    end

    test "words that are not in the state, its captions aside", %{row: row, read: read} do
      for word <- ["Comments", "A plain state"] do
        broken = %{row | error: {@counted, "plain", [word]}}

        assert problems([broken], read) == [{:words_absent, @counted, "plain", word}]
      end

      broken = %{row | error: {@counted, "plain", []}}
      assert problems([broken], read) == [{:no_words, @counted, "plain"}]
    end

    test "words a state holds only in a field nobody sees", %{row: row} do
      preview =
        ~s(<input type="text" value="typed"><input type="hidden" value="unseen">) <>
          ~s(<input type="radio" value="unpicked">)

      states = %{"field" => %{captions: [], preview: preview}}
      read = fn _ -> {:ok, %{states: states, ids: []}} end
      broken = %{row | normal: {@counted, "field", ["typed", "unseen", "unpicked"]}, counts: []}

      assert problems([broken], read) ==
               [
                 {:words_absent, @counted, "field", "unseen"},
                 {:words_absent, @counted, "field", "unpicked"}
               ]
    end

    test "a number in a caption with no counts entry", %{row: row, read: read} do
      assert problems([%{row | counts: []}], read) ==
               [{:uncounted, @counted, "counted", 2}, {:uncounted, @counted, "counted", 3}]
    end

    test "a count the preview does not hold", %{row: row, read: read} do
      selector = ~s(li.row[data-kind="t"])
      broken = %{row | counts: [{@counted, "counted", 3, selector} | tl(row.counts)]}

      assert problems([broken], read) ==
               [{:wrong_count, @counted, "counted", selector, 3, 1}]
    end

    test "a duplicate id in a new story", %{row: row, read: read} do
      assert problems([%{row | new: [@counted]}], read) == [{:duplicate_id, @counted, "a"}]
    end
  end

  describe "component_problems/2 reports" do
    test "a pattern or area with no row or two, and a row naming what is not shipped" do
      area = Threadline.OperatorSurface.Live.Made

      shipped = [
        {area, :page},
        {area, :list},
        {Threadline.OperatorSurface.UI.Made, :button},
        {StressLive.Sections, :ui_matrix}
      ]

      rows = [%{components: [{area, :page}, {area, :gone}]}, %{components: [{area, :page}]}]

      assert component_problems(rows, shipped) == [
               {:no_row, {area, :list}},
               {:two_rows, {area, :page}},
               {:unknown_component, {area, :gone}}
             ]
    end
  end

  test "a state runs from its section to the next one, nested sections included" do
    html = """
    <div><section id="a" class="psb-user-flow__step"><h2 class="psb-user-flow__step-title"><a>A</a></h2>
    <section class="tl-card">inside</section></section>
    <section id="b" class="psb-user-flow__step"><p class="psb-user-flow__description">Said</p>b</section></div>
    """

    states = page_states(html)

    assert Map.keys(states) == ["a", "b"]
    assert states["a"].preview =~ "inside"
    assert states["a"].captions == ["A"]
    refute states["a"].preview =~ "psb-user-flow__step-title"
    assert states["b"].captions == ["Said"]
    refute states["b"].preview =~ "Said"
  end

  # Everything wrong with the rows. `read` gives a story's states and ids.
  defp problems(rows, read \\ &read_story/1) do
    shown = for row <- rows, kind <- @cases, entry <- entries(row, kind), do: {row, kind, entry}

    named =
      for {_row, _kind, {story, _state, _words}} <- shown, level?(story), uniq: true, do: story

    new = rows |> Enum.flat_map(& &1.new) |> Enum.uniq()
    stories = Map.new(Enum.uniq(named ++ new), &{&1, read.(&1)})
    counts = Enum.flat_map(rows, &Map.get(&1, :counts, []))

    case_problems(rows) ++
      Enum.flat_map(shown, &state_problems(&1, stories)) ++
      count_problems(counts, stories) ++
      caption_problems(named, stories, counts) ++
      id_problems(new, stories)
  end

  # What is wrong with who the rows speak for. `shipped` is every component.
  defp component_problems(rows, shipped) do
    named = Enum.flat_map(rows, & &1.components)
    times = Enum.frequencies(named)

    areas =
      for {module, _name} = component <- shipped,
          not StorybookCoverage.primitive?(module),
          module != StressLive.Sections,
          do: component

    Enum.sort(
      for(component <- areas, not is_map_key(times, component), do: {:no_row, component}) ++
        for(component <- areas, Map.get(times, component, 0) > 1, do: {:two_rows, component}) ++
        for(component <- Enum.uniq(named) -- shipped, do: {:unknown_component, component})
    )
  end

  defp held(row) do
    {row.area, Enum.map(@cases, &length(entries(row, &1))), length(row.components),
     length(Map.get(row, :counts, []))}
  end

  defp entries(row, kind) do
    case Map.get(row, kind) do
      {_story, _state, _words} = entry -> [entry]
      entries when is_list(entries) -> entries
      _ -> []
    end
  end

  defp case_problems(rows) do
    for row <- rows, kind <- @cases, problem = case_problem(Map.get(row, kind)), problem do
      {problem, row.area, kind}
    end
  end

  defp case_problem(value) when value in [nil, []], do: :missing_case

  defp case_problem({:cannot, reason}) do
    if not is_binary(reason) or String.trim(reason) == "", do: :blank_reason
  end

  defp case_problem(_entries), do: nil

  defp level?(story), do: story |> Path.split() |> hd() |> Kernel.in(@levels)

  defp state_problems({row, kind, {path, id, words}}, stories) do
    cond do
      not level?(path) ->
        [{:wrong_level, row.area, kind, path}]

      stories[path] == :error ->
        [{:no_story, row.area, kind, path}]

      true ->
        {:ok, story} = stories[path]
        word_problems(path, id, words, story.states[id])
    end
  end

  defp word_problems(path, id, _words, nil), do: [{:unknown_state, path, id}]
  defp word_problems(path, id, [], _state), do: [{:no_words, path, id}]

  defp word_problems(path, id, words, state) do
    text = screen_text(state.preview)
    for word <- words, not String.contains?(text, word), do: {:words_absent, path, id, word}
  end

  # A text field shows its value, so what is typed in one is on screen too.
  defp screen_text(html) do
    html
    |> String.replace(~r/<input\b[^>]*>/, fn input ->
      with true <- Regex.match?(~r/\stype="(text|datetime-local)"/, input),
           [_, value] <- Regex.run(~r/\svalue="([^"]*)"/, input) do
        " #{value} "
      else
        _ -> ""
      end
    end)
    |> plain_text()
  end

  defp count_problems(counts, stories) do
    Enum.flat_map(counts, fn {path, id, number, selector} ->
      with {:ok, story} <- Map.get(stories, path, :error),
           %{preview: preview} <- story.states[id] do
        case match_count(preview, selector) do
          ^number -> []
          found -> [{:wrong_count, path, id, selector, number, found}]
        end
      else
        _ -> [{:unknown_state, path, id}]
      end
    end)
  end

  defp caption_problems(named, stories, counts) do
    counted = MapSet.new(counts, fn {path, id, number, _selector} -> {path, id, number} end)

    for path <- Enum.sort(named),
        {:ok, story} <- [stories[path]],
        {id, state} <- Enum.sort(story.states),
        number <- state.captions |> Enum.flat_map(&numbers/1) |> Enum.uniq() |> Enum.sort(),
        not MapSet.member?(counted, {path, id, number}),
        do: {:uncounted, path, id, number}
  end

  defp id_problems(new, stories) do
    for path <- new,
        {:ok, story} <- [stories[path]],
        {id, times} <- Enum.sort(Enum.frequencies(story.ids)),
        times > 1,
        do: {:duplicate_id, path, id}
  end

  @number_words ~w(zero one two three four five six seven eight nine ten eleven twelve thirteen
                   fourteen fifteen sixteen seventeen eighteen nineteen)
                |> Enum.with_index()
                |> Map.new()
                |> Map.merge(%{
                  "twenty" => 20,
                  "thirty" => 30,
                  "forty" => 40,
                  "fifty" => 50,
                  "sixty" => 60,
                  "seventy" => 70,
                  "eighty" => 80,
                  "ninety" => 90,
                  "hundred" => 100,
                  "thousand" => 1000
                })

  # The numbers of two or more a caption states.
  defp numbers(caption) do
    text = String.replace(caption, ~r/#\d+/, "")

    digits =
      for [found] <- Regex.scan(~r/\b\d{1,3}(?:,\d{3})+\b|\b\d+\b/, text),
          do: found |> String.replace(",", "") |> String.to_integer()

    words =
      for [found] <- Regex.scan(~r/\b[a-z]+\b/i, text),
          number = @number_words[String.downcase(found)],
          do: number

    Enum.filter(digits ++ words, &(&1 >= 2))
  end

  @opening_tag ~r/<([a-z][\w-]*)((?:[^>"']|"[^"]*"|'[^']*')*)>/
  @selector ~r/\A([a-z][\w-]*)?((?:\.[\w-]+|\[[\w-]+(?:="[^"]*")?\])*)\z/

  # How many opening tags match a tag, classes and attributes.
  defp match_count(html, selector) do
    [_, tag, rest] =
      Regex.run(@selector, selector) ||
        flunk("#{selector} is not a selector this test can read")

    attributes = Regex.scan(~r/\[([\w-]+)(?:="([^"]*)")?\]/, rest)

    classes =
      ~r/\.([\w-]+)/
      |> Regex.scan(String.replace(rest, ~r/\[[^\]]*\]/, ""), capture: :all_but_first)
      |> List.flatten()

    Enum.count(Regex.scan(@opening_tag, html), fn [_, name, body] ->
      (tag == "" or tag == name) and classes -- class_list(body) == [] and
        Enum.all?(attributes, &attribute?(body, &1))
    end)
  end

  defp class_list(body) do
    case Regex.run(~r/\sclass="([^"]*)"/, body) do
      [_, classes] -> String.split(classes)
      nil -> []
    end
  end

  defp attribute?(body, [_, name]), do: Regex.match?(~r/\s#{name}(?=[\s=\/]|\z)/, body)
  defp attribute?(body, [_, name, value]), do: String.contains?(body, ~s( #{name}="#{value}"))

  # A story's states and the element ids on its page.
  defp read_story(path) do
    case ThreadlinePhoenixWeb.Storybook.load_story(path) do
      {:ok, story} -> {:ok, read_story(story.storybook_type(), story)}
      _ -> :error
    end
  end

  defp read_story(:page, story) do
    html =
      fn assigns -> story.render(assigns) end
      |> Phoenix.LiveViewTest.render_component(%{})
      |> on_page()

    %{states: page_states(html), ids: element_ids(html)}
  end

  defp read_story(:component, story) do
    states =
      Map.new(variations(story), fn variation ->
        {Atom.to_string(variation.id),
         %{
           captions: List.wrap(variation.description),
           preview: story |> markup(variation) |> on_page()
         }}
      end)

    %{states: states, ids: states |> Map.values() |> Enum.flat_map(&element_ids(&1.preview))}
  end

  # Styles, scripts and inert templates draw nothing.
  defp on_page(html),
    do: String.replace(html, ~r/<(style|script|template)\b[^>]*>.*?<\/\1>/s, "")

  defp element_ids(html),
    do: ~r/\sid="([^"]*)"/ |> Regex.scan(html, capture: :all_but_first) |> List.flatten()

  @step ~r/<section\b[^>]*\bclass="[^"]*\bpsb-user-flow__step\b[^"]*"[^>]*>/
  @caption ~r/<(h2|p)\b[^>]*\bclass="psb-user-flow__(?:step-title|description)"[^>]*>(.*?)<\/\1>/s

  defp page_states(html) do
    starts = for [{at, _}] <- Regex.scan(@step, html, return: :index), do: at
    ends = Enum.drop(starts, 1) ++ [byte_size(html)]

    starts
    |> Enum.zip(ends)
    |> Map.new(fn {from, to} ->
      section = binary_part(html, from, to - from)
      [_, id] = Regex.run(~r/\A<section\b[^>]*?\sid="([^"]*)"/, section)
      captions = for [_, _, text] <- Regex.scan(@caption, section), do: plain_text(text)

      {id, %{captions: captions, preview: String.replace(section, @caption, "")}}
    end)
  end

  defp variations(story) do
    Enum.flat_map(story.variations(), fn
      %VariationGroup{variations: grouped} -> grouped
      variation -> [variation]
    end)
  end

  defp markup(story, variation) do
    ThreadlinePhoenixWeb.Storybook
    |> RenderingContext.build(story, %{variation | template: false}, %{})
    |> ComponentRenderer.render()
    |> Phoenix.HTML.Safe.to_iodata()
    |> IO.iodata_to_binary()
  end

  # The words on screen: no tags, entities decoded, spaces collapsed.
  defp plain_text(html) do
    html
    |> String.replace(~r/<[^>]*>/, "")
    |> String.replace("&#39;", "'")
    |> String.replace("&quot;", ~s("))
    |> String.replace("&lt;", "<")
    |> String.replace("&gt;", ">")
    |> String.replace("&amp;", "&")
    |> String.replace(~r/\s+/, " ")
    |> String.trim()
  end
end
