defmodule ThreadlinePhoenixWeb.StorybookScreenStatesTest do
  @moduledoc """
  The states of each operator screen in Storybook (CAT-04). No browser, no
  database.

  ## The table

  One row per screen folder under `storybook/screens/`. A row's `kinds` answers
  each of `normal`, `empty`, `loading`, `error`, `denied`, `missing`, `long`
  and `scoped` with the ids of states that show it, `{:cannot, reason}`, or
  `{:area, story, state id}` for a situation that an area control reports
  without changing the screen, or `{:screen, screen, state id}` for one that
  the same component shows on another screen. A row's states may also match no
  kind.

  A state is `%{id, story, words, from, proof}`:

    * `story` is a file in the row's folder. Its rendered text holds every word.
      Every story in the folder belongs to exactly one state.
    * `from` is the library function on the mounted path that produces the
      state.
    * `proof` is `{mounted test file, test name}`. That file drives a mounted
      screen, and every word is inside a positive `assert` of that test. Words
      the library cannot show on its own pages therefore cannot be claimed.

  No two states of a screen have the same words. `counts` holds
  `{story, number, selector}`: the story must hold that many matches, and a
  total a screen prints needs an entry. The number of states per screen is also
  recorded in `StorybookCoverageManifest.screen_state_counts/0`, so removing a
  state takes an edit there too.
  """
  use ExUnit.Case, async: true

  import ThreadlinePhoenixWeb.StorybookRender
  import ThreadlinePhoenixWeb.StorybookScreenStates

  alias Threadline.OperatorSurface.Components.SurfaceHeader
  alias Threadline.OperatorSurface.Live.{ActorLive, RowHistoryComponent, RowHistoryLive}
  alias Threadline.OperatorSurface.Live.CoverageLive.Components, as: CoverageComponents
  alias Threadline.OperatorSurface.Live.CoverageLive.Page, as: CoveragePage
  alias Threadline.OperatorSurface.Live.CoverageLive.Rows, as: CoverageRows
  alias Threadline.OperatorSurface.Live.{EvidenceLive, PolicyRedactionLive}
  alias Threadline.OperatorSurface.Live.ExportStatusLive
  alias Threadline.OperatorSurface.Live.ExportStatusLive.Components, as: ExportComponents
  alias Threadline.OperatorSurface.Live.RetentionHistoryLive
  alias Threadline.OperatorSurface.Live.RetentionHistoryLive.Components, as: RetentionComponents
  alias Threadline.OperatorSurface.Live.{RowHistoryView, TimelineLive, TransactionLive}
  alias Threadline.OperatorSurface.Live.TimelineLive.{Changes, Filters}
  alias Threadline.OperatorSurface.Live.TimelineLive.Helpers, as: TimelineHelpers
  alias Threadline.OperatorSurface.Presentation
  alias Threadline.OperatorSurface.Unsupported
  alias Threadline.Policy.RedactionPresenter
  alias ThreadlinePhoenix.Demo.Manifest
  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}
  alias ThreadlinePhoenixWeb.StorybookCoverageManifest

  @timeline_test "test/threadline/operator_surface/live/timeline_live_test.exs"
  @transaction_test "test/threadline/operator_surface/transaction_live_test.exs"

  @row_history_test "test/threadline/operator_surface/live/row_history_live_test.exs"
  @actor_test "test/threadline/operator_surface/live/actor_live_test.exs"
  @export_test "test/threadline/operator_surface/live/export_status_live_test.exs"
  @retention_test "test/threadline/operator_surface/live/retention_history_live_test.exs"
  @coverage_test "test/threadline/operator_surface/live/coverage_live_test.exs"
  @fix_loop_test "test/threadline/operator_surface/live/coverage_fix_loop_test.exs"
  @evidence_test "test/threadline/operator_surface/live/evidence_live_test.exs"
  @redaction_test "test/threadline/operator_surface/live/policy_redaction_live_test.exs"

  @timeline_row ~s([data-testid="timeline-row"])
  @actor_row ~s([data-testid="actor-transaction-row"])
  @change_row ~s([data-testid="transaction-change-row"])

  @rows [
    %{
      screen: "timeline",
      kinds: [
        normal: [:busy_shift, :several_changes_one_transaction],
        empty: [:no_matches, :first_run],
        loading: {:cannot, "The changes are read before the page is drawn."},
        error: [:search_unavailable, :filters_need_correction, :unknown_table],
        denied: {:cannot, "A mount that is not authorized redirects away."},
        missing: {:cannot, "Timeline is a list. It addresses no record."},
        long: [:long_identifiers, :more_than_10000_matches],
        scoped: [:support_view]
      ],
      states: [
        %{
          id: :busy_shift,
          story: "busy_shift",
          words: [
            "Showing 50 of 50 matching changes",
            "staged-attachment-retention",
            "ticket-sla-clock"
          ],
          from: {Changes, :change_list},
          proof: {@timeline_test, "a busy shift lists every change, job and system actors too"}
        },
        %{
          id: :several_changes_one_transaction,
          story: "several_changes_one_transaction",
          words: [
            "Showing 2 of 2 matching changes",
            "closer@acme.example.com",
            "walk-acme-4521-close"
          ],
          from: {Changes, :change_list},
          proof:
            {@timeline_test, "a reply that closes a ticket lists both changes and who made them"}
        },
        %{
          id: :no_matches,
          story: "no_matches",
          words: [
            "No changes match these filters",
            "Try a wider date range or adjust the filters, then apply again."
          ],
          from: {Filters, :results_empty},
          proof: {@timeline_test, "filtered empty Timeline uses the approved recovery copy"}
        },
        %{
          id: :first_run,
          story: "first_run",
          words: ["No captured changes in this window"],
          from: {Filters, :results_empty},
          proof:
            {@timeline_test,
             "TIME-02: first-run empty and filtered no-data states keep distinct meanings"}
        },
        %{
          id: :search_unavailable,
          story: "search_unavailable",
          words: ["Couldn’t load changes", "Your filters are still applied.", "Retry search"],
          from: {TimelineLive, :query_error},
          proof:
            {@timeline_test,
             "query B failure clears A, retry succeeds under the same scope, and host denial stops before mount"}
        },
        %{
          id: :filters_need_correction,
          story: "filters_need_correction",
          words: ["Enter an actor ID to apply this filter.", "Not applied"],
          from: {TimelineLive, :filter_error},
          proof:
            {@timeline_test,
             "actor kind without actor id renders an error and no unfiltered rows"}
        },
        %{
          id: :unknown_table,
          story: "unknown_table",
          words: [
            "No audited table named",
            "in the public schema. Select an audited table or clear the table filter."
          ],
          from: {TimelineHelpers, :unknown_table_message},
          proof: {@timeline_test, "Case 7: Unknown table renders the known-tables hint"}
        },
        %{
          id: :window_ahead_of_the_data,
          story: "window_ahead_of_the_data",
          words: [
            "No captured changes in this time window",
            "Threadline has audit data outside it."
          ],
          from: {TimelineLive, :future_window_empty?},
          proof:
            {@timeline_test,
             "F-402: future-window empty state explains data exists outside the selected window"}
        },
        %{
          id: :long_identifiers,
          story: "long_identifiers",
          words: [
            "customer_supp..._translations",
            "enterprise-supp...cme.example.com",
            "Showing 1 of 1 matching changes"
          ],
          from: {Changes, :change_list},
          proof: {@timeline_test, "a long table name and service account are cut in the middle"}
        },
        %{
          id: :more_than_10000_matches,
          story: "more_than_10000_matches",
          words: [
            "CSV, JSON and NDJSON downloads stop at 10,000 rows. Narrow the filters to include everything.",
            "10,000+"
          ],
          from: {Filters, :results_feedback},
          proof:
            {@timeline_test,
             "Case 18: Warning truncation banner renders at counts >= 10,001 with '10,000+' approximation"}
        },
        %{
          id: :support_view,
          story: "support_view",
          words: ["Read-only support access", "closer@acme.example.com"],
          from: {SurfaceHeader, :scope_copy},
          proof: {@timeline_test, "a support-scoped Timeline says what the account can see"}
        }
      ],
      counts: [
        {"busy_shift", 50, @timeline_row},
        {"several_changes_one_transaction", 2, @timeline_row},
        {"more_than_10000_matches", 50, @timeline_row},
        {"support_view", 2, @timeline_row}
      ]
    },
    %{
      screen: "transactions",
      kinds: [
        normal: [:reply_and_close, :carrier_scan, :integer_user_id, :redacted_values],
        empty: [:no_row_level_changes],
        loading: {:cannot, "The transaction is read before the page is drawn."},
        error: [:transaction_unavailable],
        denied: {:cannot, "A mount that is not authorized redirects away."},
        missing: [:not_found],
        long: [:long_identifiers],
        scoped: [:support_view]
      ],
      states: [
        %{
          id: :reply_and_close,
          story: "reply_and_close",
          words: [
            "ticket_replied_and_closed",
            "closer@acme.example.com",
            "walk-acme-4521-close",
            "2 audit changes"
          ],
          from: {TransactionLive, :transaction_header},
          proof:
            {@transaction_test, "a reply that closes a ticket shows its action and both changes"}
        },
        %{
          id: :carrier_scan,
          story: "carrier_scan",
          words: ["Unknown", "in_transit", "1 audit change"],
          from: {TransactionLive, :transaction_header},
          proof:
            {@transaction_test, "a change with no actor or action shows an unknown actor only"}
        },
        %{
          id: :integer_user_id,
          story: "integer_user_id",
          words: ["user/8431905117"],
          from: {TransactionLive, :transaction_header},
          proof: {@transaction_test, "an integer user id is shown as it was recorded"}
        },
        %{
          id: :redacted_values,
          story: "redacted_values",
          words: ["[REDACTED]", "maya.chen@replydock.example", "req_4521_reply_and_close"],
          from: {TransactionLive, :field_comparison},
          proof: {@transaction_test, "a redacted field shows the marker in place of its value"}
        },
        %{
          id: :long_identifiers,
          story: "long_identifiers",
          words: [
            "customer_support_ticket_reply_translations",
            "locale=ja-JP, reply_id=260491"
          ],
          from: {TransactionLive, :change_list},
          proof: {@transaction_test, "a long table name and a two-part key are shown in full"}
        },
        %{
          id: :transaction_unavailable,
          story: "transaction_unavailable",
          words: [
            "Transaction details unavailable",
            "The transaction could not be loaded. Retry or return to Timeline."
          ],
          from: {TransactionLive, :load_error},
          proof:
            {@transaction_test,
             "renders a recoverable unavailable state when transaction reads fail"}
        },
        %{
          id: :not_found,
          story: "not_found",
          words: ["Transaction not found", "No transaction is available at this ID."],
          from: {TransactionLive, :transaction_not_found},
          proof:
            {@transaction_test,
             "Case 1: renders explicit not-found state for missing transaction ID"}
        },
        %{
          id: :deletion_recorded,
          story: "deletion_recorded",
          words: ["Deletion recorded", "Any earlier values of this record are in Row history."],
          from: {TransactionLive, :no_fields_message},
          proof:
            {@transaction_test,
             "a captured delete says the deletion was recorded, not that capture failed"}
        },
        %{
          id: :no_captured_field_changed,
          story: "no_captured_field_changed",
          words: ["No captured field changed", "The update was recorded."],
          from: {TransactionLive, :no_fields_message},
          proof:
            {@transaction_test,
             "a captured update that changed nothing says no captured field changed"}
        },
        %{
          id: :no_row_level_changes,
          story: "no_row_level_changes",
          words: [
            "No row-level changes captured",
            "Check audit readiness for this table, then return to Timeline."
          ],
          from: {TransactionLive, :page},
          proof:
            {@transaction_test,
             "Case 3: renders no-row-change state when bundle.changes is empty"}
        },
        %{
          id: :filters_not_restored,
          story: "filters_not_restored",
          words: ["Some Timeline filters could not be restored."],
          from: {TransactionLive, :page},
          proof:
            {@transaction_test,
             "lost retained context is disclosed on a loaded transaction but direct defaults remain quiet"}
        },
        %{
          id: :support_view,
          story: "support_view",
          words: ["Read-only support access"],
          from: {SurfaceHeader, :scope_copy},
          proof: {@timeline_test, "a support-scoped Transaction says the account only reads"}
        }
      ],
      counts: [
        {"reply_and_close", 2, @change_row},
        {"integer_user_id", 2, @change_row},
        {"redacted_values", 2, @change_row},
        {"filters_not_restored", 2, @change_row},
        {"support_view", 2, @change_row}
      ]
    },
    %{
      screen: "transactions/row_history",
      kinds: [
        normal: [:record_history],
        empty: {:screen, "row_history", :no_history},
        loading: {:cannot, "The row history is read before the drawer is drawn."},
        error: [:history_unavailable],
        denied: {:cannot, "A mount that is not authorized redirects away."},
        missing: {:screen, "row_history", :deleted_at_that_time},
        long: {:screen, "row_history", :long_record_id},
        scoped: {:screen, "row_history", :support_view}
      ],
      states: [
        %{
          id: :record_history,
          story: "record_history",
          words: ["View snapshot at", "Row timeline"],
          from: {RowHistoryView, :drawer},
          proof: {@transaction_test, "row history opens over its transaction"}
        },
        %{
          id: :history_unavailable,
          story: "history_unavailable",
          words: [
            "Row history is unavailable. Retry row history or return to the transaction.",
            "Retry row history"
          ],
          from: {RowHistoryComponent, :unavailable_message},
          proof: {@transaction_test, "a failed row history read under a transaction offers retry"}
        }
      ],
      counts: [
        {"record_history", 2, @change_row},
        {"history_unavailable", 2, @change_row}
      ]
    },
    %{
      screen: "row_history",
      kinds: [
        normal: [:record_history],
        empty: [:no_history],
        loading: {:cannot, "The row history is read before the drawer is drawn."},
        error: [:history_unavailable, :invalid_time, :table_not_set_up, :key_cannot_be_read],
        denied: {:cannot, "A mount that is not authorized redirects away."},
        missing: [:deleted_at_that_time, :not_yet_created],
        long: [:long_record_id],
        scoped: [:support_view, :nothing_in_scope, :nothing_in_scope_yet]
      ],
      states: [
        %{
          id: :record_history,
          story: "record_history",
          words: ["Row history: ticket_replies", "Thanks — we're closing this out.", "[REDACTED]"],
          from: {RowHistoryView, :drawer},
          proof: {@row_history_test, "a reply's row history shows its snapshot and timeline"}
        },
        %{
          id: :no_history,
          story: "no_history",
          words: ["No changes are recorded for this record."],
          from: {RowHistoryView, :snapshot_result},
          proof: {@row_history_test, "a record with no history says that none is recorded"}
        },
        %{
          id: :deleted_at_that_time,
          story: "deleted_at_that_time",
          words: [
            "This row snapshot was deleted at the selected time.",
            "Choose an earlier point in row history."
          ],
          from: {RowHistoryView, :snapshot_result},
          proof:
            {@row_history_test, "deleted snapshot state names the row snapshot and next action"}
        },
        %{
          id: :not_yet_created,
          story: "not_yet_created",
          words: [
            "This row snapshot did not exist at the selected time.",
            "Choose a later point in row history."
          ],
          from: {RowHistoryView, :snapshot_result},
          proof:
            {@row_history_test,
             "snapshot before audit horizon names the row snapshot and next action"}
        },
        %{
          id: :invalid_time,
          story: "invalid_time",
          words: ["This snapshot time is invalid."],
          from: {RowHistoryView, :snapshot_section},
          proof:
            {@row_history_test,
             "invalid explicit snapshot time is visible and never queries a substituted latest snapshot"}
        },
        %{
          id: :history_unavailable,
          story: "history_unavailable",
          words: [
            "Row history is unavailable. Retry row history or return to Timeline.",
            "Retry row history"
          ],
          from: {RowHistoryComponent, :unavailable_message},
          proof:
            {@transaction_test,
             "direct row-history connection failure offers retry and a safe Timeline return"}
        },
        %{
          id: :table_not_set_up,
          story: "table_not_set_up",
          words: [
            "Row history isn’t set up for",
            "Ask your developers to add it to the operator surface’s schemas option."
          ],
          from: {RowHistoryComponent, :update},
          proof: {@row_history_test, "unmapped table renders mapped-schema error without raising"}
        },
        %{
          id: :key_cannot_be_read,
          story: "key_cannot_be_read",
          words: [
            "Row history could not be loaded for this key:",
            "got a single value; pass a map or keyword list with every key field"
          ],
          from: {RowHistoryComponent, :update},
          proof: {@row_history_test, "a key with two parts cannot be read by one value"}
        },
        %{
          id: :long_record_id,
          story: "long_record_id",
          words: ["/ enterprise-apa"],
          from: {RowHistoryLive, :row_history_detail_title},
          proof:
            {@row_history_test,
             "a long record id is shortened in the title and kept whole for copying"}
        },
        %{
          id: :filters_not_restored,
          story: "filters_not_restored",
          words: [
            "Some Timeline filters could not be restored. Return to Timeline to choose filters before continuing."
          ],
          from: {RowHistoryView, :drawer},
          proof:
            {@row_history_test, "invalid timeline filters discard the entire retained context"}
        },
        %{
          id: :support_view,
          story: "support_view",
          words: ["Read-only support access", "Row timeline"],
          from: {SurfaceHeader, :scope_copy},
          proof: {@row_history_test, "a support-scoped row history says the account only reads"}
        },
        %{
          id: :nothing_in_scope,
          story: "nothing_in_scope",
          words: ["No changes for this record are available in your current scope."],
          from: {RowHistoryView, :snapshot_result},
          proof:
            {@row_history_test,
             "a scoped reader sees the same words for a hidden history and no history"}
        },
        %{
          id: :nothing_in_scope_yet,
          story: "nothing_in_scope_yet",
          words: ["No changes up to the selected time are available in your current scope."],
          from: {RowHistoryView, :snapshot_result},
          proof:
            {@row_history_test,
             "a scoped reader who picks a time before their first change is not told it did not exist"}
        }
      ],
      counts: []
    },
    %{
      screen: "actor_history",
      kinds: [
        normal: [:activity],
        empty: [:never_active, :quiet_window, :quiet_30_days],
        loading: {:cannot, "The activity is read before the page is drawn."},
        error: [:activity_unavailable],
        denied: {:cannot, "A mount that is not authorized redirects away."},
        missing: [:invalid_reference],
        long: [:long_actor_id, :older_pages],
        scoped: [:support_view]
      ],
      states: [
        %{
          id: :activity,
          story: "activity",
          words: [
            "UPDATE tickets + 1 table - 1 change",
            "INSERT ticket_replies",
            "All visible activity"
          ],
          from: {ActorLive, :actor_activity},
          proof: {@actor_test, "one person's transactions list what each one changed"}
        },
        %{
          id: :older_pages,
          story: "older_pages",
          words: ["50 transactions", "Showing 50 matching changes"],
          from: {ActorLive, :actor_activity},
          proof:
            {@actor_test,
             "Case 5: next-page loads the older page on canonical options with no deprecation warning"}
        },
        %{
          id: :never_active,
          story: "never_active",
          words: ["No transactions or actions are linked to this actor yet."],
          from: {ActorLive, :actor_activity},
          proof:
            {@actor_test,
             "Case 2: Renders distinct empty state if actor has NEVER recorded an event"}
        },
        %{
          id: :quiet_window,
          story: "quiet_window",
          words: [
            "No actor activity in this window",
            "This actor was last active",
            "Widen to 30 days"
          ],
          from: {ActorLive, :actor_activity},
          proof:
            {@actor_test,
             "Case 3: Renders window empty state if actor has events but none in window"}
        },
        %{
          id: :quiet_30_days,
          story: "quiet_30_days",
          words: ["Open Timeline to look further back."],
          from: {ActorLive, :actor_activity},
          proof: {@actor_test, "an empty 30-day window does not offer a wider window"}
        },
        %{
          id: :invalid_reference,
          story: "invalid_reference",
          words: [
            "Invalid actor reference",
            "This actor kind and id could not be parsed as a Threadline actor reference."
          ],
          from: {ActorLive, :not_found_state},
          proof: {@actor_test, "Case 1: renders invalid actor reference with next action"}
        },
        %{
          id: :activity_unavailable,
          story: "activity_unavailable",
          words: [
            "Actor activity unavailable",
            "Threadline couldn’t load this actor’s activity. Try again."
          ],
          from: {ActorLive, :unavailable_state},
          proof:
            {@actor_test,
             "a failed read on open shows the unavailable state and Retry reads again"}
        },
        %{
          id: :long_actor_id,
          story: "long_actor_id",
          words: [
            "service_account actor",
            "UPDATE customer_support_ticket_reply_translations - 1 change"
          ],
          from: {ActorLive, :actor_header},
          proof:
            {@actor_test,
             "a long service account id is cut in the middle and kept whole for copying"}
        },
        %{
          id: :support_view,
          story: "support_view",
          words: ["Read-only support access", "Scoped activity", "Changes unavailable"],
          from: {SurfaceHeader, :scope_copy},
          proof:
            {@actor_test, "a support-scoped account sees scoped activity without change labels"}
        }
      ],
      counts: [
        {"activity", 3, @actor_row},
        {"older_pages", 50, @actor_row},
        {"long_actor_id", 1, @actor_row},
        {"support_view", 3, @actor_row}
      ]
    },
    %{
      screen: "exports",
      kinds: [
        normal: [
          :ready_to_download,
          :preparing_and_failed,
          :from_timeline,
          :from_results,
          :queued,
          :details_ready,
          :details_preparing
        ],
        empty: [:no_exports_yet],
        loading: {:cannot, "The jobs are read before the page is drawn."},
        error: [
          :history_cant_load,
          :signed_in_user_unknown,
          :from_timeline_invalid_filters,
          :could_not_queue,
          :details_failed,
          :file_unavailable,
          :details_file_unavailable,
          :expired,
          :from_results_invalid_filters
        ],
        denied: [:no_access],
        missing: [:export_unavailable],
        long: [:long_ids_and_filters],
        scoped: [:support_view]
      ],
      states: [
        %{
          id: :ready_to_download,
          story: "ready_to_download",
          words: [
            "Ready to download",
            "Download export"
          ],
          from: {ExportComponents, :job_history},
          proof:
            {@export_test, "ready history keeps its download without a repeated global summary"}
        },
        %{
          id: :preparing_and_failed,
          story: "preparing_and_failed",
          words: [
            "Preparing",
            "Processing",
            "Needs attention"
          ],
          from: {ExportComponents, :job_history},
          proof:
            {@export_test,
             "groups readiness without repeating row recovery guidance in a global summary"}
        },
        %{
          id: :file_unavailable,
          story: "file_unavailable",
          words: [
            "Unavailable",
            "File unavailable"
          ],
          from: {ExportComponents, :job_history},
          proof:
            {@export_test,
             "completed export without a file stays unavailable without a global summary"}
        },
        %{
          id: :expired,
          story: "expired",
          words: ["Unavailable", "Export expired"],
          from: {ExportComponents, :job_history},
          proof: {@export_test, "hides the download action for expired completed exports"}
        },
        %{
          id: :no_exports_yet,
          story: "no_exports_yet",
          words: [
            "No export jobs",
            "Start an export from Timeline to see its status here."
          ],
          from: {ExportComponents, :history_empty},
          proof: {@export_test, "empty history shows its guidance without a second job summary"}
        },
        %{
          id: :history_cant_load,
          story: "history_cant_load",
          words: [
            "Export history could not be loaded",
            "Refresh export history"
          ],
          from: {ExportComponents, :history_error},
          proof: {@export_test, "a failed actor-owned history read is not presented as empty"}
        },
        %{
          id: :signed_in_user_unknown,
          story: "signed_in_user_unknown",
          words: [
            "Threadline can’t tell who you are",
            "Ask your developers to identify signed-in users."
          ],
          from: {ExportComponents, :history_error},
          proof: {@export_test, "actorless mounts hide and reject Timeline context queue actions"}
        },
        %{
          id: :from_timeline,
          story: "from_timeline",
          words: [
            "Timeline handoff",
            "Queue Timeline export"
          ],
          from: {ExportStatusLive, :timeline_context},
          proof:
            {@export_test,
             "renders carried Timeline export context with canonical allowed filters"}
        },
        %{
          id: :from_timeline_invalid_filters,
          story: "from_timeline_invalid_filters",
          words: [
            "Timeline export context could not be applied",
            "Fix the Timeline filters, then carry them to Exports again."
          ],
          from: {ExportStatusLive, :timeline_filter_context},
          proof:
            {@export_test, "invalid carried Timeline context is visible and cannot queue a job"}
        },
        %{
          id: :from_results,
          story: "from_results",
          words: [
            "From Results",
            "View these results"
          ],
          from: {ExportStatusLive, :evidence_export_context},
          proof:
            {@export_test,
             "renders carried Evidence export context separately from Timeline exports"}
        },
        %{
          id: :from_results_invalid_filters,
          story: "from_results_invalid_filters",
          words: [
            "Results filters couldn’t be applied.",
            "Go to Results and open Exports from there again.",
            "Unsupported results subject: \"not_supported\""
          ],
          from: {ExportStatusLive, :evidence_export_context},
          proof: {@export_test, "rejects invalid Evidence context without creating ExportJobs"}
        },
        %{
          id: :queued,
          story: "queued",
          words: [
            "Export queued. You can follow its status here.",
            "Queued"
          ],
          from: {ExportStatusLive, :handle_event},
          proof:
            {@export_test, "a queued Timeline export lands on the history with what happened"}
        },
        %{
          id: :could_not_queue,
          story: "could_not_queue",
          words: [
            "Export could not be queued. Check the export status, then try again from Timeline.",
            "Needs attention"
          ],
          from: {ExportStatusLive, :background_export_error_message},
          proof: {@export_test, "an export that cannot be queued says so and is listed as failed"}
        },
        %{
          id: :details_ready,
          story: "details_ready",
          words: [
            "Export details",
            "Expires",
            "Download export"
          ],
          from: {ExportComponents, :job_detail},
          proof:
            {@export_test, "ready history keeps its download without a repeated global summary"}
        },
        %{
          id: :details_preparing,
          story: "details_preparing",
          words: [
            "Export details",
            "Processing"
          ],
          from: {ExportComponents, :job_detail},
          proof: {@export_test, "the details of an export still being prepared offer no download"}
        },
        %{
          id: :details_failed,
          story: "details_failed",
          words: [
            "Export details",
            "Export failed.",
            "Return to Timeline to try again with the same filters."
          ],
          from: {ExportComponents, :job_detail},
          proof: {@export_test, "shows safe failure copy for failed jobs"}
        },
        %{
          id: :details_file_unavailable,
          story: "details_file_unavailable",
          words: [
            "Export details",
            "File unavailable"
          ],
          from: {ExportComponents, :job_detail},
          proof: {@export_test, "the details of a finished export without its file say so"}
        },
        %{
          id: :export_unavailable,
          story: "export_unavailable",
          words: [
            "Export unavailable",
            "Choose another export from the list."
          ],
          from: {ExportComponents, :job_unavailable},
          proof:
            {@export_test, "ready history keeps its download without a repeated global summary"}
        },
        %{
          id: :no_access,
          story: "no_access",
          words: [
            "Export access needed",
            "You don’t have access to exports. Ask your developers to give your account export access."
          ],
          from: {Unsupported, :export_denied_descriptor},
          proof: {@export_test, "denied exports show only the Export capability fallback"}
        },
        %{
          id: :support_view,
          story: "read_only_support_view",
          words: [
            "Export job history isn’t available for this scoped view."
          ],
          from: {ExportComponents, :scoped_history_unavailable},
          proof: {@export_test, "a support-scoped account is told why Exports has no history"}
        },
        %{
          id: :long_ids_and_filters,
          story: "long_ids_and_filters",
          words: [
            "Request or job ID",
            "The first retur...om the carrier."
          ],
          from: {ExportComponents, :job_history},
          proof:
            {@export_test,
             "a long correlation id is cut in the middle and kept whole for copying"}
        }
      ],
      counts: []
    },
    %{
      screen: "retention",
      kinds: [
        normal: [
          :latest_finished,
          :queued,
          :running,
          :already_running,
          :saved_results,
          :automatic_cleanup_off
        ],
        empty: [:no_cleanups],
        loading: [:loading],
        error: [:history_cant_load, :with_failure, :saved_results_cant_load, :not_running],
        denied: [:not_turned_on],
        missing: {:cannot, "Audit cleanup is a log. It addresses no record."},
        long: [:long_ids],
        scoped:
          {:cannot,
           "Audit cleanup has its own permission and no row scope: it shows every cleanup."}
      ],
      states: [
        %{
          id: :latest_finished,
          story: "ordinary",
          words: ["Recent cleanups", "Completed"],
          from: {RetentionComponents, :run_history},
          proof: {@retention_test, "shows cleanup outcomes without a duplicate summary"}
        },
        %{
          id: :with_failure,
          story: "many",
          words: ["4200 before it stopped", "Run cleanup again", "continues from here"],
          from: {RetentionComponents, :failure_follow_up},
          proof:
            {@retention_test,
             "a failed latest cleanup says what happens next and offers to start one"}
        },
        %{
          id: :queued,
          story: "partial",
          words: ["Not started"],
          from: {RetentionComponents, :count_label},
          proof:
            {@retention_test,
             "Phase252 active and failed checkpoint counts are not final outcomes"}
        },
        %{
          id: :running,
          story: "running",
          words: ["recorded so far"],
          from: {RetentionComponents, :count_label},
          proof:
            {@retention_test,
             "Phase252 active and failed checkpoint counts are not final outcomes"}
        },
        %{
          id: :already_running,
          story: "already_running",
          words: ["A cleanup is already running, so no new one was started."],
          from: {RetentionHistoryLive, :accepted_message},
          proof:
            {@retention_test,
             "confirming while a cleanup is already running says no new one was started"}
        },
        %{
          id: :saved_results,
          story: "saved_results",
          words: ["Cleanup results", "separate from the cleanup log.", "View result"],
          from: {RetentionComponents, :evidence_section},
          proof:
            {@retention_test, "lists the latest saved results first and links to the full list"}
        },
        %{
          id: :saved_results_cant_load,
          story: "saved_results_cant_load",
          words: ["Cleanup results could not be loaded", "Refresh to try again."],
          from: {RetentionComponents, :evidence_section},
          proof:
            {@retention_test, "a failed read of saved results says so and keeps the cleanup log"}
        },
        %{
          id: :automatic_cleanup_off,
          story: "cleanup_off",
          words: [
            "Audit history keeps growing until you turn cleanup on in your app configuration."
          ],
          from: {RetentionComponents, :retention_page},
          proof: {@retention_test, "a hero says so when cleanup is turned off"}
        },
        %{
          id: :not_running,
          story: "not_running",
          words: ["until your app starts the cleanup job"],
          from: {RetentionComponents, :retention_page},
          proof:
            {@retention_test,
             "a hero says so, and deletion is hidden, when the cleanup job is not running"}
        },
        %{
          id: :no_cleanups,
          story: "empty",
          words: [
            "No cleanups recorded",
            "Scheduled and manually started cleanups will appear here."
          ],
          from: {RetentionComponents, :cleanups_section},
          proof: {@retention_test, "shows empty state when no runs exist"}
        },
        %{
          id: :loading,
          story: "loading",
          words: ["Loading cleanup history…"],
          from: {RetentionComponents, :cleanups_section},
          proof: {@retention_test, "the history says it is loading until the cleanups are read"}
        },
        %{
          id: :history_cant_load,
          story: "error",
          words: [
            "Cleanup history could not be loaded",
            "Refresh to try again.",
            "Refresh cleanup history"
          ],
          from: {RetentionComponents, :cleanups_section},
          proof:
            {@retention_test,
             "a failed history read stays distinct from empty and offers refresh"}
        },
        %{
          id: :not_turned_on,
          story: "denied",
          words: ["Audit cleanup isn’t turned on", "Your app hasn’t enabled Audit cleanup"],
          from: {Unsupported, :descriptor},
          proof: {@retention_test, "renders unsupported state when policy access is disabled"}
        },
        %{
          id: :long_ids,
          story: "long_text",
          words: [
            "service_account/req_4521_carrier_return_label_regenerate_fr_CA_c786935f20e84a2d8cf5bd62be498113",
            "2147483647"
          ],
          from: {RetentionComponents, :started_by_label},
          proof: {@retention_test, "the largest count and a long account ID show in full"}
        }
      ]
    },
    %{
      screen: "retention/start_cleanup",
      kinds: [
        normal: [:records_to_delete, :confirm, :waiting_for_cleanup],
        empty: [:nothing_to_delete],
        loading: [:estimating],
        error: [:estimate_failed, :name_did_not_match, :start_refused, :start_unconfirmed],
        denied: {:screen, "retention", :not_turned_on},
        missing: {:cannot, "Start a cleanup addresses no record."},
        long: {:cannot, "The screen shows one estimated count and fixed copy; nothing grows."},
        scoped: {:cannot, "A cleanup covers every tenant; there is no row scope."}
      ],
      states: [
        %{
          id: :records_to_delete,
          story: "records_to_delete",
          words: ["Estimated audit changes to delete:", "Start the cleanup"],
          from: {RetentionComponents, :retention_preview},
          proof:
            {@retention_test, "the start screen shows the count and offers to start the cleanup"}
        },
        %{
          id: :waiting_for_cleanup,
          story: "cleanup_active",
          words: [
            "A cleanup is already queued or running, so wait for it to finish before you start another.",
            "Start the cleanup"
          ],
          from: {RetentionComponents, :start_cleanup_page},
          proof:
            {@retention_test,
             "the start screen says why it can't start while a cleanup is queued or running"}
        },
        %{
          id: :confirm,
          story: "confirm",
          words: [
            "Permanently delete old audit history?",
            "This action cannot be undone.",
            "Keep audit data"
          ],
          from: {RetentionComponents, :prune_modal},
          proof:
            {@retention_test,
             "locks destructive flow labels, consequence copy, and modal focus affordances"}
        },
        %{
          id: :nothing_to_delete,
          story: "zero",
          words: ["Nothing to delete"],
          from: {RetentionComponents, :retention_preview},
          proof:
            {@retention_test,
             "Phase252 disabled cleanup is not presented as zero eligible transactions"}
        },
        %{
          id: :estimating,
          story: "loading",
          words: ["Estimating deletions…"],
          from: {RetentionComponents, :retention_preview},
          proof:
            {@retention_test, "the start screen says it is estimating before the count arrives"}
        },
        %{
          id: :estimate_failed,
          story: "estimate_failed",
          words: ["The deletion estimate isn’t available.", "Estimate deletions"],
          from: {RetentionComponents, :retention_preview},
          proof:
            {@retention_test,
             "Phase252 failed count reveals neither partial result nor database detail"}
        },
        %{
          id: :name_did_not_match,
          story: "name_did_not_match",
          words: ["The policy name did not match. Check the exact name and try again."],
          from: {RetentionHistoryLive, :handle_event},
          proof:
            {@retention_test,
             "a forged confirmation token stays in the dialog with corrective feedback"}
        },
        %{
          id: :start_refused,
          story: "start_refused",
          words: [
            "The cleanup didn’t start because your request couldn’t be recorded.",
            "Estimate deletions"
          ],
          from: {RetentionHistoryLive, :handle_event},
          proof:
            {@retention_test,
             "audit persistence failure prevents the prune and returns safe feedback"}
        },
        %{
          id: :start_unconfirmed,
          story: "start_unconfirmed",
          words: [
            "The cleanup request couldn’t be confirmed. It may still be queued. Refresh the history before you start another.",
            "Estimate deletions"
          ],
          from: {RetentionHistoryLive, :handle_event},
          proof:
            {@retention_test,
             "Phase252 acceptance timeout stays uncertain because the original worker may accept later"}
        }
      ]
    },
    %{
      screen: "coverage",
      kinds: [
        normal: [
          :all_recorded,
          :with_warning,
          :not_recorded,
          :no_primary_key,
          :partitioned_not_recorded,
          :partition_needs_fix,
          :capture_off,
          :recorded_twice,
          :key_changed,
          :shared_capture,
          :fix_by_hand
        ],
        empty: [:no_tables],
        loading: {:cannot, "The check runs before the page is drawn. A recheck keeps the rows."},
        error: [:couldnt_check, :earlier_results],
        denied: [:not_enabled],
        missing: [:schema_not_found],
        long: [:long_names],
        scoped: {:cannot, "Coverage has its own permission and no row scope."}
      ],
      states: [
        %{
          id: :all_recorded,
          story: "all_recorded",
          words: ["Ready", "Changes are listed under each partition."],
          from: {CoverageComponents, :coverage_verdict},
          proof: {@coverage_test, "a partitioned table points at its partitions, which link"}
        },
        %{
          id: :with_warning,
          story: "with_warning",
          words: ["1 table has a warning. It does not block Ready.", "Optional fix for"],
          from: {CoverageComponents, :next_step},
          proof: {@coverage_test, "stays Covered, shows why, and leaves the schema Ready"}
        },
        %{
          id: :not_recorded,
          story: "not_recorded",
          words: ["No capture, so changes aren't recorded."],
          from: {CoverageRows, :not_covered_row},
          proof: {@fix_loop_test, "the copied command adds capture"}
        },
        %{
          id: :no_primary_key,
          story: "no_primary_key",
          words: [
            "No capture, and no primary key to identify rows.",
            "First add a primary key, or name a unique index as primary_key:"
          ],
          from: {CoverageRows, :not_covered_row},
          proof: {@fix_loop_test, "with no primary key, asks for one first"}
        },
        %{
          id: :partitioned_not_recorded,
          story: "partitioned_not_recorded",
          words: [
            "Partitions below have their own capture,",
            "so adding it here alone would record their changes twice."
          ],
          from: {CoverageRows, :not_covered_row},
          proof:
            {@fix_loop_test, "above partitions with their own capture, both parts are copied"}
        },
        %{
          id: :partition_needs_fix,
          story: "partition_needs_fix",
          words: ["Fix partition"],
          from: {CoverageRows, :pointer},
          proof:
            {@coverage_test,
             "a fault on a partition below names the partition and offers nothing"}
        },
        %{
          id: :capture_off,
          story: "capture_off",
          words: [
            "Capture is switched off, so changes aren't recorded.",
            "Changes made while it was off are not in history."
          ],
          from: {CoverageRows, :needs_fix_row},
          proof:
            {@fix_loop_test,
             "the copied ENABLE statement, then Check again, gives Covered and Ready"}
        },
        %{
          id: :recorded_twice,
          story: "recorded_twice",
          words: ["2 capture triggers record every change more than once.", "Migration code"],
          from: {CoverageRows, :fix_block},
          proof: {@fix_loop_test, "with the canonical trigger present, only the DROP is copied"}
        },
        %{
          id: :key_changed,
          story: "key_changed",
          words: ["as the key, but the table's key is"],
          from: {CoverageRows, :needs_fix_row},
          proof: {@fix_loop_test, "a changed primary key"}
        },
        %{
          id: :shared_capture,
          story: "shared_capture",
          words: ["Shares a capture function with", "so one can apply the other's field rules."],
          from: {CoverageRows, :needs_fix_row},
          proof: {@fix_loop_test, "one command lists every affected table"}
        },
        %{
          id: :fix_by_hand,
          story: "fix_by_hand",
          words: ["Fix this by hand:", "differs from the trigger Threadline creates."],
          from: {CoverageRows, :needs_fix_row},
          proof: {@coverage_test, "an edited trigger is fixed by hand, with nothing to copy"}
        },
        %{
          id: :long_names,
          story: "long_names",
          words: [
            "outbound_carrier_return_label_delivery_attempt_history",
            "customer_satisfaction_survey_response_attachment_archive_2019",
            "No command is shown because this name isn't safe to paste into a shell."
          ],
          from: {CoverageRows, :not_covered_row},
          proof:
            {@coverage_test,
             "long table names are listed whole, and an unsafe one gets no command"}
        },
        %{
          id: :couldnt_check,
          story: "couldnt_check",
          words: [
            "Couldn't check public",
            "There is no result for this schema. Select Check again to try again."
          ],
          from: {CoverageComponents, :coverage_alert},
          proof:
            {@coverage_test, "a first failed inspection reads Couldn't check and shows no result"}
        },
        %{
          id: :earlier_results,
          story: "earlier_results",
          words: ["Showing results from", "Select Check again to try again."],
          from: {CoverageComponents, :coverage_alert},
          proof:
            {@coverage_test,
             "a failed refresh keeps the same schema's rows, dated, and drops Ready"}
        },
        %{
          id: :no_tables,
          story: "no_tables",
          words: ["has no tables to check. Choose another schema.", "No tables found"],
          from: {CoverageComponents, :coverage_verdict},
          proof:
            {@coverage_test,
             "successful empty selected schema keeps its explicit inspection limits"}
        },
        %{
          id: :schema_not_found,
          story: "schema_not_found",
          words: ["was not found.", "Use public schema"],
          from: {CoveragePage, :invalid_schema},
          proof:
            {@coverage_test,
             "?schema=Public is not found when only public exists (no case folding)"}
        },
        %{
          id: :not_enabled,
          story: "not_enabled",
          words: ["Coverage isn’t turned on", "Your app hasn’t enabled Coverage."],
          from: {Unsupported, :descriptor},
          proof: {@coverage_test, "renders unsupported state if coverage is disabled"}
        }
      ]
    },
    %{
      screen: "evidence",
      kinds: [
        normal: [
          :cleanup_completed,
          :still_running,
          :saved_results,
          :history,
          :failed_cleanup,
          :every_kind,
          :failed_export,
          :unsupported_result
        ],
        empty: [:none_yet],
        loading: {:cannot, "The results are read before the page is drawn."},
        error: [:could_not_load, :invalid_link],
        denied: [:not_enabled],
        missing: [:not_found],
        long: [:long_reference],
        scoped: {:cannot, "Results have their own permission and no row scope."}
      ],
      states: [
        %{
          id: :cleanup_completed,
          story: "cleanup_completed",
          words: ["Cleanup results", "Completed", "Recorded by"],
          from: {EvidenceLive, :saved_evidence},
          proof: {@evidence_test, "a finished cleanup run shows its status and who recorded it"}
        },
        %{
          id: :still_running,
          story: "still_running",
          words: ["Cleanup results", "Running"],
          from: {EvidenceLive, :saved_evidence},
          proof: {@evidence_test, "a cleanup run still going reads Running"}
        },
        %{
          id: :saved_results,
          story: "saved_results",
          words: ["See only Audit cleanup", "Open Audit cleanup"],
          from: {EvidenceLive, :evidence_results},
          proof: {@evidence_test, "saved cleanup results link to the cleanups that made them"}
        },
        %{
          id: :history,
          story: "history",
          words: ["All cleanup results", "Back to latest results"],
          from: {EvidenceLive, :evidence_navigation},
          proof:
            {@evidence_test,
             "history drill-down stays on the mounted route and renders append-only history"}
        },
        %{
          id: :failed_cleanup,
          story: "failed_cleanup",
          words: ["Failed", "walk-retention-globex-monthly"],
          from: {EvidenceLive, :saved_evidence},
          proof: {@evidence_test, "a failed cleanup run keeps its saved result"}
        },
        %{
          id: :none_yet,
          story: "none_yet",
          words: ["No results yet", "Saved results will appear here when your app records them."],
          from: {EvidenceLive, :evidence_results},
          proof: {@evidence_test, "an app with no saved result says where they will appear"}
        },
        %{
          id: :could_not_load,
          story: "could_not_load",
          words: ["Results unavailable", "Threadline couldn’t load the saved results. Try again."],
          from: {EvidenceLive, :read_failure},
          proof: {@evidence_test, "retries a failed read without implying no match"}
        },
        %{
          id: :invalid_link,
          story: "invalid_link",
          words: ["Link not recognized", "This link doesn’t point to a saved result."],
          from: {EvidenceLive, :not_found},
          proof: {@evidence_test, "an invalid link says the link is not recognized"}
        },
        %{
          id: :not_enabled,
          story: "not_enabled",
          words: ["Results aren’t turned on", "Your app hasn’t enabled Results."],
          from: {Unsupported, :descriptor},
          proof: {@evidence_test, "renders unsupported state when evidence access is disabled"}
        },
        %{
          id: :not_found,
          story: "not_found",
          words: [
            "Cleanup result not found",
            "This result doesn’t exist or may have been removed."
          ],
          from: {EvidenceLive, :not_found},
          proof: {@evidence_test, "renders a not-found state for a selected subject reference"}
        },
        %{
          id: :long_reference,
          story: "long_reference",
          words: ["walk-retention-north-america-warehouse-north-america-warehouse-"],
          from: {EvidenceLive, :saved_evidence},
          proof: {@evidence_test, "a long cleanup job reference is shown whole"}
        },
        %{
          id: :every_kind,
          story: "every_kind",
          words: [
            "Export delivery",
            "Redaction rules",
            "Retention policy",
            "Audit cleanup",
            "Support access",
            "Audit coverage",
            "Open exports",
            "Check redaction",
            "Open Audit cleanup",
            "Check coverage",
            "Inferred",
            "Drift detected"
          ],
          from: {EvidenceLive, :evidence_results},
          proof:
            {@evidence_test, "the overview lists every kind of saved result with its next step"}
        },
        %{
          id: :failed_export,
          story: "failed_export",
          words: ["Failed export", "Open exports"],
          from: {EvidenceLive, :proof_label},
          proof:
            {@evidence_test,
             "renders a failed export result as presentation-only failure context"}
        },
        %{
          id: :unsupported_result,
          story: "unsupported_result",
          words: ["Unsupported", "Custom or unrecognized recorded metadata (values hidden)."],
          from: {EvidenceLive, :saved_evidence},
          proof:
            {@evidence_test, "an unsupported result says so and hides custom recorded details"}
        }
      ],
      counts: [
        {"history", 2, "article.tl-evidence__record"},
        {"every_kind", 6, "article.tl-evidence__record"}
      ]
    },
    %{
      screen: "redaction",
      kinds: [
        normal: [:policy_matches, :tables_not_configured, :missing_trigger, :partial_inspection],
        empty: [:no_policy],
        loading: {:cannot, "The policy is inspected before the page is drawn."},
        error: [:inspection_unavailable],
        denied: [:not_turned_on],
        missing: [:table_not_in_database, :schema_unavailable],
        long: [:long_names],
        scoped: {:cannot, "Redaction has its own permission and no row scope."}
      ],
      states: [
        %{
          id: :policy_matches,
          story: "policy_matches",
          words: ["Configured policy matches deployed trigger policy"],
          from: {PolicyRedactionLive, :redaction_policy_summary},
          proof:
            {@redaction_test, "deployed empty policy cannot invent selected-schema configuration"}
        },
        %{
          id: :tables_not_configured,
          story: "tables_not_configured",
          words: [
            "Configured policy matches deployed trigger policy",
            "2 deployed tables have no configured policy to compare."
          ],
          from: {PolicyRedactionLive, :redaction_policy_summary},
          proof:
            {@redaction_test,
             "a match still says how many deployed tables have no policy to compare"}
        },
        %{
          id: :missing_trigger,
          story: "missing_trigger",
          words: [
            "Redaction drift detected",
            "No deployed Threadline trigger found for configured table."
          ],
          from: {PolicyRedactionLive, :inspection_results},
          proof:
            {@redaction_test,
             "renders presenter-driven sections in locked order with safe detail copy"}
        },
        %{
          id: :partial_inspection,
          story: "partial_inspection",
          words: [
            "Deployed policy could not be inspected",
            "Could not inspect deployed trigger SQL."
          ],
          from: {PolicyRedactionLive, :redaction_policy_summary},
          proof:
            {@redaction_test, "one trigger that can't be read leaves the schema not inspected"}
        },
        %{
          id: :no_policy,
          story: "no_policy",
          words: [
            "No configured policy to compare",
            "No configured redaction policies were found for this inspection."
          ],
          from: {PolicyRedactionLive, :inspection_results},
          proof:
            {@redaction_test,
             "zero configured policy uses one honest summary and records successful time"}
        },
        %{
          id: :inspection_unavailable,
          story: "inspection_unavailable",
          words: [
            "Policy inspection unavailable",
            "Retry the inspection before treating policy as matched."
          ],
          from: {PolicyRedactionLive, :inspection_results},
          proof:
            {@redaction_test,
             "unexpected list validation and report errors never render diagnostics or successful time"}
        },
        %{
          id: :schema_unavailable,
          story: "schema_unavailable",
          words: ["Could not load redaction policy for", "Use public schema"],
          from: {PolicyRedactionLive, :render_invalid_schema},
          proof: {@redaction_test, "invalid schema param renders explicit schema error"}
        },
        %{
          id: :table_not_in_database,
          story: "table_not_in_database",
          words: [
            "This table isn’t in the database. Remove it from the redaction settings, or correct its name."
          ],
          from: {RedactionPresenter, :check_rerun_advice},
          proof:
            {@redaction_test,
             "a configured table the database doesn't have says how to fix the settings"}
        },
        %{
          id: :long_names,
          story: "long_names",
          words: [
            "customer_satisfaction_survey_response_attachment_archive_2019",
            "respondent_personal_email_address_at_time_of_survey_submission",
            "internal_escalation_notes_visible_only_to_support_supervisors"
          ],
          from: {PolicyRedactionLive, :inspection_results},
          proof: {@redaction_test, "long table and column names are shown whole"}
        },
        %{
          id: :not_turned_on,
          story: "not_turned_on",
          words: [
            "Audit field rules aren’t turned on",
            "Your app hasn’t enabled Audit field rules."
          ],
          from: {Unsupported, :descriptor},
          proof: {@redaction_test, "renders unsupported state when policy access is disabled"}
        }
      ]
    }
  ]

  describe "the screen states" do
    test "have no problem" do
      assert problems(@rows) == []
    end

    test "belong to operator screens, one row each" do
      screens = Enum.map(@rows, & &1.screen)
      folders = Map.values(StorybookCoverageManifest.screen_folders())

      assert screens == Enum.uniq(screens)
      assert screens -- folders == []
    end

    test "leave out no operator screen and no screen story" do
      folders = Map.values(StorybookCoverageManifest.screen_folders())

      assert screen_stories() != []
      assert missing(@rows, folders, screen_stories()) == []
    end

    # A state, its story and the kind that names it can be removed together and
    # every check above still passes. The count is held in another file, so a
    # screen cannot lose a state without that file changing too.
    test "are as many per screen as the manifest records" do
      assert Map.new(@rows, &{&1.screen, length(&1.states)}) ==
               StorybookCoverageManifest.screen_state_counts()
    end

    # The summaries on Coverage and Redaction print one total per kind of row.
    # A story must draw as many rows of each kind as it says there are.
    for {folder, summary, rows, stories} <- [
          {"coverage", ~r/Covered (\d+) Needs a fix (\d+) Not covered (\d+) Expected gaps (\d+)/,
           ~w(tr.tl-table__row--covered tr.tl-table__row--needs-fix
              tr.tl-table__row--uncovered tr.tl-table__row--expected), 13},
          {"redaction", ~r/Tables with drift (\d+) Could not inspect (\d+) Match policy (\d+)/,
           ~w(details.tl-policy__row--drift details.tl-policy__row--introspect
              details.tl-policy__row--match), 6}
        ] do
      test "every #{folder} summary counts the rows its story draws" do
        checked =
          for story <- io().stories.(unquote(folder)),
              {:ok, page} = render_page("screens/#{unquote(folder)}/#{story}"),
              text = page.html |> String.replace("<", " <") |> screen_text(),
              [_ | totals] <- [Regex.run(unquote(Macro.escape(summary)), text)] do
            drawn = Enum.map(unquote(rows), &match_count(page.html, &1))

            assert Enum.map(totals, &String.to_integer/1) == drawn, story
            story
          end

        # A changed summary must not leave this test with nothing to check.
        assert length(checked) == unquote(stories), inspect(checked)
      end
    end

    test "no Timeline story shows a window the mounted page cannot have" do
      for story <- io().stories.("timeline") do
        refute text("screens/timeline/#{story}") =~ "Last 24 hours (default)", story
      end
    end

    test "every Transaction story has the mounted page's title" do
      for story <- io().stories.("transactions") do
        {:ok, page} = render_page("screens/transactions/#{story}")

        assert [[_, title]] = Regex.scan(~r/<h1\b[^>]*>(.*?)<\/h1>/s, page.html), story
        assert plain_text(title) == "Transaction", story
      end
    end

    test "the Acme #4521 stories show one transaction" do
      fixture = Fixtures.seeded_acme_4521_close_transaction()

      for path <- ~w(screens/timeline/several_changes_one_transaction
                     screens/transactions/reply_and_close) do
        text = text(path)

        assert text =~ fixture.actor, path
        assert text =~ fixture.correlation, path
        assert text =~ Presentation.human_time(Manifest.last_tuesday()), path
      end

      assert fixture
             |> InvestigationPreview.timeline_changes()
             |> Enum.map(fn {_, change} -> change.transaction_id end)
             |> Enum.uniq() == [fixture.transaction_id]

      {:ok, page} = render_page("screens/transactions/reply_and_close")

      assert page.html =~ ~s(data-tl-copy="#{fixture.transaction_id}")

      [reply, _ticket] = fixture.changes
      closed_at = Presentation.human_time(Manifest.last_tuesday())

      for path <- ~w(screens/transactions/row_history/record_history
                     screens/row_history/record_history) do
        {:ok, drawer} = render_page(path)

        assert drawer.html =~ ~s(data-tl-copy="#{reply.table_pk["id"]}"), path
        assert screen_text(drawer.html) =~ closed_at, path
      end

      {:ok, behind} = render_page("screens/transactions/row_history/record_history")
      assert behind.html =~ ~s(data-tl-copy="#{fixture.transaction_id}")
      assert screen_text(behind.html) =~ fixture.actor

      {:ok, activity} = render_page("screens/actor_history/activity")
      assert activity.html =~ ~s(data-tl-copy="#{fixture.transaction_id}")
      assert activity.html =~ ~s(data-tl-copy="#{fixture.actor}")
      assert screen_text(activity.html) =~ closed_at
    end
  end

  describe "problems/2 reports" do
    @source ~S'''
    test "lists two tickets" do
      {:ok, view, html} = live(conn, "/audit/tickets")
      assert html =~ "Two tickets"
      assert has_element?(view, "p", "Showing 2 of 2")
      refute html =~ "Closed tickets"
      assert !(html =~ "Hidden tickets")
    end

    test "says there are none" do
      assert render(view) =~ "No tickets"
    end
    '''

    @busy %{
      id: :busy,
      story: "busy",
      words: ["Two tickets"],
      from: {TransactionLive, :load_error},
      proof: {"tickets_test.exs", "lists two tickets"}
    }

    @none %{
      id: :none,
      story: "none",
      words: ["No tickets"],
      from: {TransactionLive, :load_error},
      proof: {"tickets_test.exs", "says there are none"}
    }

    @row %{
      screen: "tickets",
      kinds: [
        normal: [:busy],
        empty: [:none],
        loading: {:cannot, "Read first."},
        error: {:area, "components/tickets", "failed"},
        denied: {:cannot, "Redirects."},
        missing: {:cannot, "A list."},
        long: [:busy],
        scoped: {:cannot, "No scope."}
      ],
      states: [@busy, @none],
      counts: [{"busy", 2, "li"}]
    }

    @busy_page ~s(<p>Two tickets</p><p>Showing 2 of 2</p><ul><li id="a"></li><li id="b"></li></ul>)

    defp made_up(changes \\ %{}) do
      pages =
        Map.merge(
          %{
            "screens/tickets/busy" => {:ok, %{html: @busy_page, ids: ["a", "b"]}},
            "screens/tickets/none" => {:ok, %{html: "<p>No tickets</p>", ids: []}}
          },
          Map.get(changes, :pages, %{})
        )

      %{
        stories: fn "tickets" -> Map.get(changes, :stories, ["busy", "none"]) end,
        page: &Map.get(pages, &1, :error),
        proof: fn
          "tickets_test.exs" -> {:ok, read_proof(Map.get(changes, :source, @source))}
          _ -> :error
        end,
        area: fn "components/tickets", state -> state == "failed" end
      }
    end

    defp with_busy(changes), do: %{@row | states: [Map.merge(@busy, Map.new(changes)), @none]}

    defp answering(kind, answer),
      do: %{@row | kinds: Keyword.put(@row.kinds, kind, answer)}

    test "nothing for a sound row" do
      assert problems([@row], made_up()) == []
    end

    test "a story that does not load" do
      assert problems([@row], made_up(%{pages: %{"screens/tickets/busy" => :error}})) ==
               [{:no_story, "tickets", :busy}]
    end

    test "words the story does not show" do
      source = String.replace(@source, ~s("Two tickets"), ~s("Three tickets"))

      assert problems([with_busy(words: ["Three tickets"])], made_up(%{source: source})) ==
               [{:words_absent, "tickets", :busy, "Three tickets"}]
    end

    test "a state with no words" do
      assert problems([with_busy(words: [])], made_up()) == [{:no_words, "tickets", :busy}]
    end

    test "a function the library does not define" do
      for from <- [{TransactionLive, :nowhere}, {Fixtures, :sample}] do
        assert problems([with_busy(from: from)], made_up()) ==
                 [{:unknown_from, "tickets", :busy, from}]
      end
    end

    test "a test that does not exist" do
      assert problems([with_busy(proof: {"tickets_test.exs", "lists tickets"})], made_up()) ==
               [{:unknown_test, "tickets", :busy, "lists tickets"}]

      assert problems([with_busy(proof: {"gone_test.exs", "lists two tickets"})], made_up()) ==
               [{:no_proof_file, "tickets", :busy, "gone_test.exs"}]
    end

    test "a test file that mounts no screen" do
      source = String.replace(@source, "live(conn", "render_component(conn")

      assert problems([@row], made_up(%{source: source})) |> Enum.sort() == [
               {:proof_not_mounted, "tickets", :busy, "tickets_test.exs"},
               {:proof_not_mounted, "tickets", :none, "tickets_test.exs"}
             ]
    end

    test "words the test only refutes, negates or leaves out" do
      for word <- ["Closed tickets", "Hidden tickets", "Open tickets"] do
        html = @busy_page <> "<p>#{word}</p>"
        io = made_up(%{pages: %{"screens/tickets/busy" => {:ok, %{html: html, ids: []}}}})

        assert problems([with_busy(words: [word])], io) ==
                 [{:unproven_word, "tickets", :busy, word}]
      end
    end

    test "two states with the same words" do
      source = String.replace(@source, ~s("No tickets"), ~s("Two tickets"))
      pages = %{"screens/tickets/none" => {:ok, %{html: "<p>Two tickets</p>", ids: []}}}
      row = %{@row | states: [@busy, %{@none | words: ["Two tickets"]}]}

      assert problems([row], made_up(%{source: source, pages: pages})) ==
               [{:same_words, "tickets", [:busy, :none]}]
    end

    test "a story no state lists, or two list" do
      assert problems([@row], made_up(%{stories: ["busy", "none", "spare"]})) ==
               [{:unlisted_story, "tickets", "spare"}]

      row = %{@row | states: [@busy, %{@none | story: "busy", words: ["Two tickets "]}]}

      assert {:listed_twice, "tickets", "busy"} in problems([row], made_up(%{stories: ["busy"]}))
    end

    test "a blank reason" do
      assert problems([answering(:loading, {:cannot, " "})], made_up()) ==
               [{:blank_reason, "tickets", :loading}]
    end

    test "a kind with no answer, or no state" do
      row = %{@row | kinds: Keyword.delete(@row.kinds, :missing)}

      assert problems([row], made_up()) == [{:missing_kind, "tickets", :missing}]

      assert problems([answering(:empty, [])], made_up()) == [{:empty_kind, "tickets", :empty}]

      assert problems([answering(:empty, [:gone])], made_up()) ==
               [{:unknown_state, "tickets", :empty, :gone}]

      assert problems([answering(:filtered, [:busy])], made_up()) ==
               [{:unknown_kind, "tickets", :filtered}]
    end

    test "an area state that does not exist" do
      assert problems([answering(:error, {:area, "components/tickets", "gone"})], made_up()) ==
               [{:no_area_state, "tickets", "components/tickets", "gone"}]
    end

    test "a state another screen does not show" do
      other = %{@row | screen: "reports", states: [@busy]}

      io = fn row ->
        %{
          made_up()
          | stories: fn
              "tickets" -> ["busy", "none"]
              "reports" -> ["busy"]
            end,
            page: fn path ->
              made_up().page.(String.replace(path, "reports", row))
            end
        }
      end

      pointing = fn screen, state ->
        problems([answering(:error, {:screen, screen, state}), other], io.("tickets"))
        |> Enum.filter(&match?({:no_screen_state, _, _, _}, &1))
      end

      assert pointing.("reports", :busy) == []

      assert pointing.("reports", :none) == [{:no_screen_state, "tickets", "reports", :none}]
      assert pointing.("gone", :busy) == [{:no_screen_state, "tickets", "gone", :busy}]
      # A screen answers for its own states by id.
      assert pointing.("tickets", :busy) == [{:no_screen_state, "tickets", "tickets", :busy}]
    end

    test "a screen with no row, and a story no state lists" do
      stories = ["tickets/busy", "tickets/none", "members/all"]

      assert missing([@row], ["tickets"], ["tickets/busy", "tickets/none"]) == []

      assert missing([@row], ["tickets", "members"], stories) ==
               [{:no_row, "members"}, {:story_in_no_state, "members/all"}]
    end

    test "a duplicate element id" do
      pages = %{"screens/tickets/busy" => {:ok, %{html: @busy_page, ids: ["a", "a"]}}}

      assert problems([@row], made_up(%{pages: pages})) ==
               [{:duplicate_element_id, "tickets", "busy", "a"}]
    end

    test "a total with no count, or the wrong count" do
      assert problems([%{@row | counts: []}], made_up()) ==
               [{:uncounted_total, "tickets", "busy", 2}]

      assert problems([%{@row | counts: [{"busy", 2, "p"}, {"busy", 3, "li"}]}], made_up()) ==
               [{:wrong_count, "tickets", "busy", 3, "li", 2}]

      assert problems([%{@row | counts: [{"busy", 2, "li"}, {"gone", 2, "li"}]}], made_up()) ==
               [{:count_without_state, "tickets", "gone"}]
    end
  end

  defp text(path) do
    {:ok, page} = render_page(path)
    screen_text(page.html)
  end
end
