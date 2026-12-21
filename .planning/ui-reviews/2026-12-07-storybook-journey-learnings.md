---
date: "2026-12-07"
scope: post-archive Storybook review
status: recorded
---

# Storybook journey review learnings

Source of the observations is the maintainer's review of the Acme investigation,
transaction and row-history stories, and export walkthrough. The linked stories
and code describe the resulting working-tree implementation. These are design
observations from the review, not changes to the archived milestone verdicts.

| Maintainer signal | Decision and rationale | Provenance |
| --- | --- | --- |
| Reviews should happen entirely in Storybook, with enough context to scroll the task and share a step. | Give each distinct screen or material state its own production-rendered preview and a stable anchor. Show arrival, then a prefilled result when the task depends on it. Put consecutive actions on the same visible screen in one step. Keep optional details and recovery outside the main sequence unless the user needs them to finish. | [Export walkthrough](../../examples/threadline_phoenix/storybook/user_flows/operator_export_status.story.exs), [journey conventions](../conventions/operator-language-and-journey-curation.md) |
| An already-filled search still showed the full list in Storybook. | Render fixed result sets alongside their read-only search values. A fixed walkthrough state should be accurate on first paint and when opening it through the sidebar. Keep interactive search and no-match coverage in the examples where the reviewer can actually change the search. | [Export walkthrough](../../examples/threadline_phoenix/storybook/user_flows/operator_export_status.story.exs), [history renderer](../../lib/threadline/operator_surface/live/export_status_live/components.ex), [Storybook checks](../../examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs) |
| A support specialist starts with a ticket number, and the walkthrough made an internal identifier and a fixed time window seem necessary. | Establish what the user knows and where each filter came from. Call the generated identifier a request or job ID when that is what it represents. The Acme demo's request ID embeds `4521`, so its text match is not evidence of generic ticket-number search. Real host ticket lookup remains a separate product decision. | [Acme investigation](../../examples/threadline_phoenix/storybook/user_flows/acme_4521_investigation.story.exs), [demo identifier](../../examples/threadline_phoenix/lib/threadline_phoenix/demo/manifest.ex), [export job fields](../../lib/threadline/governance/export_job.ex) |
| Wide metadata grids, repeated buttons, and crowded audit headers made ordinary investigation work harder to scan. | Put the result identity and primary action first. Use clickable Timeline results, keep audit metadata near the change it describes, and put optional navigation with the detail that gives it meaning. Judge type, spacing, and alignment in the full screen as well as the component story. Keep a realistic busy case to expose repetition and long values. Avoid dot separators in interface copy. | [Timeline results](../../examples/threadline_phoenix/storybook/sections/timeline_results.story.exs), [audit changes](../../examples/threadline_phoenix/storybook/sections/audit_changes.story.exs), [transaction summary](../../examples/threadline_phoenix/storybook/sections/transaction_summary.story.exs) |
| Drawer and clipboard treatments looked different or broke when nested in the actual canvas. | Review shared controls in context. Dock the drawer to the preview edges and cover the whole preview with its scrim. Keep clipboard feedback in the owning preview, with a common position and one confirmation for rapid repeated copies. Keep full values available on hover and focus where truncated. Show fixed-visible and interactive variants of transient feedback for review. | [Row history drawer](../../examples/threadline_phoenix/storybook/components/overlays/row_history_drawer.story.exs), [clipboard feedback](../../examples/threadline_phoenix/storybook/groups/clipboard_feedback.story.exs), [toast notifications](../../examples/threadline_phoenix/storybook/groups/toast_notifications.story.exs) |
| A ready and a failed export for the same ticket made the successful path look like it required two jobs. A generic retry instruction gave no reason to try again. | Use one ready match in the download path and a separate failed alternative with a plausible cause and recovery. The story now shows file storage running out of space and an administrator resolving it before the reviewer requests a new file. The default worker executes once, and the orchestrator only claims pending jobs. A first-class retry and durable automatic retry are separate product changes. | [Export walkthrough](../../examples/threadline_phoenix/storybook/user_flows/operator_export_status.story.exs), [default worker](../../lib/threadline/export_queue/task_adapter.ex), [export lifecycle](../../lib/threadline/export/orchestrator.ex) |

## Carry into Evidence review

Start with the seeded Offboarded Co retention result in a complete Storybook
screen. Show what the reviewer knows before opening the selected run, what the
recorded verdict establishes, where proof history opens, and what the return
link restores. Keep realistic no-match and read-failure states visually
reviewable in Storybook. Use mounted tests for authorization, querying, and
navigation. The maintainer's review surface is Phoenix Storybook, including when
the mounted demo already has the route.

The current Storybook and selected LiveView checks cover the changes they
exercise. An authenticated demo browser pass was unavailable because the
local demo login rejected the supplied demo credentials. This review does not
add a fresh full-suite or hosted-CI receipt.

See the [ranked milestone arc](../MILESTONE-ARC.md) and the
[canonical journey inventory](../../examples/threadline_phoenix/e2e/support/operator-journey-inventory.json).
