import { installControlledClipboard, login } from "../support/operator-browser-evidence.js";
import { expect, Page, test } from "@playwright/test";
import type { Locator, Response, TestInfo } from "@playwright/test";
import { createHash } from "node:crypto";
import { spawnSync } from "node:child_process";
import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { isAbsolute, join, relative, resolve, sep } from "node:path";

test.beforeEach(async ({ page }) => {
  if (process.env.THREADLINE_PHASE253_CONTROLLED_CLIPBOARD === "1") await installControlledClipboard(page);
});

const storybookIndexPath = "/dev/storybook";
const dataTableLongId = "req_4521_carrier_return_label_regenerate_fr_CA_c786935f20e84a2d8cf5bd62be498113";
const dataTableHeaders = [
  "Operation", "Record", "Actor", "Captured at", "Before", "After",
];
const dataTableRows = [
  {
    key: "replydock-1",
    status: "neutral",
    cells: [
      "Insert", "ticket_replies (ticket #4521)",
      "maya.chen@replydock.example", "Jun 27, 1:12 AM UTC",
      "No prior row",
      "body: I've sent a new return label. Give it a few minutes to arrive. internal_note_body: [REDACTED]",
    ],
  },
  {
    key: "replydock-2",
    status: "neutral",
    cells: [
      "Update", "tickets (ticket #4521)",
      "maya.chen@replydock.example", "Jun 27, 1:12 AM UTC",
      "status: open", "status: closed",
    ],
  },
];
const longDataTableRow = {
  ...dataTableRows[0],
  cells: [
    ...dataTableRows[0].cells.slice(0, 2), dataTableLongId, ...dataTableRows[0].cells.slice(2, -1),
    "body: Le transporteur a confirmé le retour de la commande 東京-42 à 09:45.",
  ],
};
const statusTableRows = [
  { key: "status-1", status: "success", cells: ["Coverage", "Passed", "18"] },
  { key: "status-2", status: "warning", cells: ["Audit cleanup", "Review", "2"] },
  { key: "status-3", status: "danger", cells: ["Redaction", "Failed", "1"] },
];
const captureState =
  process.env.THREADLINE_PHASE260_CAPTURE_STATE ??
  process.env.THREADLINE_PHASE259_CAPTURE_STATE ??
  process.env.THREADLINE_PHASE258_CAPTURE_STATE ??
  process.env.THREADLINE_PHASE257_CAPTURE_STATE ??
  "local";
// Full-page screenshots are evidence for a capture run. Nothing asserts on them,
// so they are taken only when one of the evidence targets is selected.
const capturingEvidence = [
  process.env.THREADLINE_PHASE257_CAPTURE_STATE,
  process.env.THREADLINE_PHASE258_CAPTURE_STATE,
  process.env.THREADLINE_PHASE259_CAPTURE_STATE,
  process.env.THREADLINE_PHASE260_CAPTURE_STATE,
  process.env.THREADLINE_PHASE261_CAPTURE_STATE,
].some((state) => state !== undefined);
const repositoryRoot = resolve(process.cwd(), "../../..");
const exampleRoot = resolve(repositoryRoot, "examples/threadline_phoenix");
type StorybookSourceRef = { id: string; path: string; locator: string };
const storybookInventoryPath = resolve(
  exampleRoot,
  "e2e/support/operator-journey-inventory.json",
);
const storybookInventory = JSON.parse(readFileSync(storybookInventoryPath, "utf8"));
const storybookResource = storybookInventory.resourceDispositions.find(
  (resource: { id?: string }) => resource.id === "resource.storybook",
);
if (!storybookResource) throw new Error("Missing canonical resource.storybook source relationships");
const storybookSourceRefs: StorybookSourceRef[] = storybookResource.sourceRefs;
function storybookSourceRef(id: string): StorybookSourceRef {
  const reference = storybookSourceRefs.find((candidate) => candidate.id === id);
  if (!reference) throw new Error(`Missing canonical Storybook source reference ${id}`);
  return reference;
}

const storybookContentPrefix = "examples/threadline_phoenix/storybook/";
const storybookContentSourceRefs = storybookSourceRefs.filter((reference) =>
  reference.path.startsWith(storybookContentPrefix),
);
const storybookContentSourcePaths = [
  ...new Set(storybookContentSourceRefs.map((reference) => reference.path)),
];
// Sidebar folder labels are owned by the folder's `_.index.exs` (`folder_name/0`).
// Read the label from that file so a rename can never desynchronise the test from
// the native sidebar; folders without an index use PhoenixStorybook's derived
// name (`String.capitalize/1` then `_` → space, see deps/phoenix_storybook/entries.ex).
function storybookFolderLabel(folderKey: string): string {
  const indexPath = resolve(exampleRoot, "storybook", folderKey, "_.index.exs");
  try {
    const match = readFileSync(indexPath, "utf8").match(/def folder_name,\s*do:\s*"([^"]+)"/);
    if (match) return match[1];
  } catch {
    // No index file: fall through to the derived name.
  }
  const segment = folderKey.slice(folderKey.lastIndexOf("/") + 1);
  return `${segment.charAt(0).toUpperCase()}${segment.slice(1).toLowerCase()}`.replace(/_/g, " ");
}

function storybookRouteForSourcePath(sourcePath: string) {
  if (!sourcePath.startsWith(storybookContentPrefix) || !sourcePath.endsWith(".story.exs")) {
    throw new Error(`Expected a canonical Storybook story source path, got ${sourcePath}`);
  }

  return sourcePath
    .slice(storybookContentPrefix.length)
    .replace(/\.story\.exs$/, "");
}
function storybookRouteForSourceRef(id: string) {
  return `/dev/storybook/${storybookRouteForSourcePath(storybookSourceRef(id).path)}`;
}

const coverageStoryPath = `/dev/storybook/${storybookRouteForSourcePath(
  storybookSourceRef("operations-coverage-readiness").path,
)}`;

const representativeStories = [
  { category: "button", path: "/dev/storybook/components/actions/button", marker: "Apply" },
  { category: "form", path: "/dev/storybook/components/guides/forms", marker: "Form component guide" },
  { category: "overlay", path: "/dev/storybook/components/overlays/modal", marker: "Open standard dialog" },
  { category: "drawer", path: "/dev/storybook/components/overlays/drawer", marker: "Open audit filters" },
  { category: "breadcrumbs", path: "/dev/storybook/components/page/breadcrumbs", marker: "Transaction" },
  { category: "active filters", path: "/dev/storybook/components/page/active_filters", marker: "req_4521_reply_and_close" },
  { category: "row history drawer", path: storybookRouteForSourceRef("catalog-row-history-drawer"), marker: "Row history: ticket_replies" },
  { category: "data display", path: "/dev/storybook/components/guides/data_display", marker: "Data Display component guide" },
  { category: "data table", path: "/dev/storybook/components/data/data_table", marker: "status: closed" },
  { category: "data panel", path: "/dev/storybook/components/data/data_panel", marker: "ticket.reopened" },
  { category: "disclosures", path: "/dev/storybook/components/guides/overlays", marker: "Overlay component directory" },
  {
    category: "transaction excerpt",
    path: "/dev/storybook/screens/transactions/reply_and_close",
    marker: "walk-acme-4521-close",
  },
  {
    category: "Export screen ordinary state",
    path: storybookRouteForSourceRef("catalog-export-screen-ordinary"),
    marker: "Completed",
  },
  {
    category: "Retention screen ordinary state",
    path: storybookRouteForSourceRef("catalog-retention-screen-ordinary"),
    marker: "Recent cleanups",
  },
  {
    category: "Acme investigation flow",
    path: storybookRouteForSourceRef("catalog-acme-4521-investigation-flow"),
    marker: "Start in RelayDesk",
  },
  {
    category: "Coverage readiness",
    path: coverageStoryPath,
    marker: "Coverage for public",
  },
];
// Guides render a native `[data-storybook-guide]` document and no product preview.
const documentationOnlyStoryPaths = new Set([
  "/dev/storybook/components/guides/actions_display_page",
  "/dev/storybook/components/guides/forms",
  "/dev/storybook/components/guides/data_display",
  "/dev/storybook/components/guides/overlays",
]);
// User-flow stories are native walkthrough documents that embed product previews
// per step, so their prose marker lives outside any `.threadline-ui` root.
const userFlowStoryPaths = new Set([
  storybookRouteForSourceRef("catalog-acme-4521-investigation-flow"),
]);

function isDocumentationOnlyStory(path: string) {
  return documentationOnlyStoryPaths.has(path);
}
let phase260FocusedStories = [
  {
    name: "Stat Tile",
    path: "/dev/storybook/components/display/stat_tile",
    routeKey: "components/display/stat_tile",
    productionSourcePath: "lib/threadline/operator_surface/ui/display.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Display.stat_tile/1",
    purpose: "Retention History metrics",
    fixture: "ThreadlinePhoenixWeb.Storybook.Fixtures",
    fixtureDetails: "Ordinary, multiple, and large Retention runs",
    limitation: "The values are deterministic Retention fixture counts.",
    variations: [
      { id: "zero", componentId: "stat-tile-story-single-zero", role: "generic", name: "", text: "Failures 0", state: "ordinary successful run", fixture: "ordinary retention fixture", modifierClass: "tl-card--metric", elementTag: "DIV" },
      { id: "one", componentId: "stat-tile-story-single-one", role: "generic", name: "", text: "Failures 1", state: "one failed run", fixture: "many retention runs fixture", modifierClass: "tl-card--metric", elementTag: "DIV" },
      { id: "many", componentId: "stat-tile-story-single-many", role: "generic", name: "", text: "Rows reported deleted 22,854", state: "sum of available deletion counts", fixture: "many retention runs fixture", modifierClass: "tl-card--metric", elementTag: "DIV" },
      { id: "long_label", componentId: "stat-tile-story-single-long-label", role: "generic", name: "", text: "Rows reported deleted 2,147,483,647", state: "large count with long label", fixture: "long Retention fixture", modifierClass: "tl-card--metric", elementTag: "DIV" },
      { id: "warning", componentId: "stat-tile-story-single-warning", role: "generic", name: "", text: "Cleanups without a deletion count 1", state: "a deletion count is missing", fixture: "illustrative missing count", modifierClass: "tl-card--metric", elementTag: "DIV" },
      { id: "success", componentId: "stat-tile-story-single-success", role: "generic", name: "", text: "Latest cleanup Completed", state: "latest cleanup completed", fixture: "ordinary Retention fixture", modifierClass: "tl-card--metric", elementTag: "DIV" },
      { id: "info", componentId: "stat-tile-story-single-info", role: "generic", name: "", text: "Latest cleanup Queued", state: "latest cleanup waiting to start", fixture: "queued Retention fixture", modifierClass: "tl-card--metric", elementTag: "DIV" },
      { id: "signal", componentId: "stat-tile-story-single-signal", role: "generic", name: "", text: `Last completed May 27${new Date().getUTCFullYear() === 2026 ? "" : ", 2026"}, 12:00 PM UTC`, state: "time of the last completed cleanup", fixture: "ordinary Retention fixture", modifierClass: "tl-card--metric", elementTag: "DIV" },
      { id: "with_detail", componentId: "stat-tile-story-single-with-detail", role: "generic", name: "", text: "Rows reported deleted 22,854 From 3 completed cleanups and 1 that failed.", state: "supporting content under the value", fixture: "many retention runs fixture", modifierClass: "tl-card--metric", elementTag: "DIV" },
      { id: "linked_value", componentId: "stat-tile-story-single-linked-value", role: "generic", name: "", text: "Failures 1", state: "value that links to the failed cleanup", fixture: "many retention runs fixture", modifierClass: "tl-card--metric", elementTag: "DIV" },
    ],
  },
  {
    name: "Reference",
    path: "/dev/storybook/components/display/ref",
    routeKey: "components/display/ref",
    productionSourcePath: "lib/threadline/operator_surface/ui/display.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Display.ref/1",
    purpose: "Copy a request or job ID",
    fixture: "ThreadlinePhoenixWeb.Storybook.Fixtures",
    fixtureDetails: "ReplyDock request or job IDs and the null input",
    limitation: "Clipboard delivery uses fixture values in the preview.",
    variations: [
      { id: "ordinary", componentId: "ref-story-single-ordinary", role: "button", name: "Copy request or job ID", text: "req_4521_reply_and_close", inlineReferenceValue: "req_4521_reply_and_close", state: "ordinary complete reference", fixture: "ReplyDock ticket fixture", modifierClass: "tl-ref__inline", elementTag: "BUTTON" },
      { id: "long_id", componentId: "ref-story-single-long-id", role: "button", name: "Copy request or job ID", textIncludes: ["req_4521", "114c90f8"], inlineReferenceValue: "req_4521_reply_and_close_bfac351956d64c14bf24d063114c90f8", state: "truncated display copies the complete ID", fixture: "long ReplyDock request identifier", modifierClass: "tl-ref__inline", elementTag: "BUTTON" },
      { id: "non_ascii", componentId: "ref-story-single-non-ascii", role: "button", name: "Copy request or job ID", text: "req_東京_42_再開", inlineReferenceValue: "req_東京_42_再開", state: "non-ASCII reference", fixture: "Unicode ReplyDock request identifier", modifierClass: "tl-ref__inline", elementTag: "BUTTON" },
      { id: "null_value", componentId: "ref-story-single-null-value", role: "generic", name: "", text: "null", state: "null has no copy action", fixture: "previous value in the null-field fixture", modifierClass: "tl-secondary-ref", elementTag: "CODE" },
      { id: "uuid", componentId: "ref-story-single-uuid", role: "generic", name: "", textIncludes: ["0f8b7c1e-5a2d-4...3e-7d1a2b3c4d5e", "Copy"], copyLabel: "Copy record ID", disclosedValue: "0f8b7c1e-5a2d-4f5b-9c3e-7d1a2b3c4d5e", state: "shortened reference with the full value to open", fixture: "invented ReplyDock value", modifierClass: "tl-ref", elementTag: "SPAN" },
      { id: "correlation", componentId: "ref-story-single-correlation", role: "generic", name: "", textIncludes: ["req_4521_reply_and_close", "Copy"], copyLabel: "Copy request or job ID", state: "short reference with a Copy button", fixture: "invented ReplyDock value", modifierClass: "tl-ref", elementTag: "SPAN" },
      { id: "arn", componentId: "ref-story-single-arn", role: "generic", name: "", textIncludes: ["arn:aws:iam::00...pport-retention", "Copy"], copyLabel: "Copy resource name", disclosedValue: "arn:aws:iam::000000000000:role/replydock-support-retention", state: "shortened reference with the full value to open", fixture: "invented ReplyDock value", modifierClass: "tl-ref", elementTag: "SPAN" },
      { id: "actor", componentId: "ref-story-single-actor", role: "generic", name: "", textIncludes: ["user:maya.chen@replydock.example", "Copy"], copyLabel: "Copy actor", state: "short reference with a Copy button", fixture: "invented ReplyDock value", modifierClass: "tl-ref", elementTag: "SPAN" },
      { id: "hash", componentId: "ref-story-single-hash", role: "generic", name: "", textIncludes: ["sha256:7c1...a1f3d5e7b9", "Copy"], copyLabel: "Copy content hash", disclosedValue: "sha256:7c1f0d9a4b2e8f36c5a1d7e90b4c2f8a6d3e5b1c9f07a2d4e6b8c0a1f3d5e7b9", state: "shortened reference with the full value to open", fixture: "invented ReplyDock value", modifierClass: "tl-ref", elementTag: "SPAN" },
      { id: "path", componentId: "ref-story-single-path", role: "generic", name: "", textIncludes: ["...k/2026-05/ticket-4521-audit-changes.ndjson", "Copy"], copyLabel: "Copy file path", disclosedValue: "/var/exports/replydock/2026-05/ticket-4521-audit-changes.ndjson", state: "shortened reference with the full value to open", fixture: "invented ReplyDock value", modifierClass: "tl-ref", elementTag: "SPAN" },
      { id: "email", componentId: "ref-story-single-email", role: "generic", name: "", textIncludes: ["customer.succ...@support.replydock.example", "Copy"], copyLabel: "Copy email address", disclosedValue: "customer.success.escalations@support.replydock.example", state: "shortened reference with the full value to open", fixture: "invented ReplyDock value", modifierClass: "tl-ref", elementTag: "SPAN" },
      { id: "url", componentId: "ref-story-single-url", role: "generic", name: "", textIncludes: ["https://support.replydock.example/...return-label-delivery", "Copy"], copyLabel: "Copy web address", disclosedValue: "https://support.replydock.example/tickets/4521/replies/return-label-delivery", state: "shortened reference with the full value to open", fixture: "invented ReplyDock value", modifierClass: "tl-ref", elementTag: "SPAN" },
      { id: "timestamp", componentId: "ref-story-single-timestamp", role: "generic", name: "", textIncludes: ["2026-06-27T01:12:00Z", "Copy"], copyLabel: "Copy recorded time", state: "short reference with a Copy button", fixture: "invented ReplyDock value", modifierClass: "tl-ref", elementTag: "SPAN" },
      { id: "table", componentId: "ref-story-single-table", role: "generic", name: "", textIncludes: ["ticket_replies", "Copy"], copyLabel: "Copy table name", state: "short reference with a Copy button", fixture: "invented ReplyDock value", modifierClass: "tl-ref", elementTag: "SPAN" },
      { id: "short_label", componentId: "ref-story-single-short-label", role: "button", name: "Copy request or job ID", text: "Ticket #4521 reply", inlineReferenceValue: "req_4521_reply_and_close_bfac351956d64c14bf24d063114c90f8", state: "short label copies the complete ID", fixture: "long ReplyDock request identifier", modifierClass: "tl-ref__inline", elementTag: "BUTTON" },
    ],
  },
  {
    name: "Full Value",
    path: "/dev/storybook/components/display/full_value",
    routeKey: "components/display/full_value",
    productionSourcePath: "lib/threadline/operator_surface/ui/display.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Display.full_value/1",
    purpose: "Inspect a complete value",
    fixture: "ThreadlinePhoenixWeb.Storybook.Fixtures",
    fixtureDetails: "Long ReplyDock request or job ID and Unicode request context",
    limitation: "The disclosure reveals the supplied fixture text.",
    variations: [
      { id: "correlation_id", componentId: "full-value-story-single-correlation-id", role: "generic", name: "", textIncludes: ["Show full request or job ID"], disclosedValue: "req_4521_reply_and_close_bfac351956d64c14bf24d063114c90f8", state: "long ID disclosure", fixture: "long ReplyDock request identifier", modifierClass: "tl-full-value", elementTag: "DETAILS" },
      { id: "request_context", componentId: "full-value-story-single-request-context", role: "generic", name: "", textIncludes: ["Show full request context"], disclosedValue: "Le transporteur a confirmé le retour de la commande 東京-42 à 09:45.", state: "Unicode context disclosure", fixture: "non-ASCII audit context", modifierClass: "tl-full-value", elementTag: "DETAILS" },
    ],
  },
  {
    name: "Key Value",
    path: "/dev/storybook/components/display/kv",
    routeKey: "components/display/kv",
    productionSourcePath: "lib/threadline/operator_surface/ui/display.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Display.kv/1",
    purpose: "Key Value component variations",
    fixture: "ThreadlinePhoenixWeb.Storybook.Fixtures",
    fixtureDetails: "null_fields, timezone_boundary, long_string and non_ascii samples",
    limitation: "The static values illustrate formatting only; they do not read host records.",
    variations: [
      { id: "populated", componentId: "kv-story-single-populated", role: "generic", name: "", textIncludes: ["ticket_replied_and_closed", "maya.chen@replydock.example", "ticket:4521"], state: "ordinary populated metadata", fixture: "fixed ticket.reopened audit example", modifierClass: "tl-kv", elementTag: "DL" },
      { id: "null_fields", componentId: "kv-story-single-null-fields", role: "generic", name: "", textIncludes: ["null", "policy.retention_window_days", "Empty string"], state: "null and empty string remain distinct", fixture: "Fixtures.sample(\"null_fields\")", modifierClass: "tl-kv", elementTag: "DL" },
      { id: "timezone_boundary", componentId: "kv-story-single-timezone-boundary", role: "generic", name: "", textIncludes: ["2026-06-27T01:12:00Z", "2026-06-26 21:12 America/New_York"], state: "UTC and local timezone values", fixture: "Fixtures.sample(\"timezone_boundary\")", modifierClass: "tl-kv", elementTag: "DL" },
      { id: "long_values", componentId: "kv-story-single-long-values", role: "generic", name: "", textIncludes: ["The first return label expired", "東京-42", "à 09:45"], state: "long and non-ASCII metadata", fixture: "Fixtures.sample(\"long_string\") and Fixtures.sample(\"non_ascii\")", modifierClass: "tl-kv", elementTag: "DL" },
    ],
  },
  {
    name: "Code Block",
    path: "/dev/storybook/components/display/code_block",
    routeKey: "components/display/code_block",
    productionSourcePath: "lib/threadline/operator_surface/ui/display.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Display.code_block/1",
    purpose: "Code Block component variations",
    fixture: "ThreadlinePhoenixWeb.Storybook.Fixtures",
    fixtureDetails: "ticket.reopened, timezone_boundary, long_string, non_ascii and null_fields values",
    limitation: "The block preserves the supplied code as text. It does not execute or fetch the represented data.",
    variations: [
      { id: "ordinary", componentId: "code-block-story-single-ordinary", role: "generic", name: "", codeText: "{\n  \"audit_action\": \"ticket.reopened\",\n  \"captured_at\": \"2026-06-27T01:12:00Z\"\n}", state: "ordinary JSON sample", fixture: "ticket.reopened and timezone_boundary", modifierClass: "tl-code", elementTag: "PRE" },
      { id: "long_content", componentId: "code-block-story-single-long-content", role: "generic", name: "", codeText: JSON.stringify({audit_note: "The first return label expired before the customer could print it. Maya Chen reopened ticket #4521 and requested a replacement from the carrier."}, null, 2), state: "complete long audit summary", fixture: "Fixtures.sample(\"long_string\")", modifierClass: "tl-code", elementTag: "PRE" },
      { id: "non_ascii", componentId: "code-block-story-single-non-ascii", role: "generic", name: "", codeText: JSON.stringify({reply_body: "Le transporteur a confirmé le retour de la commande 東京-42 à 09:45."}, null, 2), state: "non-ASCII code text", fixture: "Fixtures.sample(\"non_ascii\")", modifierClass: "tl-code", elementTag: "PRE" },
      { id: "null_value", componentId: "code-block-story-single-null-value", role: "generic", name: "", codeText: "{\n  \"previous\": null,\n  \"current\": \"policy.retention_window_days\"\n}", state: "JSON null field", fixture: "Fixtures.sample(\"null_fields\")", modifierClass: "tl-code", elementTag: "PRE" },
    ],
  },
  {
    name: "Button",
    path: "/dev/storybook/components/actions/button",
    routeKey: "components/actions/button",
    productionSourcePath: "lib/threadline/operator_surface/ui/actions.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Actions.button/1",
    purpose: "Button component variations",
    fixture: "ThreadlinePhoenixWeb.Storybook.Fixtures",
    fixtureDetails: "Production action labels and component_assigns(\"primitives\").button",
    limitation: "Static buttons are unbound previews. Host authorization, submissions, route transitions, and mutations remain owned by mounted application screens.",
    variations: [
      { id: "primary", componentId: "button-story-single-primary", role: "button", name: "Apply", text: "Apply", state: "primary action", fixture: "Timeline filter form", modifierClass: "tl-button--primary" },
      { id: "primary_with_icon", componentId: "button-story-single-primary-with-icon", role: "button", name: "Apply filters", text: "Apply filters", state: "primary action", fixture: "Timeline filter drawer", modifierClass: "tl-button--primary", buttonIcon: true },
      { id: "secondary", componentId: "button-story-single-secondary", role: "button", name: "Use public schema", text: "Use public schema", state: "secondary action", fixture: "Coverage and Redaction error recovery", modifierClass: "tl-button--secondary" },
      { id: "retry_row_history", componentId: "button-story-single-retry-row-history", role: "button", name: "Retry row history", text: "Retry row history", state: "secondary action", fixture: "Row history retry", modifierClass: "tl-button--secondary", buttonIcon: true },
      { id: "ghost", componentId: "button-story-single-ghost", role: "button", name: "Cancel", text: "Cancel", state: "ghost action", fixture: "Dismiss a local choice", modifierClass: "tl-button--ghost" },
      { id: "ghost_with_icon", componentId: "button-story-single-ghost-with-icon", role: "button", name: "View activity", text: "View activity", state: "ghost action", fixture: "Coverage results", modifierClass: "tl-button--ghost", buttonIcon: true },
      { id: "danger", componentId: "button-story-single-danger", role: "button", name: "Permanently delete", text: "Permanently delete", state: "danger action", fixture: "Retention action", modifierClass: "tl-button--danger" },
      { id: "disabled", componentId: "button-story-single-disabled", role: "button", name: "Refresh export history", text: "Refresh export history", state: "disabled", fixture: "button.disabled_label", modifierClass: "tl-button--secondary", disabled: true },
      { id: "icon_only", componentId: "button-story-single-icon-only", role: "button", name: "Refresh export history", text: "", state: "icon-only action", fixture: "button.disabled_label", modifierClass: "tl-button--icon" },
      { id: "compact", componentId: "button-story-single-compact", role: "button", name: "Download", text: "Download", state: "compact action", fixture: "Export history row", modifierClass: "tl-button--compact" },
    ],
  },
  {
    name: "Icon Button",
    path: "/dev/storybook/components/actions/icon_button",
    routeKey: "components/actions/icon_button",
    productionSourcePath: "lib/threadline/operator_surface/ui/actions.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Actions.icon_button/1",
    purpose: "Icon Button component variations",
    fixture: "ReplyDock saved Timeline search",
    fixtureDetails: "a saved Timeline search with enabled and disabled deletion controls",
    limitation: "Deletion and restore affect the preview only.",
    variations: [
      { id: "default", componentId: "icon-button-story-single-default", role: "button", name: "Delete ReplyDock follow-up", text: "", state: "enabled icon-only action", fixture: "saved search deletion control" },
      { id: "disabled", componentId: "icon-button-story-single-disabled", role: "button", name: "Delete ReplyDock follow-up", text: "", state: "native disabled state", fixture: "disabled fixture state", disabled: true },
    ],
  },
  {
    name: "Link",
    path: "/dev/storybook/components/actions/link",
    routeKey: "components/actions/link",
    productionSourcePath: "lib/threadline/operator_surface/ui/actions.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Actions.link/1",
    purpose: "Link component variations",
    fixture: "Retention run history",
    fixtureDetails: "a link to the Storybook Retention screen with a failed run",
    limitation: "The link stays within Storybook.",
    variations: [
      { id: "retention_runs", componentId: "link-story-single-retention-runs", role: "link", name: "See recent cleanups", text: "See recent cleanups", href: "/dev/storybook/screens/retention/many", state: "links to recorded cleanup outcomes", fixture: "Retention fixture with a failed run" },
      { id: "back_to_timeline", componentId: "link-story-single-back-to-timeline", role: "link", name: "Back to Timeline", text: "Back to Timeline", href: "/dev/storybook/screens/timeline/busy_shift", state: "quieter link back to a list", fixture: "Timeline preview", modifierClass: "tl-link--back" },
    ],
  },
  {
    name: "Badge",
    path: "/dev/storybook/components/display/badge",
    routeKey: "components/display/badge",
    productionSourcePath: "lib/threadline/operator_surface/ui/display.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Display.badge/1",
    purpose: "Badge component variations",
    fixture: "Production status labels",
    fixtureDetails: "short retention, coverage, correlation, and redaction labels",
    limitation: "Static badges show fixed labels. Host state and authorization remain owned by mounted screens.",
    variations: [
      { id: "info", componentId: "badge-story-single-info", role: "generic", name: "", text: "Running", state: "retention run in progress", fixture: "Presentation.status_label(:running)", modifierClass: "tl-chip--info", elementTag: "SPAN" },
      { id: "warning", componentId: "badge-story-single-warning", role: "generic", name: "", text: "Could not inspect", state: "redaction inspection unavailable", fixture: "Policy redaction status label", modifierClass: "tl-chip--warning", elementTag: "SPAN" },
      { id: "danger", componentId: "badge-story-single-danger", role: "generic", name: "", text: "Not covered", state: "table that is not covered", fixture: "Coverage row chip label", modifierClass: "tl-chip--danger", elementTag: "SPAN" },
      { id: "success", componentId: "badge-story-single-success", role: "generic", name: "", text: "Completed", state: "retention run completed", fixture: "Presentation.status_label(:completed)", modifierClass: "tl-chip--success", elementTag: "SPAN" },
      { id: "accent", componentId: "badge-story-single-accent", role: "generic", name: "", text: "Correlated", state: "correlation label", fixture: "production-supported accent variant", modifierClass: "tl-chip--accent", elementTag: "SPAN" },
      { id: "muted", componentId: "badge-story-single-muted", role: "generic", name: "", text: "public: Ready", state: "coverage summary", fixture: "header coverage result", modifierClass: "tl-chip--muted", elementTag: "SPAN" },
      { id: "neutral", componentId: "badge-story-single-neutral", role: "generic", name: "", text: "Expected gap", state: "table gap that is expected", fixture: "Presentation.status_label(:expected_uncovered)", modifierClass: "tl-chip--neutral", elementTag: "SPAN" },
    ],
  },
  {
    name: "Alert",
    path: "/dev/storybook/components/display/alert",
    routeKey: "components/display/alert",
    productionSourcePath: "lib/threadline/operator_surface/ui/display.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Display.alert/1",
    purpose: "Alert component variations",
    fixture: "ThreadlinePhoenixWeb.Storybook.Fixtures",
    fixtureDetails: "Production export messages and a long Unicode table name",
    limitation: "Static alerts do not report a live host request or database result.",
    variations: [
      { id: "info", componentId: "alert-story-single-info", role: "status", name: "", text: "Large export — will stream in chunks.", state: "info alert with role=status", fixture: "stable operator label", modifierClass: "tl-alert--info", elementTag: "DIV" },
      { id: "warning", componentId: "alert-story-single-warning", role: "status", name: "", text: "CSV, JSON and NDJSON downloads stop at 10,000 rows. Narrow the filters to include everything.", state: "warning alert with role=status", fixture: "stable operator label", modifierClass: "tl-alert--warning", elementTag: "DIV" },
      { id: "success", componentId: "alert-story-single-success", role: "status", name: "", text: "Export queued. You can follow its status here.", state: "success alert with role=status", fixture: "stable operator label", modifierClass: "tl-alert--success", elementTag: "DIV" },
      { id: "error", componentId: "alert-story-single-error", role: "alert", name: "", text: "Export history could not be loaded. Your saved jobs are unchanged; try refreshing this page.", state: "error alert with role=alert", fixture: "stable operator label", modifierClass: "tl-alert--error", elementTag: "DIV" },
      { id: "with_action", componentId: "alert-story-single-with-action", role: "status", name: "", text: "The latest cleanup failed Rows it already deleted stay deleted. The next cleanup (May 27, 1:00 PM UTC) continues from there. Start a cleanup", state: "warning alert with a titled message and one next step", fixture: "stable operator label", modifierClass: "tl-alert--warning", elementTag: "DIV" },
      { id: "error_with_action", componentId: "alert-story-single-error-with-action", role: "alert", name: "", text: "Export history couldn’t load Your saved jobs are unchanged. Try again", state: "error alert with a titled message and a retry action", fixture: "stable operator label", modifierClass: "tl-alert--error", elementTag: "DIV" },
      { id: "long_text", componentId: "alert-story-single-long-text", role: "status", name: "", text: "No audited table named “東京_support_ticket_delivery_attempts_archive” in the public schema. Select an audited table or clear the table filter. Audited tables: ticket_replies, tickets", state: "long Unicode table name", fixture: "Timeline unknown-table message", modifierClass: "tl-alert--info", elementTag: "DIV" },
    ],
  },
  {
    name: "Divider",
    path: "/dev/storybook/components/display/divider",
    routeKey: "components/display/divider",
    productionSourcePath: "lib/threadline/operator_surface/ui/display.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Display.divider/1",
    purpose: "Divider component variations",
    fixture: "product-shaped labels",
    fixtureDetails: "Fixed nearby policy labels around the separator example",
    limitation: "The divider is decorative; adjacent content supplies the meaning.",
    variations: [
      { id: "default", componentId: "divider-story-single-default", role: "separator", name: "", text: "", state: "default horizontal separator", fixture: "no data required", modifierClass: "tl-divider", elementTag: "HR" },
      { id: "labeled_context", componentId: "divider-story-single-labeled-context", role: "separator", name: "", text: "", state: "separator with adjacent labels", fixture: "Audit cleanup and Retention preview", modifierClass: "tl-divider", elementTag: "HR", contextText: "Audit cleanup Retention preview" },
    ],
  },
  {
    name: "Spinner",
    path: "/dev/storybook/components/display/spinner",
    routeKey: "components/display/spinner",
    productionSourcePath: "lib/threadline/operator_surface/ui/display.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Display.spinner/1",
    purpose: "Spinner component variations",
    fixture: "fixed previews",
    fixtureDetails: "Static spinner glyph and fixed loading text in a role=status parent",
    limitation: "Both examples are fixed previews and do not simulate an asynchronous request.",
    variations: [
      { id: "default", componentId: "spinner-story-single-default", role: "generic", name: "", text: "", state: "decorative spinner", fixture: "no data required", modifierClass: "tl-spinner", elementTag: "SVG", maxDimension: 24 },
      { id: "status_context", componentId: "spinner-story-single-status-context", role: "generic", name: "", text: "", state: "decorative spinner inside role=status", fixture: "fixed Loading audit changes text", modifierClass: "tl-spinner", elementTag: "SVG", maxDimension: 24, contextRole: "status", contextText: "Loading audit changes" },
    ],
  },
  {
    name: "Avatar",
    path: "/dev/storybook/components/display/avatar",
    routeKey: "components/display/avatar",
    productionSourcePath: "lib/threadline/operator_surface/ui/display.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Display.avatar/1",
    purpose: "Avatar component variations",
    fixture: "single-color embedded SVG placeholder",
    fixtureDetails: "Circular SVG placeholder encoded in the story; no remote image request",
    limitation: "The examples render a local fixture image and do not load host profile data.",
    variations: [
      { id: "default", componentId: "avatar-story-single-default", role: "generic", name: "", text: "", state: "decorative image with empty alt", fixture: "embedded circular SVG placeholder", modifierClass: "tl-avatar", elementTag: "IMG", imageAlt: "" },
      { id: "descriptive_alt", componentId: "avatar-story-single-descriptive-alt", role: "img", name: "Maya Chen", text: "", state: "named avatar with a tooltip", fixture: "embedded circular SVG placeholder", modifierClass: "tl-avatar", elementTag: "IMG", imageAlt: "Maya Chen" },
      { id: "slate", componentId: "avatar-story-single-slate", role: "img", name: "Zoe Nunez", text: "", state: "named slate avatar", fixture: "embedded initials", modifierClass: "tl-avatar", elementTag: "IMG", imageAlt: "Zoe Nunez" },
    ],
  },
  {
    name: "Card",
    path: "/dev/storybook/components/display/card",
    routeKey: "components/display/card",
    productionSourcePath: "lib/threadline/operator_surface/ui/display.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Display.card/1",
    purpose: "Card component variations",
    fixture: "fixed labels",
    fixtureDetails: "Minimal audit transaction, retention review and coverage examples",
    limitation: "The nested button is a static production component preview and does not trigger host behavior.",
    variations: [
      { id: "title_body", componentId: "card-story-single-title-body", role: "generic", name: "", text: "ReplyDock ticket #4521 I've sent a new return label. Give it a few minutes to arrive.", state: "title and body slots", fixture: "ReplyDock ticket #4521", modifierClass: "tl-card", elementTag: "DIV" },
      { id: "with_actions", componentId: "card-story-single-with-actions", role: "generic", name: "", text: "Audit cleanup Check whether past cleanups finished before starting another one. View results", state: "title, body and action slots", fixture: "Audit cleanup copy", modifierClass: "tl-card", elementTag: "DIV", nestedButton: "View results" },
      { id: "body_only", componentId: "card-story-single-body-only", role: "generic", name: "", text: "I've sent a new return label. Give it a few minutes to arrive.", state: "body slot alone", fixture: "ReplyDock ticket #4521", modifierClass: "tl-card", elementTag: "DIV" },
      { id: "with_meta", componentId: "card-story-single-with-meta", role: "generic", name: "", text: "ReplyDock ticket #4521 maya.chen@replydock.example I've sent a new return label. Give it a few minutes to arrive.", state: "title, meta and body slots", fixture: "ReplyDock ticket #4521", modifierClass: "tl-card", elementTag: "DIV" },
    ],
  },
  {
    name: "Stack",
    path: "/dev/storybook/components/display/stack",
    routeKey: "components/display/stack",
    productionSourcePath: "lib/threadline/operator_surface/ui/display.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Display.stack/1",
    purpose: "Stack component variations",
    fixture: "product labels",
    fixtureDetails: "Retention layout and Timeline filter examples",
    limitation: "The component story compares static spacing; it does not model page routing or host data.",
    variations: [
      { id: "stack", componentId: "stack-story-single-stack", role: "generic", name: "", textIncludes: ["Retention preview", "Estimate deletions"], state: "stack spacing", fixture: "stable product labels", modifierClass: "tl-stack--stack", elementTag: "DIV" },
      { id: "section", componentId: "stack-story-single-section", role: "generic", name: "", textIncludes: ["Retention preview", "No cleanups recorded"], state: "section spacing", fixture: "stable product labels", modifierClass: "tl-stack--section", elementTag: "DIV" },
      { id: "inline", componentId: "stack-story-single-inline", role: "generic", name: "", textIncludes: ["Request or job ID", "Table"], state: "inline spacing", fixture: "stable product labels", modifierClass: "tl-stack--inline", elementTag: "DIV" },
      { id: "tight", componentId: "stack-story-single-tight", role: "generic", name: "", textIncludes: ["Request or job ID", "req_4521_reply_and_close"], state: "tight spacing", fixture: "stable product labels", modifierClass: "tl-stack--tight", elementTag: "DIV" },
    ],
  },
  {
    name: "Cluster",
    path: "/dev/storybook/components/display/cluster",
    routeKey: "components/display/cluster",
    productionSourcePath: "lib/threadline/operator_surface/ui/display.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Display.cluster/1",
    purpose: "Align and wrap related actions",
    fixture: "Threadline production action labels",
    fixtureDetails: "Results history and drawer footer actions",
    limitation: "The preview shows the layout of fixture actions.",
    variations: [
      { id: "start", componentId: "cluster-story-single-start", role: "generic", name: "", textParts: ["Back to latest for Ticket #4521", "Carry to Exports"], textIncludes: ["Back to latest for Ticket #4521", "Carry to Exports"], state: "start alignment", fixture: "ReplyDock evidence actions", modifierClass: "tl-cluster--start", elementTag: "DIV" },
      { id: "end", componentId: "cluster-story-single-end", role: "generic", name: "", textParts: ["Cancel", "Apply filters"], textIncludes: ["Cancel", "Apply filters"], state: "end alignment", fixture: "filter drawer actions", modifierClass: "tl-cluster--end", elementTag: "DIV" },
    ],
  },
  {
    name: "Page Header",
    path: "/dev/storybook/components/page/page_header",
    routeKey: "components/page/page_header",
    productionSourcePath: "lib/threadline/operator_surface/ui/page.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Page.page_header/1",
    purpose: "Page Header component variations",
    fixture: "Results and Coverage page labels",
    fixtureDetails: "Short page names and a Coverage check action",
    limitation: "The example shows the layout of the refresh action.",
    variations: [
      { id: "title_only", componentId: "page-header-story-single-title-only", role: "generic", name: "", text: "Results", state: "page title only", fixture: "Results page title", elementTag: "H1" },
      { id: "with_actions", componentId: "page-header-story-single-with-actions", role: "generic", name: "", text: "Audit coverage", state: "page title with a check action below it", fixture: "Coverage page title", elementTag: "H1", nestedButton: "Check again" },
      { id: "display", componentId: "page-header-story-single-display", role: "generic", name: "", text: "Find what changed", state: "larger welcome heading", fixture: "welcome page heading", elementTag: "H1" },
      { id: "with_trail", componentId: "page-header-story-single-with-trail", role: "generic", name: "", text: "History for ticket #4521", state: "heading under a location trail with the last check", fixture: "ticket #4521 record history", elementTag: "H1" },
    ],
  },
  {
    name: "Pager",
    path: "/dev/storybook/components/page/pager",
    routeKey: "components/page/pager",
    productionSourcePath: "lib/threadline/operator_surface/ui/page.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Page.pager/1",
    purpose: "Pager component variations",
    fixture: "shared zero_count and pagination_boundary samples",
    fixtureDetails: "zero_count, pagination_boundary, and the two changes in the Acme #4521 fixture",
    limitation: "do not update a mounted query, request host data, or prove authorization.",
    variations: [
      { id: "zero", role: "generic", name: "", absent: true, state: "zero matching changes suppress pager markup", fixture: "Fixtures.sample(\"zero_count\")" },
      { id: "one", componentId: "pager-story-single-one", role: "generic", name: "", textIncludes: ["Showing 1 of 2 matching changes"], state: "one displayed change from two matches", fixture: "Fixtures.acme_4521_transaction().changes", elementTag: "NAV", pagerButtons: [{ name: "Older", disabled: false }] },
      { id: "many", componentId: "pager-story-single-many", role: "generic", name: "", textIncludes: ["Showing 50 of 10,000+ matching changes"], state: "deep total capped at 10,000+", fixture: "Fixtures.sample(\"pagination_boundary\")", elementTag: "NAV", pagerButtons: [] },
      { id: "older_boundary", componentId: "pager-story-single-older-boundary", role: "generic", name: "", textIncludes: ["Showing 50 of 10,000+ matching changes"], state: "oldest boundary disables Older", fixture: "pagination_boundary counts with opposite edge direction", elementTag: "NAV", pagerButtons: [{ name: "Newer", disabled: false }, { name: "Older", disabled: true }] },
      { id: "newer_boundary", componentId: "pager-story-single-newer-boundary", role: "generic", name: "", textIncludes: ["Showing 50 of 10,000+ matching changes"], state: "newest boundary disables Newer", fixture: "Fixtures.sample(\"pagination_boundary\")", elementTag: "NAV", pagerButtons: [{ name: "Newer", disabled: true }, { name: "Older", disabled: false }] },
      { id: "actor_single_page", componentId: "pager-story-single-actor-single-page", role: "generic", name: "", textIncludes: ["Showing 2 matching changes"], state: "count without a total on a single page", fixture: "Fixtures.acme_4521_transaction().changes", elementTag: "NAV", pagerButtons: [{ name: "Newer", disabled: true }, { name: "Older", disabled: true }] },
    ],
  },
  {
    name: "Toolbar",
    path: "/dev/storybook/components/page/toolbar",
    routeKey: "components/page/toolbar",
    productionSourcePath: "lib/threadline/operator_surface/ui/page.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Page.toolbar/1",
    purpose: "Toolbar component variations",
    fixture: "shared disabled and long_string samples",
    fixtureDetails: "Audit action filter, reconnect state, and narrow layout",
    limitation: "The static toolbar does not submit filters or query host records.",
    variations: [
      { id: "ordinary", componentId: "toolbar-story-single-ordinary", role: "search", name: "", textIncludes: ["Audit Action", "Apply filters"], state: "ordinary filter and apply controls", fixture: "fixed ticket.reopened label", modifierClass: "tl-toolbar", elementTag: "DIV", fieldLabel: "Audit Action", fieldValue: "ticket.reopened", nestedButton: "Apply filters" },
      { id: "disabled", componentId: "toolbar-story-single-disabled", role: "search", name: "", textIncludes: ["Audit Action", "Apply filters"], state: "toolbar with disabled child controls", fixture: "Fixtures.sample(\"disabled\")", modifierClass: "tl-toolbar", elementTag: "DIV", ariaDisabled: true, fieldLabel: "Audit Action", fieldValue: "ticket.reopened", disabledChildren: [{ role: "textbox", name: "Audit Action" }, { role: "button", name: "Apply filters" }] },
      { id: "long_content", componentId: "toolbar-story-single-long-content", role: "search", name: "", textIncludes: ["Audit Action", "Apply filters"], state: "long field guidance wraps without losing its fixture text", fixture: "Fixtures.sample(\"long_string\")", modifierClass: "tl-toolbar", elementTag: "DIV", fieldLabel: "Audit Action", fieldValue: "ticket.reopened", contextText: "Use the full dot-separated action name." },
      { id: "no_actions", componentId: "toolbar-story-single-no-actions", role: "search", name: "", textIncludes: ["Audit Action"], state: "one filter field and no action buttons", fixture: "fixed ticket.reopened label", modifierClass: "tl-toolbar", elementTag: "DIV", fieldLabel: "Audit Action", fieldValue: "ticket.reopened" },
    ],
  },
  {
    name: "Detail Header",
    path: "/dev/storybook/components/page/detail_header",
    routeKey: "components/page/detail_header",
    productionSourcePath: "lib/threadline/operator_surface/ui/page.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Page.detail_header/1",
    purpose: "Detail Header component variations",
    fixture: "ReplyDock transaction and request or job IDs",
    fixtureDetails: "a short transaction title, actor and action metadata, and a long request or job ID",
    limitation: "The Timeline link points to a local preview anchor.",
    variations: [
      { id: "ordinary", componentId: "detail-header-story-single-ordinary", role: "generic", name: "", text: "Transaction", state: "required detail title only", fixture: "transaction page title", modifierClass: "tl-detail-header", elementTag: "HEADER" },
      { id: "metadata", componentId: "detail-header-story-single-metadata", role: "generic", name: "", textIncludes: ["Actor", "maya.chen@replydock.example", "Action", "Request or job ID", "req_4521_reply_and_close"], state: "actor, action and correlation metadata", fixture: "ReplyDock transaction", modifierClass: "tl-detail-header", elementTag: "HEADER", copyLabel: "Copy request or job ID", inlineReferenceValue: "req_4521_reply_and_close" },
      { id: "with_actions", componentId: "detail-header-story-single-with-actions", role: "generic", name: "", text: "Transaction Open timeline", state: "detail title with a Timeline link", fixture: "transaction page copy", modifierClass: "tl-detail-header", elementTag: "HEADER" },
      { id: "long_reference", componentId: "detail-header-story-single-long-reference", role: "generic", name: "", textIncludes: ["Transaction", "Request or job ID"], state: "copy a long request or job ID", fixture: "ReplyDock correlation", modifierClass: "tl-detail-header", elementTag: "HEADER", copyLabel: "Copy request or job ID", inlineReferenceValue: "req_4521_reply_and_close_bfac351956d64c14bf24d063114c90f8" },
      { id: "metadata_only", componentId: "detail-header-story-single-metadata-only", role: "generic", name: "", textIncludes: ["Actor", "maya.chen@replydock.example", "Action", "Recorded", "Jun 27, 1:12 AM UTC"], state: "record details without a title", fixture: "ReplyDock transaction", modifierClass: "tl-detail-header", elementTag: "HEADER" },
      { id: "long_title", componentId: "detail-header-story-single-long-title", role: "generic", name: "", textIncludes: ["customer_support_ticket_reply_translations / survey-respons", "Table", "Row id"], state: "a long table name in a row history title", fixture: "ReplyDock record lookup", modifierClass: "tl-detail-header", elementTag: "HEADER", copyLabel: "Copy row id", inlineReferenceValue: "survey-response-attachment-4521-fr-CA-c786935f20e84a2d8cf5bd62be498113" },
    ],
  },
  {
    name: "Label",
    path: "/dev/storybook/components/forms/label",
    routeKey: "components/forms/label",
    productionSourcePath: "lib/threadline/operator_surface/ui/form.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Form.label/1",
    purpose: "Label component variations",
    fixture: "ReplyDock Request or job ID",
    fixtureDetails: "Timeline Request or job ID label and its associated text input",
    limitation: "The controls do not submit to the host app.",
    variations: [
      { id: "ordinary", componentId: "label-story-single-ordinary", role: "generic", name: "", text: "Request or job ID", state: "ordinary form label", fixture: "Timeline Request or job ID filter", modifierClass: "tl-label", elementTag: "LABEL", labelTarget: "storybook-label-target-ordinary" },
    ],
  },
  {
    name: "Help",
    path: "/dev/storybook/components/forms/help",
    routeKey: "components/forms/help",
    productionSourcePath: "lib/threadline/operator_surface/ui/form.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Form.help/1",
    purpose: "Help component variations",
    fixture: "Timeline query fields",
    fixtureDetails: "guidance for Timeline’s Request or job ID and UTC end time",
    limitation: "This preview does not submit or query form data.",
    variations: [
      { id: "ordinary", componentId: "help-story-single-ordinary", role: "generic", name: "", text: "Use the ID from the request, job, or integration you want to trace.", state: "Request or job ID guidance", fixture: "ReplyDock Request or job ID", modifierClass: "tl-help", elementTag: "P", describedControl: "storybook-help-target-ordinary" },
      { id: "date_window", componentId: "help-story-single-date-window", role: "generic", name: "", text: "Times are in UTC. Choose an end time on or after the start time.", state: "end time guidance", fixture: "ReplyDock investigation window", modifierClass: "tl-help", elementTag: "P", describedControl: "storybook-help-target-date-window" },
    ],
  },
  {
    name: "Error",
    path: "/dev/storybook/components/forms/error",
    routeKey: "components/forms/error",
    productionSourcePath: "lib/threadline/operator_surface/ui/form.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Form.error/1",
    purpose: "Error component variations",
    fixture: "Timeline validation",
    fixtureDetails: "end-time validation and missing saved search name",
    limitation: "The examples show validation states without submitting data.",
    variations: [
      { id: "ordinary", componentId: "error-story-single-ordinary", role: "generic", name: "", text: "Choose an end time on or after the start time.", state: "invalid end time with corrective guidance", fixture: "Timeline date-range validation", modifierClass: "tl-error", elementTag: "P", describedControl: "storybook-error-target-ordinary" },
      { id: "required", componentId: "error-story-single-required", role: "generic", name: "", text: "Enter a name for this saved search.", state: "a required name is missing", fixture: "Timeline saved search validation", modifierClass: "tl-error", elementTag: "P", describedControl: "storybook-error-target-required" },
    ],
  },
  {
    name: "Text input",
    path: "/dev/storybook/components/forms/input",
    routeKey: "components/forms/input",
    productionSourcePath: "lib/threadline/operator_surface/ui/form.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Form.field/1",
    purpose: "Text input component variations",
    fixture: "ReplyDock Request or job IDs and Timeline saved search validation",
    fixtureDetails: "populated and empty fields, validation, a long value and a disabled field",
    limitation: "These fields do not submit host form data.",
    variations: [
      { id: "text", componentId: "input-story-single-text", role: "textbox", name: "Request or job ID", state: "ordinary text input", fixture: "Fixtures.replydock_correlation_refs().ordinary", modifierClass: "tl-control", elementTag: "INPUT", formControl: { role: "textbox", label: "Request or job ID", type: "text", value: "req_4521_reply_and_close" } },
      { id: "empty", componentId: "input-story-single-empty", role: "textbox", name: "Request or job ID", state: "empty search field", fixture: "blank Request or job ID", modifierClass: "tl-control", elementTag: "INPUT", formControl: { role: "textbox", label: "Request or job ID", type: "text", value: "" } },
      { id: "invalid", componentId: "input-story-single-invalid", role: "textbox", name: "Saved search name", state: "missing required search name", fixture: "Timeline saved search validation", modifierClass: "tl-control", elementTag: "INPUT", formControl: { role: "textbox", label: "Saved search name", type: "text", value: "", describedBy: "input-story-single-invalid-error", errorText: "Enter a name for this saved search." } },
      { id: "long_value", componentId: "input-story-single-long-value", role: "textbox", name: "Request or job ID", state: "complete long Request or job ID", fixture: "Fixtures.replydock_correlation_refs().long", modifierClass: "tl-control", elementTag: "INPUT", formControl: { role: "textbox", label: "Request or job ID", type: "text", value: "req_4521_reply_and_close_bfac351956d64c14bf24d063114c90f8" } },
      { id: "disabled", componentId: "input-story-single-disabled", role: "textbox", name: "Request or job ID", state: "disabled input during reconnection", fixture: "ReplyDock request ID", modifierClass: "tl-control", elementTag: "INPUT", formControl: { role: "textbox", label: "Request or job ID", type: "text", value: "req_4521_reply_and_close", disabled: true } },
      { id: "suggestions", componentId: "input-story-single-suggestions", role: "combobox", name: "Table", state: "native table suggestions for a text input", fixture: "ReplyDock audited tables", modifierClass: "tl-control", elementTag: "INPUT", formControl: { role: "combobox", label: "Table", type: "text", value: "ticket_replies", datalist: { id: "input-story-audited-tables", options: ["ticket_replies", "tickets"] } } },
    ],
  },
  {
    name: "Field",
    path: "/dev/storybook/components/forms/field",
    routeKey: "components/forms/field",
    productionSourcePath: "lib/threadline/operator_surface/ui/form.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Form.field/1",
    purpose: "Field component variations",
    fixture: "Fixtures.component_assigns(\"forms\")",
    fixtureDetails: "the label and control for Timeline’s Request or job ID filter",
    limitation: "These static fields do not submit or validate host form data.",
    variations: [
      { id: "ordinary", componentId: "field-story-single-ordinary", role: "textbox", name: "Request or job ID", state: "enabled text field without a message", fixture: "Fixtures.replydock_correlation_refs().ordinary", modifierClass: "tl-control", elementTag: "INPUT", formControl: { role: "textbox", label: "Request or job ID", type: "text", value: "req_4521_reply_and_close", describedBy: null } },
    ],
  },
  {
    name: "Error Summary",
    path: "/dev/storybook/components/forms/error_summary",
    routeKey: "components/forms/error_summary",
    productionSourcePath: "lib/threadline/operator_surface/ui/form.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Form.error_summary/1",
    purpose: "Error Summary component variations",
    fixture: "Fixtures.component_assigns(\"forms\").error",
    fixtureDetails: "ordinary and multiple field errors plus long_string retention guidance",
    limitation: "does not verify the mounted focus lifecycle",
    variations: [
      { id: "one_error", componentId: "error-summary-story-single-one-error", role: "alert", name: "", state: "one error linked to Audit Action", fixture: "fixed Audit Action validation message", modifierClass: "tl-error-summary", elementTag: "DIV", errorSummary: { title: "There is a problem", errors: [{ target: "error-summary-story-single-one-error-audit-action", message: "Choose an Audit Action before continuing." }] } },
      { id: "multiple_errors", componentId: "error-summary-story-single-multiple-errors", role: "alert", name: "", state: "two field errors with a custom summary title", fixture: "Fixtures.component_assigns(\"forms\").error", modifierClass: "tl-error-summary", elementTag: "DIV", errorSummary: { title: "There is a problem with this filter", errors: [{ target: "error-summary-story-single-multiple-errors-audit-action", message: "Choose an Audit Action before continuing." }, { target: "error-summary-story-single-multiple-errors-retention-policy", message: "Choose a valid retention policy before confirming." }] } },
      { id: "long_error", componentId: "error-summary-story-single-long-error", role: "alert", name: "", state: "long retention error linked to its field", fixture: "Fixtures.sample(\"long_string\")", modifierClass: "tl-error-summary", elementTag: "DIV", errorSummary: { title: "Review the retention policy value", errors: [{ target: "error-summary-story-single-long-error-retention-policy", message: "Enter the policy name configured by your host. For the standard 90-day policy, enter support-history-90d." }] } },
    ],
  },
  {
    name: "Field Group",
    path: "/dev/storybook/components/forms/field_group",
    routeKey: "components/forms/field_group",
    productionSourcePath: "lib/threadline/operator_surface/ui/form.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Form.field_group/1",
    purpose: "Field Group component variations",
    fixture: "ReplyDock investigation fixture",
    fixtureDetails: "the Timeline search fields with the ReplyDock Request or job ID, Table and date range",
    limitation: "The preview fields can be edited locally and do not submit form data.",
    variations: [
      { id: "ordinary", componentId: "field-group-story-single-ordinary", role: "generic", name: "", state: "Timeline search fields grouped under their shared date context", fixture: "ReplyDock investigation fixture", modifierClass: "tl-filter-group", elementTag: "FIELDSET", fieldGroupLegend: "Search Timeline" },
      { id: "long_legend", componentId: "field-group-story-single-long-legend", role: "generic", name: "", state: "support incident search group label", fixture: "ReplyDock investigation fixture", modifierClass: "tl-filter-group", elementTag: "FIELDSET", fieldGroupLegend: "Search changes for a support incident (UTC)" },
    ],
  },
  {
    name: "Radio",
    path: "/dev/storybook/components/forms/radio",
    routeKey: "components/forms/radio",
    productionSourcePath: "lib/threadline/operator_surface/ui/form.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Form.radio/1",
    purpose: "Radio component variations",
    fixture: "Fixtures.component_assigns(\"forms\").radio",
    fixtureDetails: "ordinary export choices plus long and non-ASCII labels",
    limitation: "The static examples do not submit an export request.",
    variations: [
      { id: "selected", componentId: "radio-story-single-selected", role: "group", name: "Export format", state: "CSV selected", fixture: "CSV and NDJSON export options", modifierClass: "tl-radio-group", elementTag: "DIV", radioName: "export_format_selected", radioOptions: [{ label: "CSV", value: "CSV", id: "export_format_selected-CSV", checked: true }, { label: "NDJSON", value: "NDJSON", id: "export_format_selected-NDJSON", checked: false }] },
      { id: "unselected", componentId: "radio-story-single-unselected", role: "group", name: "Export format", state: "no export format selected", fixture: "CSV and NDJSON export options", modifierClass: "tl-radio-group", elementTag: "DIV", radioName: "export_format_unselected", radioOptions: [{ label: "CSV", value: "CSV", id: "export_format_unselected-CSV", checked: false }, { label: "NDJSON", value: "NDJSON", id: "export_format_unselected-NDJSON", checked: false }] },
      { id: "disabled", componentId: "radio-story-single-disabled", role: "group", name: "Export format", state: "selected export format with disabled options", fixture: "CSV and NDJSON export options", modifierClass: "tl-radio-group", elementTag: "DIV", radioName: "export_format_disabled", radioOptions: [{ label: "CSV", value: "CSV", id: "export_format_disabled-CSV", checked: true, disabled: true }, { label: "NDJSON", value: "NDJSON", id: "export_format_disabled-NDJSON", checked: false, disabled: true }] },
      { id: "long_labels", componentId: "radio-story-single-long-labels", role: "group", name: "Audit context", textIncludes: ["Ticket history and internal notes for compliance review", "Retours et remboursements, équipe de Montréal"], state: "long and non-ASCII radio labels", fixture: "Fixtures.sample(\"long_string\") and Fixtures.sample(\"non_ascii\")", modifierClass: "tl-radio-group", elementTag: "DIV", radioName: "audit_context_long_labels", radioOptions: [{ label: "Ticket history and internal notes for compliance review", value: "long-audit-context", id: "audit_context_long_labels-long-audit-context", checked: false }, { label: "Retours et remboursements, équipe de Montréal", value: "unicode-subject", id: "audit_context_long_labels-unicode-subject", checked: true }] },
    ],
  },
  {
    name: "Switch",
    path: "/dev/storybook/components/forms/switch",
    routeKey: "components/forms/switch",
    productionSourcePath: "lib/threadline/operator_surface/ui/form.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Form.switch/1",
    purpose: "Switch component variations",
    fixture: "Fixtures.component_assigns(\"forms\").switch and Fixtures.sample(\"disabled\")",
    fixtureDetails: "the Show stale Timeline entries switch in checked, unchecked, and reconnecting-disabled states",
    limitation: "The static examples do not update Timeline settings.",
    variations: [
      { id: "checked", componentId: "switch-story-single-checked", role: "switch", name: "Show stale Timeline entries", state: "checked native switch", fixture: "component_assigns(\"forms\").switch", modifierClass: "tl-checkbox tl-switch", elementTag: "INPUT", ariaChecked: true, formControl: { role: "switch", label: "Show stale Timeline entries", type: "checkbox", value: "true", checked: true, disabled: false } },
      { id: "unchecked", componentId: "switch-story-single-unchecked", role: "switch", name: "Show stale Timeline entries", state: "unchecked native switch", fixture: "component_assigns(\"forms\").switch", modifierClass: "tl-checkbox tl-switch", elementTag: "INPUT", ariaChecked: false, formControl: { role: "switch", label: "Show stale Timeline entries", type: "checkbox", value: "true", checked: false, disabled: false } },
      { id: "disabled", componentId: "switch-story-single-disabled", role: "switch", name: "Show stale Timeline entries", state: "checked switch disabled while reconnecting", fixture: "Fixtures.sample(\"disabled\")", modifierClass: "tl-checkbox tl-switch", elementTag: "INPUT", ariaChecked: true, formControl: { role: "switch", label: "Show stale Timeline entries", type: "checkbox", value: "true", checked: true, disabled: true } },
    ],
  },
  {
    name: "Combobox",
    path: "/dev/storybook/components/forms/combobox",
    routeKey: "components/forms/combobox",
    productionSourcePath: "lib/threadline/operator_surface/ui/form.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Form.combobox/1",
    purpose: "Combobox component variations",
    fixture: "Fixtures.component_assigns(\"forms\").combobox",
    fixtureDetails: "the current support operator value, an empty text value, and long/non-ASCII option labels",
    limitation: "These static examples do not select an option or read host data.",
    variations: [
      { id: "populated", componentId: "combobox-story-single-populated", role: "combobox", name: "Actor", state: "support operator value with two closed-list options", fixture: "component_assigns(\"forms\").combobox and existing actor options", modifierClass: "tl-control", elementTag: "INPUT", formControl: { role: "combobox", label: "Actor", value: "maya.chen@replydock.example" }, comboboxOptions: { listboxId: "combobox-story-single-populated-listbox", name: "actor", options: [{ label: "Maya Chen", value: "maya.chen@replydock.example" }, { label: "Retention worker", value: "system:retention" }] } },
      { id: "empty_value", componentId: "combobox-story-single-empty-value", role: "combobox", name: "Actor", state: "empty text value with the same closed list", fixture: "supported empty string plus existing actor options", modifierClass: "tl-control", elementTag: "INPUT", formControl: { role: "combobox", label: "Actor", value: "" }, comboboxOptions: { listboxId: "combobox-story-single-empty-value-listbox", name: "actor", options: [{ label: "Maya Chen", value: "maya.chen@replydock.example" }, { label: "Retention worker", value: "system:retention" }] } },
      { id: "long_options", componentId: "combobox-story-single-long-options", role: "combobox", name: "Actor", state: "closed list with long and non-ASCII option labels", fixture: "Fixtures.sample(\"long_string\") and Fixtures.sample(\"non_ascii\")", modifierClass: "tl-control", elementTag: "INPUT", formControl: { role: "combobox", label: "Actor", value: "" }, comboboxOptions: { listboxId: "combobox-story-single-long-options-listbox", name: "actor", options: [{ label: "Maya Chen (North America support and carrier escalations)", value: "maya.chen@replydock.example" }, { label: "Élodie Martin (Retours et remboursements)", value: "elodie.martin@replydock.example" }] } },
    ],
  },
  {
    name: "Data Table",
    path: "/dev/storybook/components/data/data_table",
    routeKey: "components/data/data_table",
    productionSourcePath: "lib/threadline/operator_surface/ui/data.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Data.data_table/1",
    purpose: "Data Table component variations",
    fixture: "Fixtures.sample(\"long_id\"), Fixtures.sample(\"non_ascii\"), Fixtures.sample(\"null_fields\"), and Fixtures.sample(\"timezone_boundary\")",
    fixtureDetails: "the same three ticket, reply, and export rows used by the former Data Display story",
    limitation: "These static rows do not query host data or establish mounted permissions.",
    variations: [
      { id: "one", componentId: "data-table-story-single-one", role: "table", name: "Audit Change records: one", state: "one recorded ticket update", fixture: "ReplyDock ticket #4521", modifierClass: "tl-table--responsive", elementTag: "TABLE", dataTable: { headers: dataTableHeaders, rows: [dataTableRows[1]] } },
      { id: "many", componentId: "data-table-story-single-many", role: "table", name: "Audit Change records: many", state: "reply insert and ticket update", fixture: "ReplyDock ticket #4521", modifierClass: "tl-table--responsive", elementTag: "TABLE", dataTable: { headers: dataTableHeaders, rows: dataTableRows } },
      { id: "zero", componentId: "data-table-story-single-zero", role: "table", name: "Audit Change records: zero", state: "zero rows", fixture: "empty list, no fabricated row", modifierClass: "tl-table--responsive", elementTag: "TABLE", dataTable: { headers: dataTableHeaders, rows: [] } },
      { id: "repeated_labels", componentId: "data-table-story-single-repeated-labels", role: "table", name: "Audit Change records: repeated labels", state: "25 imported replies with the same operation and distinct IDs", fixture: "Threadline.OperatorSurface.StressFixtures.by_id(\"state.many\")", modifierClass: "tl-table--responsive", elementTag: "TABLE", dataTable: { headers: ["Audit Change", "Operation", "Table", "Actor", "Captured at"], rows: [] }, repeatedLabels: { count: 25, operation: "Insert", firstIdentity: "766bbf9e-91c7-4850-bb31-d76231e247fe", lastIdentity: "7d9f6c72-df75-420f-934c-e2f357a0a61f" } },
      { id: "long_values", componentId: "data-table-story-single-long-values", role: "table", name: "Audit Change records: long values", state: "long reference and non-ASCII value", fixture: "ReplyDock reply with long and Unicode values", modifierClass: "tl-table--responsive", elementTag: "TABLE", dataTable: { headers: [...dataTableHeaders.slice(0, 2), "Request or job ID", ...dataTableHeaders.slice(2)], rows: [longDataTableRow] } },
      { id: "mixed_severity", componentId: "data-table-story-single-mixed-severity", role: "table", name: "Illustrative system checks by status", state: "different check statuses", fixture: "mixed_severity checks", modifierClass: "tl-table--responsive", elementTag: "TABLE", dataTable: { headers: ["Check", "Status", "Count"], rows: statusTableRows } },
      { id: "row_actions", componentId: "data-table-story-single-row-actions", role: "table", name: "Audit Change records: row actions", state: "a link for each row", fixture: "ReplyDock ticket #4521", modifierClass: "tl-table--responsive", elementTag: "TABLE", dataTable: { headers: [...dataTableHeaders, "Actions"], rows: dataTableRows.map((row) => ({ ...row, cells: [...row.cells, "View change"] })) } },
      { id: "default_density", componentId: "data-table-story-single-default-density", role: "table", name: "Audit Change records: default density", state: "default row spacing", fixture: "ReplyDock ticket #4521", modifierClass: "tl-table--responsive", elementTag: "TABLE", dataTable: { headers: dataTableHeaders, rows: dataTableRows } },
    ],
  },
  {
    name: "Data Panel",
    path: "/dev/storybook/components/data/data_panel",
    routeKey: "components/data/data_panel",
    productionSourcePath: "lib/threadline/operator_surface/ui/data.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Data.data_panel/1",
    purpose: "Data Panel component variations",
    fixture: "Fixtures.sample(\"pagination_boundary\") and Fixtures.sample(\"stale\")",
    fixtureDetails: "the fixed pager range and stale timestamp shown with separately rendered data states",
    limitation: "does not issue a database read, refresh a source, or establish mounted authorization.",
    variations: [
      { id: "populated", componentId: "data-panel-story-single-populated-region-ok", role: "generic", name: "", state: "populated region and pager", fixture: "fixed key/value data and pagination_boundary", modifierClass: "tl-data-panel__region", elementTag: "DIV", textIncludes: ["ticket.reopened", "maya.chen@replydock.example"], dataPanel: { state: "ok", hasData: true, hasPager: true } },
      { id: "loading", componentId: "data-panel-story-single-loading-region-loading", role: "generic", name: "", state: "loading with status and busy semantics", fixture: "loading state with a supplied but hidden data slot", modifierClass: "tl-data-panel__region", elementTag: "DIV", textIncludes: ["Loading audit changes…"], dataPanel: { state: "loading", hasData: false, hasPager: false, busy: true } },
      { id: "empty", componentId: "data-panel-story-single-empty-region-empty", role: "generic", name: "", state: "first-run empty state", fixture: "empty state with a supplied but hidden data slot", modifierClass: "tl-data-panel__region", elementTag: "DIV", textIncludes: ["No audit changes yet", "Audit changes appear after captured database transactions."], dataPanel: { state: "empty", hasData: false, hasPager: false } },
      { id: "error", componentId: "data-panel-story-single-error-region-error", role: "generic", name: "", state: "failed load alert", fixture: "error state with a supplied but hidden data slot", modifierClass: "tl-data-panel__region", elementTag: "DIV", textIncludes: ["Could not load audit data", "Retry. If it fails again, check your application's logs."], dataPanel: { state: "error", hasData: false, hasPager: false, alert: true } },
      { id: "stale", componentId: "data-panel-story-single-stale-region-ok", role: "generic", name: "", state: "stale timestamp with last-known data still visible", fixture: "stale.as_of plus fixed data and pagination boundary", modifierClass: "tl-data-panel__region", elementTag: "DIV", textIncludes: ["ticket.reopened", "maya.chen@replydock.example"], dataPanel: { state: "ok", hasData: true, hasPager: true, stale: "Could not refresh - showing last known audit data from 2026-06-27 01:12:00Z. Retry." } },
      { id: "no_data", componentId: "data-panel-story-single-no-data-region-no_data", role: "generic", name: "", state: "no matching changes", fixture: "filtered result set", modifierClass: "tl-data-panel__region", elementTag: "DIV", dataPanel: { state: "no_data", hasData: false, hasPager: false } },
      { id: "permission", componentId: "data-panel-story-single-permission-region-permission", role: "generic", name: "", state: "permission denied", fixture: "unauthorized data", modifierClass: "tl-data-panel__region", elementTag: "DIV", dataPanel: { state: "permission", hasData: false, hasPager: false } },
      { id: "unavailable", componentId: "data-panel-story-single-unavailable-region-unavailable", role: "generic", name: "", state: "source unavailable", fixture: "source down", modifierClass: "tl-data-panel__region", elementTag: "DIV", dataPanel: { state: "unavailable", hasData: false, hasPager: false } },
    ],
  },
  {
    name: "Stale Banner",
    path: "/dev/storybook/components/data/stale_banner",
    routeKey: "components/data/stale_banner",
    productionSourcePath: "lib/threadline/operator_surface/ui/data.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Data.stale_banner/1",
    purpose: "Stale Banner component variations",
    fixture: "Fixtures.sample(\"stale\") and Fixtures.sample(\"long_string\")",
    fixtureDetails: "the fixed stale timestamp, Timeline label, and complete long audit summary label",
    limitation: "This static warning does not report a live refresh or establish source freshness.",
    variations: [
      { id: "ordinary", componentId: "stale-banner-story-single-ordinary", role: "status", name: "", state: "last-known Timeline data with the fixed stale timestamp", fixture: "Fixtures.sample(\"stale\")", modifierClass: "tl-alert--warning", elementTag: "DIV", textIncludes: ["Could not refresh - showing last known Timeline entries", "2026-06-27 01:12:00Z", "Retry."] },
      { id: "long_object_label", componentId: "stale-banner-story-single-long-object-label", role: "status", name: "", state: "warning with the complete long object label", fixture: "Fixtures.sample(\"long_string\")", modifierClass: "tl-alert--warning", elementTag: "DIV", textIncludes: ["Could not refresh - showing last known ticket replies from the North America support inbox", "2026-06-27 01:12:00Z"] },
      { id: "no_timestamp", componentId: "stale-banner-story-single-no-timestamp", role: "status", name: "", state: "warning with no refresh time", fixture: "no refresh time", modifierClass: "tl-alert--warning", elementTag: "DIV", textIncludes: ["Could not refresh - showing last known audit data from the last successful refresh. Retry."] },
    ],
  },
  {
    name: "Coverage readiness",
    path: "/dev/storybook/sections/coverage_verdict",
    routeKey: "sections/coverage_verdict",
    productionSourcePath: "lib/threadline/operator_surface/live/coverage_live/components.ex",
    productionFunction: "Threadline.OperatorSurface.Live.CoverageLive.Components.coverage_verdict/1",
    purpose: "Coverage readiness section",
    fixture: "fixture.coverage-readiness-ordinary",
    fixtureDetails: "the fixed public schema snapshot with 3 covered, 0 needing a fix, 0 not covered, and 1 expected gap",
    limitation: "The preview does not inspect the host database or perform authorization, schema selection, refresh, or remediation.",
    variations: [
      { id: "tracked_ready", componentSelector: ".tl-coverage-verdict", role: "region", name: "Selected schema readiness", state: "tracked-ready verdict with exact table counts", fixture: "Fixtures.operations_coverage_readiness()", modifierClass: "tl-coverage-verdict--tracked-ready", elementTag: "SECTION", textIncludes: ["Ready", "Coverage for public", "Expected gaps"], coverageHeading: "Coverage for public", coverageCounts: [{ label: "Covered", value: "3" }, { label: "Needs a fix", value: "0" }, { label: "Not covered", value: "0" }, { label: "Expected gaps", value: "1" }] },
      { id: "ready", componentSelector: ".tl-coverage-verdict", role: "region", name: "Selected schema readiness", state: "complete coverage", fixture: "deterministic inspected schema", modifierClass: "tl-coverage-verdict--ready", elementTag: "SECTION", textIncludes: ["Ready", "Coverage for support"], coverageHeading: "Coverage for support", coverageCounts: [{ label: "Covered", value: "2" }, { label: "Needs a fix", value: "0" }, { label: "Not covered", value: "0" }, { label: "Expected gaps", value: "0" }] },
      { id: "not_ready", componentSelector: ".tl-coverage-verdict", role: "region", name: "Selected schema readiness", state: "table not covered", fixture: "deterministic inspected schema", modifierClass: "tl-coverage-verdict--not-ready", elementTag: "SECTION", textIncludes: ["Not ready", "Coverage for public", "Apply each fix outside Threadline, then select Check again."], coverageHeading: "Coverage for public", coverageCounts: [{ label: "Covered", value: "1" }, { label: "Needs a fix", value: "0" }, { label: "Not covered", value: "1" }, { label: "Expected gaps", value: "0" }] },
      { id: "needs_fix", componentSelector: ".tl-coverage-verdict", role: "region", name: "Selected schema readiness", state: "disabled capture trigger", fixture: "Fixtures.operations_coverage_disabled_trigger/2", modifierClass: "tl-coverage-verdict--not-ready", elementTag: "SECTION", textIncludes: ["Not ready", "Coverage for public", "Apply each fix outside Threadline, then select Check again."], coverageHeading: "Coverage for public", coverageCounts: [{ label: "Covered", value: "1" }, { label: "Needs a fix", value: "1" }, { label: "Not covered", value: "0" }, { label: "Expected gaps", value: "0" }] },
      { id: "empty", componentSelector: ".tl-coverage-verdict", role: "region", name: "Selected schema readiness", state: "inspected empty schema", fixture: "deterministic inspected schema", modifierClass: "tl-coverage-verdict--empty", elementTag: "SECTION", textIncludes: ["No tables found", "Schema support_archive has no tables to check. Choose another schema."] },
      { id: "warnings", componentSelector: ".tl-coverage-verdict", role: "region", name: "Selected schema readiness", state: "ready with a warning", fixture: "Fixtures.coverage_screen(:with_warning)", modifierClass: "tl-coverage-verdict--tracked-ready", elementTag: "SECTION", textIncludes: ["Ready", "Coverage for public", "1 table has a warning. It does not block Ready."], coverageHeading: "Coverage for public", coverageCounts: [{ label: "Covered", value: "6" }, { label: "Needs a fix", value: "0" }, { label: "Not covered", value: "0" }, { label: "Expected gaps", value: "1" }] },
      { id: "earlier_results", componentSelector: ".tl-coverage-verdict", role: "region", name: "Selected schema readiness", state: "failed check with the earlier result", fixture: "Fixtures.coverage_screen(:earlier_results)", modifierClass: "tl-coverage-verdict--unchecked", elementTag: "SECTION", textIncludes: ["Couldn't check", "Coverage for public"], coverageHeading: "Coverage for public", coverageCounts: [{ label: "Covered", value: "5" }, { label: "Needs a fix", value: "0" }, { label: "Not covered", value: "1" }, { label: "Expected gaps", value: "1" }] },
      { id: "long_schema", componentSelector: ".tl-coverage-verdict", role: "region", name: "Selected schema readiness", state: "long schema name", fixture: "Fixtures.coverage_screen(:long_schema)", modifierClass: "tl-coverage-verdict--ready", elementTag: "SECTION", textIncludes: ["Ready", "Coverage for replydock_support_archive_carrier_return_label_delivery_history"], coverageHeading: "Coverage for replydock_support_archive_carrier_return_label_delivery_history", coverageCounts: [{ label: "Covered", value: "2" }, { label: "Needs a fix", value: "0" }, { label: "Not covered", value: "0" }, { label: "Expected gaps", value: "0" }] },
    ],
  },
  {
    name: "Tabs",
    path: "/dev/storybook/components/page/tabs",
    routeKey: "components/page/tabs",
    productionSourcePath: "lib/threadline/operator_surface/ui/page.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Page.tabs/1",
    purpose: "Tabs component variations",
    fixture: "shared long_string sample",
    fixtureDetails: "existing Audit Action, Audit Change, and Actor tabs with a matching panel for each control",
    limitation: "Selection is a rendered state; these static examples do not establish mounted navigation or keyboard focus.",
    variations: [
      { id: "default", componentId: "tabs-story-single-default", role: "tablist", name: "Audit navigation", textIncludes: ["Audit Action", "Audit Change", "Actor"], state: "Audit Action selected", fixture: "Fixtures.sample(\"long_string\")", modifierClass: "tl-tabs", elementTag: "DIV", tabSemantics: [{ label: "Audit Action", id: "storybook-tab-action", controls: "storybook-panel-action", selected: true, panelText: "The first return label expired before the customer could print it. Maya Chen reopened ticket #4521 and requested a replacement from the carrier." }, { label: "Audit Change", id: "storybook-tab-change", controls: "storybook-panel-change", selected: false, panelText: "The recorded row changes belong to this Audit Transaction." }, { label: "Actor", id: "storybook-tab-actor", controls: "storybook-panel-actor", selected: false, panelText: "A support person initiated this action." }] },
      { id: "alternate_selected", componentId: "tabs-story-single-alternate-selected", role: "tablist", name: "Audit navigation", textIncludes: ["Audit Action", "Audit Change", "Actor"], state: "Audit Change selected", fixture: "fixed audit change panel context", modifierClass: "tl-tabs", elementTag: "DIV", tabSemantics: [{ label: "Audit Action", id: "storybook-tab-action-alternate", controls: "storybook-panel-action-alternate", selected: false, panelText: "Audit Action details." }, { label: "Audit Change", id: "storybook-tab-change-alternate", controls: "storybook-panel-change-alternate", selected: true, panelText: "The selected panel shows recorded row changes." }, { label: "Actor", id: "storybook-tab-actor-alternate", controls: "storybook-panel-actor-alternate", selected: false, panelText: "A support person initiated this action." }] },
      { id: "long_labels", componentId: "tabs-story-single-long-labels", role: "tablist", name: "Audit navigation", textIncludes: ["Audit Action context", "Audit Change history", "Actor and request context"], state: "long actor and request tab selected", fixture: "fixed long labels with matching panel context", modifierClass: "tl-tabs", elementTag: "DIV", tabSemantics: [{ label: "Audit Action context", id: "storybook-tab-action-long", controls: "storybook-panel-action-long", selected: false, panelText: "Audit Action context." }, { label: "Audit Change history", id: "storybook-tab-change-long", controls: "storybook-panel-change-long", selected: false, panelText: "Audit Change history." }, { label: "Actor and request context", id: "storybook-tab-actor-long", controls: "storybook-panel-actor-long", selected: true, panelText: "The selected panel shows the actor and request context." }] },
    ],
  },
  {
    name: "Segmented Control",
    path: "/dev/storybook/components/page/segmented_control",
    routeKey: "components/page/segmented_control",
    productionSourcePath: "lib/threadline/operator_surface/ui/page.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Page.segmented_control/1",
    purpose: "Segmented Control component variations",
    fixture: "Actor activity windows",
    fixtureDetails: "1h, 24h, 7d and 30d window options",
    limitation: "Selections are local to each preview and do not change application settings.",
    variations: [
      { id: "default", componentId: "segmented-control-story-single-default", role: "group", name: "Actor activity window", textIncludes: ["1h", "24h", "7d", "30d"], state: "24h selected", fixture: "Actor activity windows", modifierClass: "tl-segmented-control", elementTag: "DIV", segmentStates: [{ label: "1h", pressed: false }, { label: "24h", pressed: true }, { label: "7d", pressed: false }, { label: "30d", pressed: false }] },
      { id: "alternate_selected", componentId: "segmented-control-story-single-alternate-selected", role: "group", name: "Actor activity window", textIncludes: ["1h", "24h", "7d", "30d"], state: "7d selected", fixture: "Actor activity windows", modifierClass: "tl-segmented-control", elementTag: "DIV", segmentStates: [{ label: "1h", pressed: false }, { label: "24h", pressed: false }, { label: "7d", pressed: true }, { label: "30d", pressed: false }] },
      { id: "long_labels", componentId: "segmented-control-story-single-long-labels", role: "group", name: "Actor activity window", textIncludes: ["Past 1 hour", "Past 24 hours", "Past 7 days", "Past 30 days"], state: "Past 24 hours selected", fixture: "Actor activity windows", modifierClass: "tl-segmented-control", elementTag: "DIV", segmentStates: [{ label: "Past 1 hour", pressed: false }, { label: "Past 24 hours", pressed: true }, { label: "Past 7 days", pressed: false }, { label: "Past 30 days", pressed: false }] },
    ],
  },
  {
    name: "Toast",
    path: "/dev/storybook/components/overlays/toast",
    routeKey: "components/overlays/toast",
    productionSourcePath: "lib/threadline/operator_surface/ui/overlay.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Overlay.toast/1",
    purpose: "Toast component variations",
    fixture: "the two sentences the copy script writes",
    fixtureDetails: "the clipboard success and failure toasts, as the product raises them",
    limitation: "The previews are pinned open; on a mounted page each toast closes on its own after a copy.",
    variations: [
      { id: "success", componentSelector: ".tl-copy-toast", role: "status", name: "", state: "value copied", fixture: "clipboard confirmation words", modifierClass: "tl-toast--success", elementTag: "DIV", textIncludes: ["Copied to clipboard"] },
      { id: "error", componentSelector: ".tl-copy-toast", role: "alert", name: "", state: "copy refused by the browser", fixture: "clipboard failure words", modifierClass: "tl-toast--error", elementTag: "DIV", textIncludes: ["Copy failed. Select the value and copy it manually."] },
    ],
  },
  {
    name: "Reconnect Banner",
    path: "/dev/storybook/components/overlays/reconnect_banner",
    routeKey: "components/overlays/reconnect_banner",
    productionSourcePath: "lib/threadline/operator_surface/ui/overlay.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Overlay.reconnect_banner/1",
    purpose: "Reconnect Banner component variations",
    fixture: "Threadline lifecycle CSS selectors for disconnected and reconnecting states",
    fixtureDetails: "the actual disconnected and reconnecting copy from the production renderer",
    limitation: "The enclosing data-phx-main classes are static selector samples only. They do not represent a LiveView socket state, mounted host connection, or disabled host action.",
    variations: [
      { id: "disconnected", componentId: "reconnect-banner-story-single-disconnected", role: "status", name: "", state: "connection lost", fixture: "phx-error lifecycle selector", modifierClass: "tl-reconnect-banner", elementTag: "DIV", textIncludes: ["Connection lost.", "Data may be out of date. Actions are paused."], lifecycleClass: "phx-error", visibleMessage: ".tl-reconnect-banner__lost", hiddenMessage: ".tl-reconnect-banner__reconnecting" },
      { id: "reconnecting", componentId: "reconnect-banner-story-single-reconnecting", role: "status", name: "", state: "reconnecting", fixture: "phx-loading lifecycle selector", modifierClass: "tl-reconnect-banner", elementTag: "DIV", textIncludes: ["Reconnecting.", "Actions resume after the data refreshes."], lifecycleClass: "phx-loading", visibleMessage: ".tl-reconnect-banner__reconnecting", hiddenMessage: ".tl-reconnect-banner__lost" },
    ],
  },
  {
    name: "Tooltip",
    path: "/dev/storybook/components/overlays/tooltip",
    routeKey: "components/overlays/tooltip",
    productionSourcePath: "lib/threadline/operator_surface/ui/overlay.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Overlay.tooltip/1",
    purpose: "Tooltip component variations",
    fixture: "a reconnecting-source explanation and the shared long_string and non_ascii samples",
    fixtureDetails: "trigger association plus short, long and Unicode tooltip copy",
    limitation: "Help opens on hover or keyboard focus",
    variations: [
      { id: "closed", componentId: "tooltip-story-single-closed", role: "tooltip", name: "", textIncludes: ["Refresh is paused while the connection recovers."], state: "short help content rendered with its trigger association", fixture: "reconnecting-source copy", elementTag: "DIV", overlayInteraction: { kind: "tooltip", triggerName: "Refresh status", describedBy: "tooltip-story-single-closed" } },
      { id: "open_preview", componentId: "tooltip-story-single-open-preview", role: "tooltip", name: "", textIncludes: ["Open Timeline with the filters used for this export."], state: "hover help about the source search", fixture: "reconnecting-source copy", elementTag: "DIV", overlayInteraction: { kind: "tooltip", triggerName: "View in Timeline", describedBy: "tooltip-story-single-open-preview" } },
      { id: "pinned", componentId: "tooltip-story-single-pinned", role: "tooltip", name: "", textIncludes: ["Open Timeline with the filters used for this export."], state: "open tooltip for visual review", fixture: "source search help", elementTag: "DIV" },
      { id: "long_content", componentId: "tooltip-story-single-long-content", role: "tooltip", name: "", textIncludes: ["The first return label expired", "東京-42", "à 09:45"], state: "long and non-ASCII content rendered with the trigger association", fixture: "Fixtures.sample(\"long_string\") and Fixtures.sample(\"non_ascii\")", elementTag: "DIV", overlayInteraction: { kind: "tooltip", triggerName: "Audit context", describedBy: "tooltip-story-single-long-content" } },
    ],
  },
  {
    name: "Popover",
    path: "/dev/storybook/components/overlays/popover",
    routeKey: "components/overlays/popover",
    productionSourcePath: "lib/threadline/operator_surface/ui/overlay.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Overlay.popover/1",
    purpose: "Popover component variations",
    fixture: "retention policy metadata plus shared long_string and non_ascii samples",
    fixtureDetails: "separately anchored closed, openable policy and long-content previews",
    limitation: "These local examples do not establish mounted authorization",
    variations: [
      { id: "closed", componentId: "popover-story-single-closed", componentSelector: "#popover-story-single-closed", role: "dialog", name: "Inspect policy", state: "policy dialog starts closed", fixture: "retention.default", elementTag: "DIV", overlayInteraction: { kind: "popover", triggerName: "Inspect policy", expanded: false, open: false } },
      { id: "open_preview", componentId: "popover-story-single-open-preview", componentSelector: "#popover-story-single-open-preview", role: "dialog", name: "Retention details", state: "policy details opened by the production trigger", fixture: "retention.default", elementTag: "DIV", textIncludes: ["Audit records are eligible for pruning after 90 days."], overlayInteraction: { kind: "popover", triggerName: "Retention details", expanded: true, open: true } },
      { id: "long_content", componentId: "popover-story-single-long-content", componentSelector: "#popover-story-single-long-content", role: "dialog", name: "Inspect long policy context", state: "long and non-ASCII content in the opened policy dialog", fixture: "Fixtures.sample(\"long_string\") and Fixtures.sample(\"non_ascii\")", elementTag: "DIV", textIncludes: ["The first return label expired", "東京-42", "à 09:45"], overlayInteraction: { kind: "popover", triggerName: "Inspect long policy context", expanded: true, open: true } },
    ],
  },
  {
    name: "Dropdown",
    path: "/dev/storybook/components/overlays/dropdown",
    routeKey: "components/overlays/dropdown",
    productionSourcePath: "lib/threadline/operator_surface/ui/overlay.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Overlay.dropdown/1",
    purpose: "Dropdown component variations",
    fixture: "export format choices and a long Timeline action",
    fixtureDetails: "enabled choices and unavailable choices",
    limitation: "Choosing a format dismisses the preview menu.",
    variations: [
      { id: "closed", componentId: "dropdown-story-single-closed-menu", componentSelector: "#dropdown-story-single-closed-menu", role: "menu", name: "Export actions", state: "unavailable export formats", fixture: "disabled CSV and NDJSON export samples", elementTag: "DIV", overlayInteraction: { kind: "dropdown", triggerName: "Export actions", expanded: true, open: true }, menuItems: ["Download CSV", "Download NDJSON"] },
      { id: "open_preview", componentId: "dropdown-story-single-open-preview-menu", componentSelector: "#dropdown-story-single-open-preview-menu", role: "menu", name: "Export", state: "open menu with both export choices", fixture: "CSV and NDJSON export samples", elementTag: "DIV", overlayInteraction: { kind: "dropdown", triggerName: "Export", expanded: true, open: true }, menuItems: ["Download CSV", "Download NDJSON"] },
      { id: "long_content", componentId: "dropdown-story-single-long-content-menu", componentSelector: "#dropdown-story-single-long-content-menu", role: "menu", name: "Export actions", state: "open menu with a wrapping action label", fixture: "long Timeline action", elementTag: "DIV", overlayInteraction: { kind: "dropdown", triggerName: "Export actions", expanded: true, open: true }, menuItems: ["Reopen the Timeline search used for this export"] },
      { id: "disabled", componentId: "dropdown-story-single-disabled-button", role: "button", name: "Export actions", state: "reconnecting stops the trigger from opening", fixture: "disabled export menu trigger", elementTag: "BUTTON", disabled: true },
    ],
  },
  {
    name: "Accordion",
    path: "/dev/storybook/components/overlays/accordion",
    routeKey: "components/overlays/accordion",
    productionSourcePath: "lib/threadline/operator_surface/ui/overlay.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Overlay.accordion/1",
    purpose: "Accordion component variations",
    fixture: "Audit Action context and the shared long_string sample",
    fixtureDetails: "collapsed and expanded detail regions plus a long trigger title",
    limitation: "The local preview shows the component's disclosure behavior; it does not establish persisted host state or mounted navigation.",
    variations: [
      { id: "multiple_sections", componentId: "accordion-story-stack", componentSelector: "#accordion-story-stack", role: "group", name: "Audit event details", state: "three independently expandable sections", fixture: "ReplyDock ticket reopened", elementTag: "DIV", accordionSections: ["Action", "Request", "Changes"] },
      { id: "collapsed", componentId: "accordion-story-single-collapsed-content", componentSelector: "#accordion-story-single-collapsed-content", role: "region", name: "Action details", state: "detail region starts collapsed", fixture: "fixed Audit Action context", elementTag: "DIV", overlayInteraction: { kind: "accordion", triggerName: "Action details", expanded: false, open: false } },
      { id: "expanded", componentId: "accordion-story-single-expanded-content", componentSelector: "#accordion-story-single-expanded-content", role: "region", name: "Request details", state: "detail region is expanded", fixture: "fixed Audit Action context", elementTag: "DIV", textIncludes: ["Maya Chen reopened ticket #4521 in ReplyDock."], overlayInteraction: { kind: "accordion", triggerName: "Request details", expanded: true, open: true } },
      { id: "long_title", componentId: "accordion-story-single-long-title-content", componentSelector: "#accordion-story-single-long-title-content", role: "region", name: "The first return label expired before the customer could print it. Maya Chen reopened ticket #4521 and requested a replacement from the carrier.", state: "expanded region with a long trigger title", fixture: "Fixtures.sample(\"long_string\")", elementTag: "DIV", textIncludes: ["complete long Audit Action context"], overlayInteraction: { kind: "accordion", triggerName: "The first return label expired before the customer could print it. Maya Chen reopened ticket #4521 and requested a replacement from the carrier.", expanded: true, open: true } },
    ],
  },
  {
    name: "Modal",
    path: "/dev/storybook/components/overlays/modal",
    routeKey: "components/overlays/modal",
    productionSourcePath: "lib/threadline/operator_surface/ui/overlay.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Overlay.modal/1",
    purpose: "Destructive confirmation modal",
    fixture: "long_id audit reference from the Threadline sample fixtures",
    fixtureDetails: "three primitive states: standard dialog, long content, and a confirmation error",
    limitation: "The mounted retention route owns authorization and deletion.",
    variations: [
      { id: "default", componentSelector: ".tl-modal-container", role: "dialog", name: "Prune retention window permanently?", state: "standard dialog opened by its local preview trigger", fixture: "Fixtures.sample(\"long_id\")", elementTag: "DIV", textIncludes: ["Permanently remove audit records older than the configured retention window.", "Prune records permanently"], formControl: { role: "textbox", label: "Type default to confirm", value: "" }, overlayInteraction: { kind: "modal", triggerName: "Open standard dialog", open: true } },
      { id: "long_content", componentSelector: ".tl-modal-container", role: "dialog", name: "Review long audit context before pruning", state: "open dialog with complete long audit context", fixture: "Fixtures.sample(\"long_string\") and Fixtures.sample(\"long_id\")", elementTag: "DIV", textIncludes: ["The first return label expired", "replacement from the carrier."], formControl: { role: "textbox", label: "Type default to confirm", value: "" }, overlayInteraction: { kind: "modal", triggerName: "Open long dialog", open: true } },
      { id: "confirmation_error", componentSelector: ".tl-modal-container", role: "dialog", name: "Prune retention window permanently?", state: "open dialog with a confirmation mismatch", fixture: "Fixtures.sample(\"long_id\")", elementTag: "DIV", textIncludes: ["The confirmation does not match. Type default to continue."], formControl: { role: "textbox", label: "Type default to confirm", value: "wrong" }, overlayInteraction: { kind: "modal", triggerName: "Open dialog with error", open: true } },
    ],
  },
  {
    name: "Drawer",
    path: "/dev/storybook/components/overlays/drawer",
    routeKey: "components/overlays/drawer",
    productionSourcePath: "lib/threadline/operator_surface/ui/overlay.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Overlay.drawer/1",
    purpose: "Audit action filter drawer",
    fixture: "the representative audit action value ticket.reopened",
    fixtureDetails: "default filter, long shared audit-context help text, and opening without animation",
    limitation: "Mounted route filtering remains with the host activity screen.",
    variations: [
      { id: "default", componentSelector: ".tl-drawer-container", role: "dialog", name: "Audit filter drawer", state: "default filter drawer opened by its local preview trigger", fixture: "ticket.reopened", elementTag: "DIV", textIncludes: ["Filter the activity list to matching audit actions."], formControl: { role: "textbox", label: "Audit Action", value: "ticket.reopened", helpText: "Use the full dot-separated action name.", helpId: "drawer-action-help" }, overlayInteraction: { kind: "drawer", triggerName: "Open audit filters", open: true } },
      { id: "long_content", componentSelector: ".tl-drawer-container", role: "dialog", name: "Audit filter drawer", state: "open drawer with complete long filter guidance", fixture: "Fixtures.sample(\"long_string\")", elementTag: "DIV", textIncludes: ["The first return label expired", "replacement from the carrier."], formControl: { role: "textbox", label: "Audit Action", value: "ticket.reopened", helpText: "The first return label expired before the customer could print it. Maya Chen reopened ticket #4521 and requested a replacement from the carrier.", helpId: "drawer-action-long-help" }, overlayInteraction: { kind: "drawer", triggerName: "Open long audit filters", open: true } },
      { id: "immediate_motion", componentSelector: ".tl-drawer-container", role: "dialog", name: "Audit filter drawer", state: "filter drawer that closes without the slide-out animation", fixture: "ticket.reopened", elementTag: "DIV", textIncludes: ["Filter the activity list to matching audit actions."], formControl: { role: "textbox", label: "Audit Action", value: "ticket.reopened", helpText: "Use the full dot-separated action name.", helpId: "drawer-action-immediate-help" }, overlayInteraction: { kind: "drawer", triggerName: "Open filters that close instantly", open: true } },
    ],
  },
] as const;
const overlayNativeDocumentation = {
  "/dev/storybook/components/overlays/modal": {
    purpose: "Destructive retention confirmation",
    provenance: "This example uses the long_id audit reference from the Threadline sample fixtures.",
    limitation: "The mounted retention route owns authorization and deletion.",
    variation: "Open the retention confirmation",
    note: "The destructive button is intentionally unbound. The production dialog manages focus while open; these local controls do not invoke the mounted retention action.",
  },
  "/dev/storybook/components/overlays/drawer": {
    purpose: "Audit action filter drawer",
    provenance: "This example uses the representative audit action value ticket.reopened.",
    limitation: "Mounted route filtering remains with the host activity screen.",
    variation: "Open the drawer to inspect the production filter field and local close controls.",
    note: "Apply filters and Cancel only close this preview; they do not filter host activity data.",
  },
} as const;
const pageStoryDocumentation = {
  "/dev/storybook/components/guides/actions_display_page": {
    purpose: "Actions, Display and Page component guide",
    provenance: "Each link opens its own focused production component story.",
    limitation: "Storybook documentation only. Static component previews do not establish mounted host routing or behavior.",
  },
  "/dev/storybook/components/guides/forms": {
    purpose: "Form component guide",
    provenance: "Each linked entry identifies its exact production form renderer and fixture.",
    limitation: "Storybook documentation only. The guide is documentation only; static component examples do not submit or validate host form data.",
  },
  "/dev/storybook/components/guides/data_display": {
    purpose: "Data Display component guide",
    provenance: "individual component stories use deterministic Storybook fixtures",
    limitation: "Storybook documentation only. Static previews do not query host data or establish mounted permissions, route behavior, pagination, or refresh.",
  },
  "/dev/storybook/components/guides/overlays": {
    purpose: "Overlay component directory",
    provenance: "deterministic Storybook content",
    limitation: "They do not establish mounted authorization, keyboard focus lifecycle, host routing, refresh, exports, or mutations.",
  },
  "/dev/storybook/screens/transactions/reply_and_close": {
    purpose: "Acme #4521 transaction excerpt",
    provenance: "fixture-manifest-ticket",
    limitation: "Static composition establishes no route, authorization, query, database, clipboard, focus or mutation behavior, and no human comprehension.",
  },
  [storybookRouteForSourceRef("catalog-acme-4521-investigation-flow")]: {
    purpose: "Investigate Acme ticket #4521",
    provenance: "scenario.acme-4521-investigation",
    limitation: "Static screens use deterministic fixtures; they do not exercise mounted navigation, authorization, or database reads.",
  },
  [storybookRouteForSourceRef("catalog-export-screen-ordinary")]: {
    purpose: "Ordinary Export history",
    provenance: "ThreadlinePhoenixWeb.Storybook.Fixtures.operations_exports(:ordinary)",
    limitation: "does not establish permissions, database results, downloads",
  },
  [storybookRouteForSourceRef("catalog-retention-screen-ordinary")]: {
    purpose: "Ordinary Retention history and estimate",
    provenance: "ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:ordinary)",
    limitation: "not a SQL result or recorded outcome",
  },
} as const;
const viewportWidths = [320, 375, 768];
const reportedViewportWidths = [320, 375, 768, 1280];
const coverageMountedEvidenceWidths = [375, 1280];
const coverageEvidenceWidths = [320, 375, 768, 1280];
const coverageMountedPath = "/audit/coverage?schema=public";
const dataTablePanelChecks = [
  { id: "data-panel-story-single-populated-region-ok", selector: "#data-panel-story-single-populated-region-ok", text: "ticket.reopened" },
  {
    id: "data-panel-story-single-loading-region-loading",
    selector: "#data-panel-story-single-loading-region-loading",
    text: "Loading audit changes…",
  },
  { id: "data-panel-story-single-empty-region-empty", selector: "#data-panel-story-single-empty-region-empty", text: "No audit changes yet" },
  {
    id: "data-panel-story-single-error-region-error",
    selector: "#data-panel-story-single-error-region-error",
    text: "Could not load audit data",
  },
  {
    id: "data-panel-story-single-stale-region-ok",
    selector: "#data-panel-story-single-stale-region-ok",
    // The stale notice renders above the region; the region keeps last-known data.
    text: "ticket.reopened",
  },
];
async function expectNoHorizontalOverflow(page: Page) {
  const overflow = await page.evaluate(() => {
    const root = document.documentElement;
    return root.scrollWidth - root.clientWidth;
  });

  expect(overflow).toBeLessThanOrEqual(1);
}

// Both preview wrappers render a `.threadline-ui` root: `threadline_preview`
// (component stories) and `operator_screen` (whole screens). Match the root, not
// the wrapper attribute, so either boundary satisfies the representative checks.
async function expectThreadlinePreview(page: Page, marker: string) {
  const preview = page.locator(".threadline-ui[data-tl-theme]").first();

  await expect(preview).toBeVisible();
  await expect(preview).toHaveAttribute("data-tl-theme", /^(dark|light|system|storybook)$/);
  await expect(preview).toContainText(marker);
  await expectNoHorizontalOverflow(page);
}

async function expectNativeStorybookDocumentation(page: Page, marker: string) {
  const guide = page.locator("[data-storybook-guide]");
  await expect(guide, marker).toBeVisible();
  await expect(guide.getByRole("link").first()).toBeVisible();
  await expect(page.locator("#psb-read-more")).toHaveCount(0);
  await expect(page.locator(".threadline-ui")).toHaveCount(0);
  await expectNoHorizontalOverflow(page);
}

async function expectRepresentativeStory(
  page: Page,
  story: { path: string; marker: string },
) {
  if (isDocumentationOnlyStory(story.path)) {
    await expectNativeStorybookDocumentation(page, story.marker);
    return;
  }

  if (userFlowStoryPaths.has(story.path)) {
    await expect(page.locator(".psb-user-flow").first()).toContainText(story.marker);
    await expectNoHorizontalOverflow(page);
    return;
  }

  await expectThreadlinePreview(page, story.marker);
}

async function expectResponsiveRepresentativeStory(
  page: Page,
  story: { path: string; marker: string },
) {
  if (isDocumentationOnlyStory(story.path)) {
    await expectNativeStorybookDocumentation(page, story.marker);
    return;
  }

  if (userFlowStoryPaths.has(story.path)) {
    await expect(page.locator(".psb-user-flow").first()).toContainText(story.marker);
    await expectNoHorizontalOverflow(page);
    return;
  }

  // PhoenixStorybook can hide an individual product preview in its compact shell.
  // Component-owned cases verify the rendered variation; this smoke checks that
  // the story remains present and the Storybook document fits the viewport.
  await expect(page.getByRole("heading").first()).toBeVisible();
  expect(await page.locator(".threadline-ui[data-tl-theme]").count()).toBeGreaterThan(0);
  await expectNoHorizontalOverflow(page);
}

async function inspectOverlayNativeDocumentation(page: Page, storyPath: keyof typeof overlayNativeDocumentation, requireBoundary: boolean) {
  const variationBlock = page.locator(".psb-variation-block").first();
  const variation = variationBlock.locator(".psb-variation-anchor-link");
  if (requireBoundary) {
    await expect(variation, storyPath).toBeVisible();
    await expect(variationBlock.locator(".psb-doc")).toHaveCount(0);
    await expect(page.locator("#psb-read-more")).toHaveCount(0);
  }
  const count = await variation.count();
  return {
    variation: {
      text: count === 1 ? await variation.innerText() : null,
      count,
      outsideThreadlineTheme: count === 1 && await variation.evaluate((element) => element.closest(".threadline-ui") === null),
    },
  };
}

async function inspectPageStoryDocumentation(page: Page, storyPath: keyof typeof pageStoryDocumentation) {
  const openPreviewModal = page.locator(".threadline-ui .tl-modal-container.tl-overlay-visible");
  if (await openPreviewModal.count()) {
    await page.keyboard.press("Escape");
    await expect(openPreviewModal).toBeHidden();
  }

  const caption = page.locator("#psb-story-live > div:first-child > div:nth-child(2)");
  await expect(caption, storyPath).toBeVisible();
  await expect(page.locator("#psb-read-more")).toHaveCount(0);
  const outsideThreadlineTheme = await caption.evaluate(element => element.closest(".threadline-ui") === null);
  expect(outsideThreadlineTheme).toBe(true);
  return { purpose: { text: await caption.innerText(), outsideThreadlineTheme } };
}

async function isNativeStoryDocumentation(locator: Locator) {
  return (await locator.count()) === 1 && locator.evaluate((element) => element.closest(".threadline-ui") === null);
}

async function runMisplacedDocumentationNegativeControl(page: Page) {
  const markerText = "Phase 259 misplaced Storybook documentation control";
  const preview = page.locator(".threadline-ui[data-tl-theme]").first();

  await preview.evaluate((root, text) => {
    const marker = document.createElement("p");
    marker.dataset.phase259BoundaryNegativeControl = "true";
    marker.textContent = text;
    root.append(marker);
  }, markerText);

  const injectedDocumentation = page.getByText(markerText, { exact: true });
  const acceptedAsNative = await isNativeStoryDocumentation(injectedDocumentation);
  expect(acceptedAsNative, "documentation injected into .threadline-ui must be rejected as native").toBe(false);

  return { markerText, acceptedAsNative, rejectedInsideProductPreview: true };
}

async function inspectVisibleStoryText(locator: Locator, expectedText: string) {
  const count = await locator.count();
  if (count !== 1) {
    return { count, textMatches: false, visible: false, renderedText: "", box: null, textRectCount: 0 };
  }

  return locator.evaluate((element, expected) => {
    const normalize = (value: string) => value.replace(/\s+/g, " ").trim();
    const renderedText = normalize((element as HTMLElement).innerText || element.textContent || "");
    const bounds = element.getBoundingClientRect();
    const range = document.createRange();
    range.selectNodeContents(element);
    const textRects = Array.from(range.getClientRects()).filter((rect) => rect.width > 0 && rect.height > 0);
    let visibleAncestors = true;

    for (let ancestor: Element | null = element; ancestor; ancestor = ancestor.parentElement) {
      const style = getComputedStyle(ancestor);
      if (style.display === "none" || ["hidden", "collapse"].includes(style.visibility) || Number(style.opacity) <= 0) {
        visibleAncestors = false;
        break;
      }
    }

    return {
      count: 1,
      textMatches: renderedText.includes(normalize(expected)),
      visible: visibleAncestors && bounds.width > 0 && bounds.height > 0 && textRects.length > 0,
      renderedText,
      box: { x: bounds.x, y: bounds.y, width: bounds.width, height: bounds.height },
      textRectCount: textRects.length,
    };
  }, expectedText);
}

async function assertRequiredStoryText(locator: Locator, expectedText: string, description: string) {
  const observation = await inspectVisibleStoryText(locator, expectedText);
  expect.soft(observation.count, `${description} must exist exactly once`).toBe(1);
  expect.soft(
    observation.textMatches && observation.visible && observation.textRectCount > 0,
    `${description} must contain visible rendered text: ${JSON.stringify(observation)}`,
  ).toBe(true);
  return observation;
}

async function runHiddenStoryTextNegativeControl(locator: Locator, expectedText: string) {
  if ((await locator.count()) !== 1) return { passed: false, reason: "target count was not one" };

  const previousStyle = await locator.evaluate((element) => ({
    display: (element as HTMLElement).style.getPropertyValue("display"),
    priority: (element as HTMLElement).style.getPropertyPriority("display"),
  }));

  try {
    await locator.evaluate((element) => (element as HTMLElement).style.setProperty("display", "none"));
    const hiddenObservation = await inspectVisibleStoryText(locator, expectedText);
    return { passed: !hiddenObservation.visible, hiddenObservation };
  } finally {
    await locator.evaluate((element, previous) => {
      const style = (element as HTMLElement).style;
      if (previous.display) style.setProperty("display", previous.display, previous.priority);
      else style.removeProperty("display");
    }, previousStyle);
  }
}

const storyRefsByPath = new Map<string, StorybookSourceRef[]>();
for (const reference of storybookContentSourceRefs) {
  if (!reference.path.endsWith(".story.exs")) continue;
  const refs = storyRefsByPath.get(reference.path) ?? [];
  refs.push(reference);
  storyRefsByPath.set(reference.path, refs);
}
const phase261CatalogStories = [...storyRefsByPath.entries()]
  .map(([sourcePath, sourceRefs]) => {
    const routeKey = storybookRouteForSourcePath(sourcePath);
    return {
      routeKey,
      path: `/dev/storybook/${routeKey}`,
      sourcePath,
      sourceRefs,
    };
  })
  .sort((left, right) => left.routeKey.localeCompare(right.routeKey));
const phase261CatalogStoryPaths = new Set(
  phase261CatalogStories.map((story) => story.path),
);

phase260FocusedStories = phase260FocusedStories.map((story) => {
  const catalogStory = phase261CatalogStories.find(
    (candidate) => candidate.routeKey === story.routeKey,
  );
  if (!catalogStory) throw new Error(`Missing canonical sourceRef for ${story.routeKey}`);
  return { ...story, sourcePath: catalogStory.sourcePath };
});

type EvidenceTarget = {
  phase: "local" | "257" | "258" | "259" | "260" | "261";
  state: string;
  runId: string;
  artifactRoot: string;
  artifactPrefix: string;
};
const phase257Directory = ".planning/phases/257-trust-and-brand-the-served-storybook-preview";
const phase259Directory = ".planning/phases/259-separate-storybook-notes-from-product-previews";
const phase258Directory = ".planning/phases/258-present-coverage-readiness-with-honest-evidence";
const phase260Directory = ".planning/phases/260-browse-individual-components-and-meaningful-variations";
const phase261Directory = ".planning/phases/261-navigate-named-groups-screens-and-user-flows";
const phase260FocusedStoryPaths = new Set([
  ...phase260FocusedStories.map((story) => story.path),
]);
const phase258NewSourcePaths = [
  "lib/threadline/operator_surface/live/coverage_live/components.ex",
  storybookSourceRef("operations-coverage-readiness").path,
  storybookSourceRef("catalog-path-examples-threadline-phoenix-storybook-groups-detail-header-story-exs").path,
  storybookSourceRef("catalog-transaction-screen-acme-4521-excerpt").path,
  storybookSourceRef("catalog-export-screen-ordinary").path,
  storybookSourceRef("catalog-retention-screen-ordinary").path,
];
const phase258SourceReceiptPaths = [
  "lib/threadline/operator_surface/live/coverage_live.ex",
  ...phase258NewSourcePaths,
  storybookSourceRef("operations-pure-fixtures").path,
  "examples/threadline_phoenix/e2e/support/operator-journey-inventory.json",
  "examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts",
  "examples/threadline_phoenix/e2e/tests/operator-coverage-readiness.spec.ts",
  "examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts",
  "examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts",
  "mix.lock",
  "examples/threadline_phoenix/mix.lock",
  "examples/threadline_phoenix/e2e/package-lock.json",
  "examples/threadline_phoenix/lib/threadline_phoenix_web/router.ex",
  storybookSourceRef("storybook-wrapper").path,
];
const phase259SourceReceiptPaths = [
  storybookSourceRef("catalog-path-examples-threadline-phoenix-storybook-components-guides-actions-display-page-story-exs").path,
  storybookSourceRef("catalog-path-examples-threadline-phoenix-storybook-components-guides-forms-story-exs").path,
  storybookSourceRef("catalog-path-examples-threadline-phoenix-storybook-components-guides-data-display-story-exs").path,
  storybookSourceRef("catalog-data-panel").path,
  storybookSourceRef("operations-coverage-readiness").path,
  storybookSourceRef("storybook-overlay-modal-owner").path,
  storybookSourceRef("storybook-overlay-drawer-owner").path,
  storybookSourceRef("storybook-wrapper").path,
  storybookSourceRef("operations-pure-fixtures").path,
  "lib/threadline/operator_surface/live/coverage_live/components.ex",
  "lib/threadline/operator_surface/ui/overlay.ex",
  "lib/threadline/operator_surface/style/08a_overlays.css",
  "lib/threadline/operator_surface/style/08b_feedback_motion.css",
  "lib/threadline/operator_surface/style/09_responsive.css",
  "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs",
  "examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts",
  "examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts",
  "examples/threadline_phoenix/e2e/support/operator-journey-inventory.json",
];

function sanitizedCaptureId(value: string, phase: string) {
  const sanitized = value.replace(/[^a-zA-Z0-9-]/g, "-").toLowerCase();
  if (!sanitized) throw new Error(`Phase ${phase} evidence requires a nonempty sanitized capture ID.`);
  return sanitized;
}

function phase259EvidenceTarget(): EvidenceTarget | null {
  const state = process.env.THREADLINE_PHASE259_CAPTURE_STATE;
  if (state === undefined) return null;
  if (!(state === "before" || state === "after")) {
    throw new Error("Phase 259 evidence requires THREADLINE_PHASE259_CAPTURE_STATE=before|after.");
  }
  const runId = sanitizedCaptureId(process.env.THREADLINE_PHASE259_CAPTURE_ID ?? "", "259");
  return {
    phase: "259",
    state,
    runId,
    artifactRoot: resolve(repositoryRoot, phase259Directory, "artifacts", state),
    artifactPrefix: `${phase259Directory}/artifacts/${state}`,
  };
}

function phase260EvidenceTarget(): EvidenceTarget | null {
  const state = process.env.THREADLINE_PHASE260_CAPTURE_STATE;
  if (state === undefined) return null;
  if (!(state === "before" || state === "after")) {
    throw new Error("Phase 260 evidence requires THREADLINE_PHASE260_CAPTURE_STATE=before|after.");
  }

  return {
    phase: "260",
    state,
    runId: sanitizedCaptureId(process.env.THREADLINE_PHASE260_CAPTURE_ID ?? "", "260"),
    artifactRoot: resolve(repositoryRoot, phase260Directory, "artifacts", state),
    artifactPrefix: `${phase260Directory}/artifacts/${state}`,
  };
}

function phase261EvidenceTarget(): EvidenceTarget | null {
  const state = process.env.THREADLINE_PHASE261_CAPTURE_STATE;
  if (state === undefined) return null;
  if (!(state === "before" || state === "after")) {
    throw new Error("Phase 261 evidence requires THREADLINE_PHASE261_CAPTURE_STATE=before|after.");
  }

  return {
    phase: "261",
    state,
    runId: sanitizedCaptureId(process.env.THREADLINE_PHASE261_CAPTURE_ID ?? "", "261"),
    artifactRoot: resolve(repositoryRoot, phase261Directory, "artifacts", state),
    artifactPrefix: `${phase261Directory}/artifacts/${state}`,
  };
}

function phase257EvidenceTarget(): EvidenceTarget | null {
  const state = process.env.THREADLINE_PHASE257_CAPTURE_STATE;
  if (!(state === "before" || state === "after")) return null;
  const runId = sanitizedCaptureId(process.env.THREADLINE_PHASE257_CAPTURE_ID ?? new Date().toISOString(), "257");
  return {
    phase: "257",
    state,
    runId,
    artifactRoot: resolve(repositoryRoot, phase257Directory, "artifacts", state),
    artifactPrefix: `${phase257Directory}/artifacts/${state}`,
  };
}

function phase258EvidenceTarget(): EvidenceTarget | null {
  const state = process.env.THREADLINE_PHASE258_CAPTURE_STATE;
  if (state === undefined) return null;
  const suppliedRunId = process.env.THREADLINE_PHASE258_CAPTURE_ID ?? "";
  if (!(state === "before" || state === "after")) {
    throw new Error("Phase 258 evidence requires THREADLINE_PHASE258_CAPTURE_STATE=before|after.");
  }
  const runId = sanitizedCaptureId(suppliedRunId, "258");

  return {
    phase: "258",
    state,
    runId,
    artifactRoot: resolve(repositoryRoot, phase258Directory, "artifacts", state),
    artifactPrefix: `${phase258Directory}/artifacts/${state}`,
  };
}

function localEvidenceTarget(testInfo: TestInfo): EvidenceTarget {
  const artifactRoot = testInfo.outputDir;
  const artifactPrefix = relative(repositoryRoot, artifactRoot).split(sep).join("/");
  return { phase: "local", state: "test-run", runId: "local", artifactRoot, artifactPrefix };
}

function isHistoricalCoverageBaseline(target: EvidenceTarget) {
  return target.state === "before";
}

function evidenceTargetForStory(testInfo: TestInfo, storyPath: string): EvidenceTarget {
  return (
    (phase261CatalogStoryPaths.has(storyPath) ? phase261EvidenceTarget() : null) ??
    (phase260FocusedStoryPaths.has(storyPath) ? phase260EvidenceTarget() : null) ??
    phase259EvidenceTarget() ??
    (storyPath === coverageStoryPath ? phase258EvidenceTarget() : null) ??
    phase257EvidenceTarget() ??
    localEvidenceTarget(testInfo)
  );
}
const orderedStyleSegments = [
  "01_tokens.css",
  "02_base_shell.css",
  "03_page_home.css",
  "04a_controls_fields.css",
  "04b_controls_buttons.css",
  "04c_controls_date_picker.css",
  "05_feedback.css",
  "06a_layout_primitives.css",
  "06b_layout_tables.css",
  "07a_find_primitives.css",
  "07b_detail_panels.css",
  "08a_overlays.css",
  "08b_feedback_motion.css",
  "09_responsive.css",
];
const reportedStorySourceIds = [
  "catalog-path-examples-threadline-phoenix-storybook-components-guides-data-display-story-exs",
  "catalog-data-panel",
  "catalog-path-examples-threadline-phoenix-storybook-components-guides-forms-story-exs",
  "catalog-path-examples-threadline-phoenix-storybook-components-guides-actions-display-page-story-exs",
  "catalog-path-examples-threadline-phoenix-storybook-groups-detail-header-story-exs",
  "catalog-export-screen-ordinary",
  "storybook-overlay-modal-owner",
  "storybook-overlay-drawer-owner",
  "storybook-overlay-directory",
  "catalog-transaction-screen-acme-4521-excerpt",
  "catalog-retention-screen-ordinary",
  "catalog-acme-4521-investigation-flow",
];
const reportedStorySources = reportedStorySourceIds.map((id) => storybookSourceRef(id).path);
const reportedStoryPaths = new Set([
  ...reportedStorySourceIds.map((id) => "/dev/storybook/" + storybookRouteForSourcePath(storybookSourceRef(id).path)),
  coverageStoryPath,
]);
const phase259PageStorySourceIds = [
  "catalog-path-examples-threadline-phoenix-storybook-components-guides-actions-display-page-story-exs",
  "catalog-path-examples-threadline-phoenix-storybook-components-guides-forms-story-exs",
  "catalog-path-examples-threadline-phoenix-storybook-components-guides-data-display-story-exs",
  "catalog-data-panel",
  "storybook-overlay-directory",
  "catalog-path-examples-threadline-phoenix-storybook-groups-detail-header-story-exs",
  "catalog-transaction-screen-acme-4521-excerpt",
  "catalog-export-screen-ordinary",
  "catalog-retention-screen-ordinary",
  "catalog-acme-4521-investigation-flow",
];
const phase259PageStoryPaths = new Set(
  phase259PageStorySourceIds.map((id) => "/dev/storybook/" + storybookRouteForSourcePath(storybookSourceRef(id).path)),
);
const approvedFontAssets = [
  {
    family: "Threadline Familjen Grotesk",
    weight: "400 700",
    file: "FamiljenGrotesk-normal-400-700.woff2",
  },
  {
    family: "Threadline Geist",
    weight: "400 700",
    file: "Geist-normal-400-700.woff2",
  },
  {
    family: "Threadline IBM Plex Mono",
    weight: "400",
    file: "IBMPlexMono-normal-400.woff2",
  },
  {
    family: "Threadline IBM Plex Mono",
    weight: "500",
    file: "IBMPlexMono-normal-500.woff2",
  },
];
const phase260SourcePaths = [
  ...storybookContentSourcePaths,
  storybookSourceRef("storybook-backend").path,
  storybookSourceRef("storybook-wrapper").path,
  storybookSourceRef("storybook-link-adapter").path,
  storybookSourceRef("operations-pure-fixtures").path,
  "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs",
  "lib/threadline/operator_surface/live/coverage_live/components.ex",
  "lib/threadline/operator_surface/ui/actions.ex",
  "lib/threadline/operator_surface/ui/data.ex",
  "lib/threadline/operator_surface/ui/display.ex",
  "lib/threadline/operator_surface/ui/form.ex",
  "lib/threadline/operator_surface/ui/overlay.ex",
  "lib/threadline/operator_surface/ui/page.ex",
];
const sourceReceiptPaths = [
  "brand/brand.json",
  "mix.exs",
  "examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex",
  "examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex",
  "examples/threadline_phoenix/lib/threadline_phoenix_web/router.ex",
  "examples/threadline_phoenix/e2e/run-e2e.sh",
  "examples/threadline_phoenix/e2e/playwright.config.ts",
  "examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts",
  "lib/threadline/operator_surface/style.ex",
  "lib/threadline/operator_surface/fonts.ex",
  ...orderedStyleSegments.map((file) => `lib/threadline/operator_surface/style/${file}`),
  ...reportedStorySources,
  ...phase260SourcePaths,
  ...approvedFontAssets.map((font) => `brand/assets/fonts/web/${font.file}`),
];

function sha256(bytes: Buffer | string) {
  return createHash("sha256").update(bytes).digest("hex");
}

function runCapture(command: string, args: string[], cwd = repositoryRoot) {
  const result = spawnSync(command, args, { cwd, encoding: "utf8" });

  return {
    exitCode: result.status,
    stdout: result.stdout?.trim() ?? "",
    stderr: result.stderr?.trim() ?? "",
    error: result.error?.message ?? null,
  };
}

function beginResourceCapture(page: Page) {
  const pending: Promise<Record<string, unknown>>[] = [];
  const listener = (response: Response) => {
    const resourceType = response.request().resourceType();
    if (!new Set(["stylesheet", "script", "font"]).has(resourceType)) return;

    pending.push(
      response
        .body()
        .then((body) => ({
          resourceType,
          url: response.url(),
          status: response.status(),
          bytes: body.byteLength,
          sha256: sha256(body),
        }))
        .catch((error: unknown) => ({
          resourceType,
          url: response.url(),
          status: response.status(),
          bodyError: error instanceof Error ? error.message : String(error),
        })),
    );
  };

  page.on("response", listener);

  return async () => {
    const resources = await Promise.all(pending);
    page.off("response", listener);
    return resources;
  };
}

function collectServingIdentity(page: Page, route: string, resources: Record<string, unknown>[]) {
  const baseUrl = process.env.E2E_BASE_URL ?? "";
  const parsedBase = baseUrl ? new URL(baseUrl) : null;
  const listener = parsedBase
    ? runCapture("lsof", ["-t", "-nP", `-iTCP:${parsedBase.port || 80}`, "-sTCP:LISTEN"])
    : { exitCode: null, stdout: "", stderr: "E2E_BASE_URL is unset", error: null };
  const pids = [...new Set(listener.stdout.split(/\s+/).filter(Boolean))];
  const pid = pids.length === 1 ? pids[0] : null;
  const commandResult = pid
    ? runCapture("lsof", ["+c", "0", "-a", "-p", pid, "-Fc"])
    : { exitCode: null, stdout: "", stderr: "one listener PID was not found", error: null };
  const cwdResult = pid
    ? runCapture("lsof", ["-a", "-p", pid, "-d", "cwd", "-Fn"])
    : { exitCode: null, stdout: "", stderr: "one listener PID was not found", error: null };
  const gitRoot = runCapture("git", ["rev-parse", "--show-toplevel"]);
  const revision = runCapture("git", ["rev-parse", "HEAD"]);
  const branch = runCapture("git", ["branch", "--show-current"]);
  const dirtyPaths = runCapture("git", ["status", "--porcelain", "--untracked-files=no"]);
  const sourceDigests = Object.fromEntries(
    sourceReceiptPaths.map((path) => [
      path,
      sha256(readFileSync(resolve(repositoryRoot, path))),
    ]),
  );

  return {
    route,
    baseUrl,
    expectedOrigin: parsedBase?.origin ?? null,
    actualUrl: page.url(),
    actualOrigin: page.url() ? new URL(page.url()).origin : null,
    listener: {
      port: parsedBase?.port ?? "",
      pids,
      commandExitCode: commandResult.exitCode,
      command: commandResult.stdout
        .split(/\r?\n/)
        .find((line) => line.startsWith("c"))
        ?.slice(1),
      commandError: (commandResult.error ?? commandResult.stderr) || null,
      cwdExitCode: cwdResult.exitCode,
      cwd: cwdResult.stdout
        .split(/\r?\n/)
        .find((line) => line.startsWith("n"))
        ?.slice(1),
      cwdError: (cwdResult.error ?? cwdResult.stderr) || null,
    },
    candidate: {
      expectedRepositoryRoot: repositoryRoot,
      actualRepositoryRoot: gitRoot.stdout,
      gitRootExitCode: gitRoot.exitCode,
      revision: revision.stdout,
      revisionExitCode: revision.exitCode,
      branch: branch.stdout,
      dirtyPaths: dirtyPaths.stdout
        .split(/\r?\n/)
        .filter(Boolean),
      sourceDigests,
      exampleRoot,
    },
    resources,
  };
}

function assertServingIdentity(identity: ReturnType<typeof collectServingIdentity>) {
  expect(identity.candidate.gitRootExitCode, "git must identify the candidate checkout").toBe(0);
  expect(identity.candidate.actualRepositoryRoot).toBe(identity.candidate.expectedRepositoryRoot);
  expect(identity.actualOrigin, "the browser must use the runner's effective origin").toBe(identity.expectedOrigin);
  expect(identity.actualUrl).toContain(identity.route);
  expect(identity.listener.pids, "the effective URL must have exactly one listener").toHaveLength(1);
  expect(identity.listener.command, "the listener must be the example BEAM VM").toContain("beam.smp");
  expect(identity.listener.cwd, "the listener cwd must be this example checkout").toBe(exampleRoot);
}

function collectPhase258SourceDigests(target: EvidenceTarget) {
  const digests = Object.fromEntries(
    phase258SourceReceiptPaths.map((path) => {
      const sourcePath = resolve(repositoryRoot, path);
      const present = existsSync(sourcePath);
      const expectedAbsentBefore = target.state === "before" && phase258NewSourcePaths.includes(path);

      if (expectedAbsentBefore) expect(present, `${path} must be absent from the mounted baseline`).toBe(false);
      if (target.state === "after" || !expectedAbsentBefore) {
        expect(present, `${path} must exist for the Phase 258 receipt`).toBe(true);
      }

      return [
        path,
        {
          status: present ? "present" : "absent",
          sha256: present ? sha256(readFileSync(sourcePath)) : null,
        },
      ];
    }),
  );

  return digests;
}

function collectPhase258ServingIdentity(
  page: Page,
  route: string,
  resources: Record<string, unknown>[],
  target: EvidenceTarget,
) {
  const servingIdentity = collectServingIdentity(page, route, resources);
  // Validate the live absolute checkout identity before storing portable paths.
  // Planning receipts are committed, so machine-specific home/worktree roots
  // should not be serialized into the tracked packet.
  assertServingIdentity(servingIdentity);
  const preStartup = {
    capturedAt: process.env.THREADLINE_PHASE258_PRESTART_CAPTURED_AT ?? null,
    repositoryRoot: process.env.THREADLINE_PHASE258_PRESTART_GIT_ROOT ?? null,
    revision: process.env.THREADLINE_PHASE258_PRESTART_GIT_REVISION ?? null,
    branch: process.env.THREADLINE_PHASE258_PRESTART_GIT_BRANCH ?? null,
  };

  expect(preStartup.capturedAt, "checkout identity must be captured before the browser runner starts the app").not.toBeNull();
  expect(preStartup.repositoryRoot).toBe(servingIdentity.candidate.actualRepositoryRoot);
  expect(preStartup.revision).toBe(servingIdentity.candidate.revision);
  expect(preStartup.branch).toBe(servingIdentity.candidate.branch);

  const portablePath = (path: string | undefined) => {
    if (!path) return path;
    if (!isAbsolute(path)) return path;
    const repoRelative = relative(repositoryRoot, path);
    return repoRelative ? repoRelative.split(sep).join("/") : ".";
  };

  const portableServingIdentity = {
    ...servingIdentity,
    listener: {
      ...servingIdentity.listener,
      cwd: portablePath(servingIdentity.listener.cwd),
    },
    candidate: {
      ...servingIdentity.candidate,
      expectedRepositoryRoot: ".",
      actualRepositoryRoot: ".",
      exampleRoot: "examples/threadline_phoenix",
    },
  };

  return {
    ...portableServingIdentity,
    phase258: {
      evidenceState: target.state,
      captureId: target.runId,
      preStartupCheckout: { ...preStartup, repositoryRoot: "." },
      sourceDigests: collectPhase258SourceDigests(target),
      comparisonLimits: [
        "The mounted baseline and static story use different routes, shells and data sources.",
        "Only the verdict content and recorded viewport/theme/zoom conditions are compared; the live database snapshot and static fixture are not matched.",
        "Managed headless browser chrome zoom is not observable and is not inferred from device scale.",
      ],
    },
  };
}

function collectPhase259ServingIdentity(
  page: Page,
  route: string,
  resources: Record<string, unknown>[],
  target: EvidenceTarget,
) {
  const servingIdentity = collectServingIdentity(page, route, resources);
  assertServingIdentity(servingIdentity);
  const sourceDigests = Object.fromEntries(
    phase259SourceReceiptPaths.map((path) => {
      const sourcePath = resolve(repositoryRoot, path);
      return [path, { present: existsSync(sourcePath), sha256: sha256(readFileSync(sourcePath)) }];
    }),
  );

  for (const [path, digest] of Object.entries(sourceDigests)) {
    expect((digest as { present: boolean; sha256: string }).present, `${path} must be covered by the Phase 259 receipt`).toBe(true);
    expect((digest as { present: boolean; sha256: string }).sha256, `${path} must have a source digest`).toMatch(/^[a-f0-9]{64}$/);
  }

  const portablePath = (path: string | undefined) => {
    if (!path) return path;
    if (!isAbsolute(path)) return path;
    const repoRelative = relative(repositoryRoot, path);
    return repoRelative ? repoRelative.split(sep).join("/") : ".";
  };

  const portableServingIdentity = {
    ...servingIdentity,
    listener: {
      ...servingIdentity.listener,
      cwd: portablePath(servingIdentity.listener.cwd),
    },
    candidate: {
      ...servingIdentity.candidate,
      expectedRepositoryRoot: ".",
      actualRepositoryRoot: ".",
      exampleRoot: "examples/threadline_phoenix",
    },
  };

  const limitations =
    route === coverageStoryPath
      ? [
          "The static Storybook fixture proves presentation and documentation only.",
          "Mounted Coverage retains authorization, schema selection, database reads, refresh and remediation ownership.",
          "Managed headless browser chrome zoom is not observable and is not inferred from device scale.",
        ]
      : [
          "The static Storybook story proves production component composition and local visibility controls only.",
          "Host routes retain real authorization, data operations and mounted focus lifecycle behavior.",
          "Managed headless browser chrome zoom is not observable and is not inferred from device scale.",
        ];

  return {
    ...portableServingIdentity,
    phase259: {
      captureState: target.state,
      captureId: target.runId,
      sourceDigests,
      sourceOwners: phase259SourceReceiptPaths,
      limitations,
    },
  };
}

function assertPhase259ServingIdentity(identity: ReturnType<typeof collectPhase259ServingIdentity>) {
  expect(identity.candidate.gitRootExitCode, "git must identify the candidate checkout").toBe(0);
  expect(identity.candidate.actualRepositoryRoot).toBe(".");
  expect(identity.candidate.expectedRepositoryRoot).toBe(".");
  expect(identity.actualOrigin, "the browser must use the runner's effective origin").toBe(identity.expectedOrigin);
  expect(identity.actualUrl).toContain(identity.route);
  expect(identity.listener.pids, "the effective URL must have exactly one listener").toHaveLength(1);
  expect(identity.listener.command, "the listener must be the example BEAM VM").toContain("beam.smp");
  expect(identity.listener.cwd, "the listener cwd must identify this example checkout").toBe("examples/threadline_phoenix");
  expect(identity.phase259.captureId).not.toBe("");
  expect(identity.phase259.sourceDigests).toBeDefined();
}

function assertPhase258ServingIdentity(identity: ReturnType<typeof collectPhase258ServingIdentity>) {
  expect(identity.candidate.gitRootExitCode, "git must identify the candidate checkout").toBe(0);
  expect(identity.candidate.actualRepositoryRoot).toBe(".");
  expect(identity.candidate.expectedRepositoryRoot).toBe(".");
  expect(identity.actualOrigin, "the browser must use the runner's effective origin").toBe(identity.expectedOrigin);
  expect(identity.actualUrl).toContain(identity.route);
  expect(identity.listener.pids, "the effective URL must have exactly one listener").toHaveLength(1);
  expect(identity.listener.command, "the listener must be the example BEAM VM").toContain("beam.smp");
  expect(identity.listener.cwd, "the listener cwd must identify this example checkout").toBe("examples/threadline_phoenix");
  expect(identity.phase258.captureId).not.toBe("");
  expect(identity.phase258.sourceDigests).toBeDefined();
}

async function collectServedInlineAssets(page: Page) {
  const localCss = orderedStyleSegments
    .map((file) => readFileSync(resolve(repositoryRoot, `lib/threadline/operator_surface/style/${file}`), "utf8"))
    .join("");
  const renderedPreviews = await page.locator(".threadline-ui[data-tl-theme]").evaluateAll((roots) =>
    roots.map((root) => ({
      theme: root.getAttribute("data-tl-theme"),
      styles: Array.from(root.querySelectorAll(":scope > style")).map((style) => style.textContent ?? ""),
    })),
  );
  const styleBlocks = renderedPreviews.flatMap((preview) =>
    preview.styles.map((css, index) => ({
      theme: preview.theme,
      index,
      bytes: Buffer.byteLength(css),
      sha256: sha256(css),
      containsThreadlineTokens: css.includes("--tl-color-bg"),
      containsFontFaces: css.includes("@font-face"),
      css,
    })),
  );
  const cssCopies = styleBlocks
    .filter((style) => style.containsThreadlineTokens)
    .map(({ theme, bytes, sha256: digest, css }) => ({
      theme,
      bytes,
      sha256: digest,
      exactLocalMatch: css === localCss,
    }));
  const fontFaces = styleBlocks.flatMap((style) =>
    [...style.css.matchAll(/@font-face\s*\{([^}]*)\}/gs)].map(([, block]) => {
      const family = block.match(/font-family:\s*"([^"]+)"/)?.[1] ?? "";
      const weight = block.match(/font-weight:\s*([^;]+);/)?.[1]?.trim() ?? "";
      const encoded = block.match(/url\("data:font\/woff2;base64,([^"]+)"\)/)?.[1] ?? "";
      const asset = approvedFontAssets.find((font) => font.family === family && font.weight === weight);
      const servedBytes = encoded ? Buffer.from(encoded, "base64") : Buffer.alloc(0);
      const localBytes = asset
        ? readFileSync(resolve(repositoryRoot, `brand/assets/fonts/web/${asset.file}`))
        : Buffer.alloc(0);

      return {
        theme: style.theme,
        family,
        weight,
        style: block.match(/font-style:\s*([^;]+);/)?.[1]?.trim() ?? "",
        display: block.match(/font-display:\s*([^;]+);/)?.[1]?.trim() ?? "",
        formatWoff2: block.includes('format("woff2")'),
        asset: asset?.file ?? null,
        servedSha256: sha256(servedBytes),
        localSha256: asset ? sha256(localBytes) : null,
        bytesMatch: Boolean(asset && servedBytes.equals(localBytes)),
      };
    }),
  );
  const uniqueFaces = new Map(fontFaces.map((face) => [`${face.family}:${face.weight}`, face]));

  return {
    threadlineThemes: renderedPreviews.map((preview) => preview.theme),
    styleBlocks: styleBlocks.map(({ css: _css, ...style }) => style),
    css: {
      declaredCascadeOrder: orderedStyleSegments,
      localSha256: sha256(localCss),
      copies: cssCopies,
      exactMatch: cssCopies.length > 0 && cssCopies.every((copy) => copy.exactLocalMatch),
    },
    fonts: {
      uniqueFaceCount: uniqueFaces.size,
      faces: fontFaces,
      allBytesMatch: fontFaces.length > 0 && fontFaces.every((face) => face.bytesMatch),
    },
  };
}

function assertServedInlineAssets(assets: Awaited<ReturnType<typeof collectServedInlineAssets>>) {
  expect.soft(assets.css.exactMatch, "each reported route must serve the declared Threadline CSS").toBe(true);
  expect.soft(assets.fonts.uniqueFaceCount, "each reported route must serve all four approved font faces").toBe(4);
  expect.soft(assets.fonts.allBytesMatch, "served fonts must match their approved WOFF2 bytes").toBe(true);
  for (const face of assets.fonts.faces) {
    expect.soft(face.style).toBe("normal");
    expect.soft(face.display).toBe("swap");
    expect.soft(face.formatWoff2).toBe(true);
  }
}

async function inspectPhase260VariationDocumentation(page: Page, story: (typeof phase260FocusedStories)[number]) {
  const readMore = page.locator("#psb-read-more");
  if (story.path === coverageStoryPath) {
    await expect(readMore).toBeVisible();
    expect(await readMore.evaluate((element) => element.closest(".threadline-ui"))).toBeNull();
  } else {
    await expect(readMore).toHaveCount(0);
  }
  const anchors = page.locator(".psb-variation-anchor-link");
  const outsideThreadlineTheme = (locator: Locator) =>
    locator.evaluate((element) => element.closest(".threadline-ui") === null);
  await expect(anchors).toHaveCount(story.variations.length);

  const variationAnchors = [];
  for (const [index, variation] of story.variations.entries()) {
    const anchor = anchors.nth(index);
    const description = (await anchor.innerText()).trim();
    const href = await anchor.getAttribute("href");
    expect(description, `variation ${variation.id} has a native description`).not.toBe("");
    expect(href, `variation ${variation.id} has a native deep link`).toMatch(/^#/);
    const targetId = decodeURIComponent(new URL(href ?? "", page.url()).hash.slice(1));
    const matchingTargets = await page.locator("[id]").evaluateAll(
      (elements, id) => elements.filter((element) => element.id === id).length,
      targetId,
    );
    expect(matchingTargets, `variation ${variation.id} anchor resolves to a rendered target`).toBe(1);

    const block = anchor.locator(
      "xpath=ancestor::*[contains(concat(' ', normalize-space(@class), ' '), ' psb-variation-block ')][1]",
    );
    await expect(block, `variation ${variation.id} is a separate native block`).toHaveCount(1);
    await expect(block.locator(".psb-doc")).toHaveCount(0);
    expect(await outsideThreadlineTheme(anchor), `variation ${variation.id} description stays in Storybook chrome`).toBe(true);
    variationAnchors.push({ id: variation.id, description, href, targetId });
  }

  return {
    purpose: story.purpose,
    fixtureProvenance: story.fixture,
    operationalLimit: story.limitation,
    nativeDocumentationOutsideProductPreview: true,
    variations: variationAnchors,
  };
}

async function inspectPhase260Viewport(
  page: Page,
  story: (typeof phase260FocusedStories)[number],
  width: number,
  isMobile = false,
) {
  await page.setViewportSize({ width, height: 900 });
  const viewportBounds = await page.locator("#psb-live-container").boundingBox();
  expect(viewportBounds!.x + viewportBounds!.width, "the Storybook workspace reaches the viewport edge").toBeCloseTo(width, 0);

  const componentProofs = [];
  for (const [variationIndex, variation] of story.variations.entries()) {
    const anchor = page.locator(".psb-variation-anchor-link").nth(variationIndex);
    const variationBlock = anchor.locator(
      "xpath=ancestor::*[contains(concat(' ', normalize-space(@class), ' '), ' psb-variation-block ')][1]",
    );

    if (story.routeKey === "components/display/badge") {
      const [preview, source] = await Promise.all([
        variationBlock.locator('[id$="-component"]').boundingBox(),
        variationBlock.locator('[id$="-code"]').boundingBox(),
      ]);
      if (width >= 1280) {
        expect(preview!.width / source!.width, "the badge canvas takes the golden-ratio share of the row").toBeCloseTo(1.618, 1);
      } else {
        expect(preview!.width, "the badge canvas fills the stacked row").toBeCloseTo(source!.width, 0);
      }
    }

    if ("overlayInteraction" in variation) {
      const interaction = variation.overlayInteraction;
      const trigger = variationBlock.getByRole("button", { name: interaction.triggerName, exact: true });
      await expect(trigger, `${variation.id} has its own production trigger`).toBeVisible();

      if (interaction.kind === "tooltip") {
        const tooltip = variationBlock.locator(`#${interaction.describedBy}`);
        await expect(trigger).toHaveAttribute("aria-describedby", interaction.describedBy);
        await expect(tooltip).toBeHidden();
        // Touch emulation does not apply CSS :hover; the tooltip is a pointer
        // affordance, so the mobile project verifies the closed state only.
        if (!isMobile) {
          await trigger.hover();
          await expect(tooltip).toBeVisible();
        }
      } else if (interaction.kind === "modal" || interaction.kind === "drawer") {
        const layer = variationBlock.locator(
          interaction.kind === "modal" ? ".tl-modal-container" : ".tl-drawer-container",
        );
        if (await layer.isVisible()) {
          await layer.getByRole("button", { name: "Cancel", exact: true }).click();
          await expect(layer, `${variation.id} local Cancel removes the previous viewport preview`).toHaveCount(0);
        }
        await expect(layer, `${variation.id} starts closed before its local trigger`).toHaveCount(0);
        if (interaction.open) {
          await trigger.click();
          await expect(variationBlock.getByRole("dialog", { name: variation.name, exact: true })).toBeVisible();
        }
      } else {
        if (interaction.kind === "popover") {
          await expect(trigger).toHaveAttribute("aria-controls", variation.componentId);
          await expect(trigger).toHaveAttribute("aria-haspopup", "dialog");
        } else if (interaction.kind === "dropdown") {
          await expect(trigger).toHaveAttribute("aria-haspopup", "menu");
        } else if (interaction.kind === "accordion") {
          await expect(trigger).toHaveAttribute("aria-controls", variation.componentId);
        }

        const initiallyExpanded = (await trigger.getAttribute("aria-expanded")) === "true";
        if (interaction.open && !initiallyExpanded) {
          const position = (element: HTMLElement) => [element.offsetLeft, element.offsetTop];
          const before = await trigger.evaluate(position);
          await trigger.click();
          await expect(trigger).toHaveAttribute("aria-expanded", "true");
          if (interaction.kind === "popover" || interaction.kind === "dropdown") {
            expect(await trigger.evaluate(position)).toEqual(before);
          }
        } else if (!interaction.open && initiallyExpanded) {
          await trigger.click();
          await expect(trigger).toHaveAttribute("aria-expanded", "false");
        }
        await expect(trigger).toHaveAttribute("aria-expanded", String(interaction.open));
      }
    }

    if ("absent" in variation && variation.absent) {
      await expect(variationBlock.locator(".threadline-ui")).toHaveCount(1);
      await expect(variationBlock.locator(".tl-pager"), `${variation.id} keeps the production zero-count omission`).toHaveCount(0);
      componentProofs.push({
        variationId: variation.id,
        componentId: null,
        role: null,
        accessibleName: null,
        renderedText: "",
        state: variation.state,
        fixture: variation.fixture,
        disabled: false,
        href: null,
        elementTag: null,
        modifierClass: null,
      });
      continue;
    }

    const component =
      "componentSelector" in variation
        ? variationBlock.locator(variation.componentSelector)
        : variationBlock.locator(`#${variation.componentId}`);
    let semantic = component;
    if ("componentSelector" in variation) {
      semantic = variationBlock.getByRole(variation.role, { name: variation.name, exact: true });
    } else if (
      variation.role === "button" ||
      variation.role === "link" ||
      (variation.role === "img" && variation.name !== "")
    ) {
      semantic = variationBlock.getByRole(variation.role, { name: variation.name, exact: true });
    }
    const closedModalOrDrawer =
      "overlayInteraction" in variation &&
      (variation.overlayInteraction.kind === "modal" || variation.overlayInteraction.kind === "drawer") &&
      !variation.overlayInteraction.open;
    if (closedModalOrDrawer) {
      await expect(component, `${variation.id} starts without mounting an overlay layer`).toHaveCount(0);
      await expect(semantic, `${variation.id} starts without a visible dialog`).toHaveCount(0);
      componentProofs.push({
        variationId: variation.id,
        componentId: null,
        role: variation.role,
        accessibleName: variation.name,
        renderedText: "",
        state: variation.state,
        fixture: variation.fixture,
        disabled: false,
        href: null,
        elementTag: null,
        modifierClass: null,
      });
      continue;
    }
    await expect(component, `${variation.id} has one component instance`).toHaveCount(1);
    const overlayVisible =
      !("overlayInteraction" in variation) ||
      variation.overlayInteraction.kind === "tooltip" ||
      variation.overlayInteraction.open;
    if (overlayVisible) await expect(semantic, `${variation.id} keeps its accessible name`).toHaveCount(1);
    else await expect(semantic, `${variation.id} remains closed before activation`).toHaveCount(0);
    const emptyResponsiveTable =
      "dataTable" in variation &&
      variation.dataTable.rows.length === 0 &&
      !("repeatedLabels" in variation) &&
      width < 1280;
    // A tooltip stays closed on touch: the hover step above is skipped there, so
    // it is attached but never becomes visible.
    const tooltipStaysClosedOnTouch =
      isMobile && "overlayInteraction" in variation && variation.overlayInteraction.kind === "tooltip";
    if (emptyResponsiveTable || !overlayVisible || tooltipStaysClosedOnTouch) {
      await expect(component).toBeAttached();
    } else await expect(semantic).toBeVisible();
    if ("componentId" in variation) await expect(component).toHaveAttribute("id", variation.componentId);
    if ("accordionSections" in variation) {
      const triggers = component.getByRole("button");
      await expect(triggers).toHaveText(variation.accordionSections);
      const action = triggers.nth(0);
      const request = triggers.nth(1);
      await action.click();
      await request.press("Enter");
      await expect(component.getByRole("region", { name: "Action" })).toBeVisible();
      await expect(component.getByRole("region", { name: "Request" })).toBeVisible();
      await expect(triggers.nth(2)).toHaveAttribute("aria-expanded", "false");
      await action.click();
      await expect(component.getByRole("region", { name: "Action" })).toHaveCount(0);
      await expect(component.getByRole("region", { name: "Request" })).toBeVisible();
      await request.click();
    }
    if ("textParts" in variation) {
      const children = component.locator(":scope > *");
      await expect(children).toHaveCount(variation.textParts.length);
      for (const [index, text] of variation.textParts.entries()) {
        await expect(children.nth(index)).toHaveText(text);
      }
    } else if ("text" in variation) {
      await expect(component).toHaveText(variation.text);
    }
    if ("textIncludes" in variation) {
      for (const text of variation.textIncludes) await expect(component).toContainText(text);
    }
    if ("overlayInteraction" in variation && variation.overlayInteraction.kind === "tooltip") {
      await expect(component).toHaveAttribute("role", "tooltip");
      await expect(component).toHaveAttribute("id", variation.overlayInteraction.describedBy);
      if (!tooltipStaysClosedOnTouch) await expect(component).toBeVisible();
    }
    if ("overlayInteraction" in variation && variation.overlayInteraction.kind === "popover") {
      await expect(component).toHaveAttribute("role", "dialog");
      await expect(component).toHaveAttribute("aria-labelledby", `${variation.componentId}-trigger`);
      if (variation.overlayInteraction.open) await expect(component).toBeVisible();
      else await expect(component).toBeHidden();
    }
    if ("overlayInteraction" in variation && variation.overlayInteraction.kind === "dropdown") {
      await expect(component).toHaveAttribute("role", "menu");
      await expect(component).toHaveAttribute("aria-labelledby", `${variation.componentId.replace(/-menu$/, "")}-button`);
      if (variation.overlayInteraction.open) {
        await expect(component).toBeVisible();
      }
      else await expect(component).toBeHidden();
      if ("menuItems" in variation) {
        const menuItems = component.locator('[role="menuitem"]');
        await expect(menuItems).toHaveCount(variation.menuItems.length);
        for (const [index, text] of variation.menuItems.entries()) {
          await expect(menuItems.nth(index)).toHaveText(text);
          if (variation.id === "closed") {
            await expect(menuItems.nth(index)).toHaveAttribute("aria-disabled", "true");
          } else {
            await expect(menuItems.nth(index)).toBeEnabled();
          }
          await expect(menuItems.nth(index)).not.toHaveAttribute("href");
        }
      }
    }
    if ("overlayInteraction" in variation && variation.overlayInteraction.kind === "accordion") {
      await expect(component).toHaveAttribute("role", "region");
      await expect(component).toHaveAttribute(
        "aria-labelledby",
        `${variation.componentId.replace(/-content$/, "")}-button`,
      );
      const trigger = variationBlock.getByRole("button", {
        name: variation.overlayInteraction.triggerName,
        exact: true,
      });
      await expect(trigger).toHaveAttribute("aria-expanded", String(variation.overlayInteraction.expanded));
      if (variation.overlayInteraction.open) await expect(component).toBeVisible();
      else await expect(component).toBeHidden();
    }
    if (
      "overlayInteraction" in variation &&
      (variation.overlayInteraction.kind === "modal" || variation.overlayInteraction.kind === "drawer")
    ) {
      const dialog = component.locator('[role="dialog"]');
      await expect(dialog).toHaveAttribute("aria-modal", "true");
      await expect(dialog.getByRole("heading", { name: variation.name, exact: true })).toBeVisible();
      const canvas = variationBlock.locator(".tl-storybook-contained-dialog");
      const canvasBox = (await canvas.boundingBox())!;
      const dialogBox = (await dialog.boundingBox())!;
      expect(dialogBox.x).toBeGreaterThanOrEqual(canvasBox.x - 1);
      expect(dialogBox.y).toBeGreaterThanOrEqual(canvasBox.y - 1);
      expect(dialogBox.x + dialogBox.width).toBeLessThanOrEqual(canvasBox.x + canvasBox.width + 1);
      expect(dialogBox.y + dialogBox.height).toBeLessThanOrEqual(canvasBox.y + canvasBox.height + 1);
    }
    if ("overlayInteraction" in variation && variation.overlayInteraction.kind !== "tooltip") {
      let panelBox = await component.boundingBox();
      if (variation.overlayInteraction.open) {
        try {
          await expect
            .poll(
              async () => {
                panelBox = await component.boundingBox();
                return panelBox;
              },
              { timeout: 2_000 },
            )
            .not.toBeNull();
        } catch (error) {
          const panelState = await component.evaluate((element) => {
            const panel = element as HTMLElement;
            const style = getComputedStyle(panel);
            const bounds = panel.getBoundingClientRect();
            const trigger = document.getElementById(panel.id.replace(/-menu$/, "-button"));
            return {
              id: panel.id,
              className: panel.className,
              display: style.display,
              visibility: style.visibility,
              opacity: style.opacity,
              width: bounds.width,
              height: bounds.height,
              triggerExpanded: trigger?.getAttribute("aria-expanded"),
              parentDisplay: panel.parentElement ? getComputedStyle(panel.parentElement).display : null,
            };
          });
          throw new Error(`${error instanceof Error ? error.message : String(error)}\nPanel state: ${JSON.stringify(panelState)}`);
        }
        expect(panelBox, `${variation.id} open panel has geometry at ${width}px`).not.toBeNull();
        expect(panelBox!.x, `${variation.id} stays within the viewport at ${width}px`).toBeGreaterThanOrEqual(-1);
        expect(panelBox!.x + panelBox!.width, `${variation.id} stays within the viewport at ${width}px`).toBeLessThanOrEqual(width + 1);
        const panelOverflow = await component.evaluate((element) => ({
          clientWidth: (element as HTMLElement).clientWidth,
          scrollWidth: (element as HTMLElement).scrollWidth,
        }));
        expect(panelOverflow.scrollWidth, `${variation.id} content fits its panel at ${width}px: ${JSON.stringify(panelOverflow)}`).toBeLessThanOrEqual(panelOverflow.clientWidth + 1);
      }
    }
    if ("codeText" in variation) {
      expect(await component.locator("code").textContent()).toBe(variation.codeText);
    }
    if ("inlineReferenceValue" in variation) {
      const copy = "copyLabel" in variation
        ? component.getByRole("button", { name: variation.copyLabel, exact: true })
        : component;
      await expect(copy).toHaveClass(/tl-ref__inline/);
      await expect(copy).toHaveAttribute("data-tl-copy", variation.inlineReferenceValue);
      await expect(variationBlock.locator(".tl-copy")).toHaveCount(0);
      await expect(variationBlock.locator(".tl-full-value")).toHaveCount("disclosedValue" in variation ? 1 : 0);
      await copy.press("Enter");
      const toast = variationBlock.locator(".tl-copy-toast.tl-toast--success");
      await expect(toast.getByRole("status").locator(".tl-toast__body")).toHaveText("Copied to clipboard");
      await expect(toast.locator(".tl-toast__icon")).toBeVisible();
      await expect.poll(() => page.evaluate(() => navigator.clipboard.readText())).toBe(variation.inlineReferenceValue);
      const canvas = variationBlock.locator('[id$="-component"]').first();
      const [toastBox, canvasBox] = await Promise.all([toast.boundingBox(), canvas.boundingBox()]);
      expect(toastBox!.x).toBeGreaterThanOrEqual(canvasBox!.x);
      expect(toastBox!.y).toBeGreaterThanOrEqual(canvasBox!.y);
      expect(toastBox!.x + toastBox!.width).toBeLessThanOrEqual(canvasBox!.x + canvasBox!.width + 1);
      expect(toastBox!.y + toastBox!.height).toBeLessThanOrEqual(canvasBox!.y + canvasBox!.height + 1);
    }
    if ("disclosedValue" in variation) {
      const details = variationBlock.locator(".tl-full-value");
      const summary = details.locator("summary");
      const code = details.locator("code");
      await expect(code).toBeHidden();
      await summary.press("Enter");
      await expect(code).toBeVisible();
      await expect(code).toHaveText(variation.disclosedValue);
      await summary.press("Space");
      await expect(code).toBeHidden();
    }
    if ("copyLabel" in variation) {
      await expect(component.getByRole("button", { name: variation.copyLabel, exact: true })).toBeVisible();
    }
    if ("fullValue" in variation) {
      await expect(variationBlock.locator(".tl-full-value summary")).toHaveText(
        "Show full long audit change reference",
      );
      await expect(variationBlock.locator(".tl-full-value code")).toHaveText(variation.fullValue);
    }
    if ("elementTag" in variation) {
      expect(await component.evaluate((element) => element.tagName.toLowerCase())).toBe(variation.elementTag.toLowerCase());
    }
    if ("labelTarget" in variation) {
      await expect(component).toHaveAttribute("for", variation.labelTarget);
      const target = variationBlock.locator(`#${variation.labelTarget}`);
      await expect(target).toHaveCount(1);
      await expect(target).toHaveAttribute("type", "text");
    }
    if ("describedControl" in variation) {
      await expect(component).toHaveAttribute("id", variation.componentId);
      const control = variationBlock.locator(`#${variation.describedControl}`);
      await expect(control).toHaveCount(1);
      await expect(control).toHaveAttribute("aria-describedby", variation.componentId);
    }
    if ("formControl" in variation) {
      const { formControl } = variation;
      const control = "role" in formControl
        ? variationBlock.getByRole(formControl.role, { name: formControl.label, exact: true })
        : variationBlock.getByLabel(formControl.label, { exact: true });
      if ("type" in variation.formControl) {
        await expect(control).toHaveAttribute("type", variation.formControl.type);
      }
      await expect(control).toHaveValue(variation.formControl.value);
      if ("datalist" in variation.formControl) {
        const { id, options } = variation.formControl.datalist;
        await expect(control).toHaveAttribute("list", id);
        expect(await variationBlock.locator(`datalist[id="${id}"] option`).evaluateAll((items) =>
          items.map((item) => (item as HTMLOptionElement).value),
        )).toEqual(options);
      }
      if ("checked" in variation.formControl) {
        if (variation.formControl.checked) await expect(control).toBeChecked();
        else await expect(control).not.toBeChecked();
      }
      if ("disabled" in variation.formControl) {
        if (variation.formControl.disabled) await expect(control).toBeDisabled();
        else await expect(control).toBeEnabled();
      }
      if ("describedBy" in variation.formControl) {
        if (variation.formControl.describedBy === null) {
          await expect(control).not.toHaveAttribute("aria-describedby");
        } else {
          await expect(control).toHaveAttribute("aria-describedby", variation.formControl.describedBy);
        }
      }
      if ("helpText" in variation.formControl) {
        const helpId =
          "helpId" in variation.formControl
            ? variation.formControl.helpId
            : "componentId" in variation
              ? `${variation.componentId}-help`
              : null;
        expect(helpId, `${variation.id} identifies the exact help-text owner`).not.toBeNull();
        await expect(variationBlock.locator(`#${helpId!}`)).toHaveText(variation.formControl.helpText);
      }
      if ("errorText" in variation.formControl) {
        await expect(variationBlock.locator(`#${variation.componentId}-error`)).toHaveText(
          variation.formControl.errorText,
        );
      }
    }
    if ("ariaChecked" in variation) {
      await expect(component).toHaveAttribute("aria-checked", String(variation.ariaChecked));
    }
    if ("comboboxOptions" in variation) {
      await expect(component).toHaveAttribute("aria-expanded", "false");
      await expect(component).toHaveAttribute("aria-haspopup", "listbox");
      await expect(component).toHaveAttribute("aria-controls", variation.comboboxOptions.listboxId);
      await expect(component).toHaveAttribute("aria-autocomplete", "list");
      const listbox = variationBlock.locator(`#${variation.comboboxOptions.listboxId}`);
      await expect(listbox).toHaveAttribute("role", "listbox");
      await expect(listbox).toHaveAttribute("aria-label", variation.comboboxOptions.name);
      await expect(listbox).toBeHidden();
      const options = listbox.locator('[role="option"]');
      await expect(options).toHaveCount(variation.comboboxOptions.options.length);
      for (const [index, option] of variation.comboboxOptions.options.entries()) {
        await expect(options.nth(index)).toHaveText(option.label);
        await expect(options.nth(index)).toHaveAttribute("data-value", option.value);
      }
      if (variation.id === "empty_value") {
        const choice = variation.comboboxOptions.options.at(-1)!;
        await component.fill(choice.label);
        await expect(listbox).toBeVisible();
        await expect(listbox.getByRole("option")).toHaveText([choice.label]);
        await component.press("ArrowDown");
        await expect(listbox.getByRole("option")).toHaveAttribute("aria-selected", "true");
        await component.press("Enter");
        await expect(component).toHaveValue(choice.value);
        await expect(listbox).toBeHidden();
        await component.fill("");
        await component.press("Escape");
      }
    }
    if ("dataTable" in variation) {
      await expect(component.locator("xpath=..")).toHaveClass(/tl-table-wrap/);
      await expect(component).toHaveAttribute("aria-label", variation.name);
      await expect(component.locator("tbody")).toHaveAttribute("id", `${variation.componentId}-body`);
      const headers = component.locator("thead th");
      await expect(headers).toHaveText(variation.dataTable.headers);
      const rows = component.locator("tbody > tr");
      if ("repeatedLabels" in variation) {
        await expect(rows, "the canonical dense fixture keeps its 25 rows").toHaveCount(variation.repeatedLabels.count);
        const identities = await rows.locator('td[data-label="Audit Change"]').allTextContents();
        const operations = (await rows.locator('td[data-label="Operation"]').allTextContents()).map((operation) => operation.trim());
        expect(new Set(identities).size, "repeated operation labels retain row identity").toBe(variation.repeatedLabels.count);
        expect(identities[0]).toBe(variation.repeatedLabels.firstIdentity);
        expect(identities.at(-1)).toBe(variation.repeatedLabels.lastIdentity);
        expect(operations).toEqual(Array(variation.repeatedLabels.count).fill(variation.repeatedLabels.operation));
      } else {
        await expect(rows).toHaveCount(variation.dataTable.rows.length);

        for (const [rowIndex, expectedRow] of variation.dataTable.rows.entries()) {
          const row = rows.nth(rowIndex);
          await expect(row).toHaveAttribute("id", `${variation.componentId}-${expectedRow.key}`);
          await expect(row).toHaveAttribute("data-status", expectedRow.status);
          const cells = row.locator("td");
          await expect(cells).toHaveCount(variation.dataTable.headers.length);

          for (const [cellIndex, expectedText] of expectedRow.cells.entries()) {
            const cell = cells.nth(cellIndex);
            await expect(cell).toHaveAttribute("data-label", variation.dataTable.headers[cellIndex]);
            await expect(cell).toHaveText(expectedText);
          }
        }
      }
    }
    if ("dataPanel" in variation) {
      await expect(component).toHaveAttribute("data-state", variation.dataPanel.state);
      const panel = component.locator(
        "xpath=ancestor::section[contains(concat(' ', normalize-space(@class), ' '), ' tl-data-panel ')][1]",
      );
      await expect(panel).toHaveCount(1);
      const dataContent = panel.locator(".tl-kv");
      const pager = panel.locator(".tl-data-panel__pager .tl-pager");
      if (variation.dataPanel.hasData) await expect(dataContent).toBeVisible();
      else await expect(dataContent).toHaveCount(0);
      if (variation.dataPanel.hasPager) await expect(pager).toBeVisible();
      else await expect(pager).toHaveCount(0);
      if ("busy" in variation.dataPanel) {
        await expect(component.getByRole("status")).toHaveAttribute("aria-busy", "true");
      }
      if (variation.dataPanel.state === "empty") await expect(component.getByRole("status")).toBeVisible();
      if ("alert" in variation.dataPanel) await expect(component.getByRole("alert")).toBeVisible();
      if ("stale" in variation.dataPanel) {
        await expect(panel.locator('.tl-alert--warning[role="status"]')).toHaveText(variation.dataPanel.stale);
      }
    }
    if ("coverageHeading" in variation) {
      await expect(component.locator(".tl-coverage-verdict__title")).toHaveText(variation.coverageHeading);
      const counts = component.locator(".tl-coverage-verdict__count");
      await expect(counts).toHaveCount(variation.coverageCounts.length);
      for (const [index, expected] of variation.coverageCounts.entries()) {
        const count = counts.nth(index);
        await expect(count.locator("dt")).toHaveText(expected.label);
        await expect(count.locator("dd")).toHaveText(expected.value);
      }
    }
    if ("errorSummary" in variation) {
      await expect(component).toHaveAttribute("aria-labelledby", `${variation.componentId}-title`);
      await expect(component).toHaveAttribute("tabindex", "-1");
      await expect(variationBlock.locator(`#${variation.componentId}-title`)).toHaveText(
        variation.errorSummary.title,
      );
      const links = component.getByRole("link");
      await expect(links).toHaveCount(variation.errorSummary.errors.length);
      for (const expected of variation.errorSummary.errors) {
        const link = component.getByRole("link", { name: expected.message, exact: true });
        await expect(link).toHaveAttribute("href", `#${expected.target}`);
        await expect(variationBlock.locator(`#${expected.target}`)).toHaveCount(1);
      }
    }
    if ("fieldGroupLegend" in variation) {
      const group = variationBlock.getByRole("group", {
        name: variation.fieldGroupLegend,
        exact: true,
      });
      await expect(group).toHaveAttribute("id", variation.componentId);
      // The group nests date-range fieldsets whose screen-reader legends are
      // also <legend> elements; the group's own legend is its first child.
      await expect(group.locator("legend").first()).toHaveText(variation.fieldGroupLegend);
      await expect(group.getByLabel("Request or job ID", { exact: true })).toHaveValue("req_4521_reply_and_close");
      const table = group.getByRole("combobox", { name: "Table", exact: true });
      const listId = `${variation.componentId}-audited-tables`;
      await expect(table).toHaveValue("ticket_replies");
      await expect(table).toHaveAttribute("list", listId);
      const options = await group.locator(`#${listId} option`).evaluateAll((items) =>
        items.map((item) => (item as HTMLOptionElement).value),
      );
      expect(options).toEqual(["ticket_replies", "tickets"]);
      const from = group.getByLabel("From (UTC)", { exact: true });
      const to = group.getByLabel("To (UTC)", { exact: true });
      await expect(from).toHaveValue("2026-05-26T14:00");
      await expect(from).toHaveAttribute("max", "2026-05-26T15:00");
      await expect(to).toHaveValue("2026-05-26T15:00");
      await expect(to).toHaveAttribute("min", "2026-05-26T14:00");
    }
    if ("radioOptions" in variation) {
      await expect(component).toHaveAttribute("aria-label", variation.name);
      const radios = component.getByRole("radio");
      await expect(radios).toHaveCount(variation.radioOptions.length);
      for (const option of variation.radioOptions) {
        const radio = component.getByRole("radio", { name: option.label, exact: true });
        await expect(radio).toHaveAttribute("id", option.id);
        await expect(radio).toHaveAttribute("name", variation.radioName);
        await expect(radio).toHaveValue(option.value);
        if (option.checked) await expect(radio).toBeChecked();
        else await expect(radio).not.toBeChecked();
        if ("disabled" in option && option.disabled) await expect(radio).toBeDisabled();
        else await expect(radio).toBeEnabled();
      }
    }
    if ("modifierClass" in variation) {
      expect(await component.getAttribute("class")).toContain(variation.modifierClass);
    }
    if (story.routeKey === "components/overlays/toast") {
      await expect(component.getByRole("button"), `${variation.id} has no control, as a clipboard toast has none`).toHaveCount(0);
      await expect
        .poll(
          () =>
            component.evaluate((element) => {
              const transform = getComputedStyle(element).transform;
              return transform === "none" ? 0 : Math.abs(new DOMMatrix(transform).m42);
            }),
          { message: `${variation.id} entrance transform settles before layout measurement` },
        )
        .toBeLessThan(0.5);
      const containment = await component.evaluate((element) => {
        const preview = element.closest<HTMLElement>(".tl-storybook-preview");
        const toastRect = element.getBoundingClientRect();
        const previewRect = preview?.getBoundingClientRect();
        return {
          position: getComputedStyle(element).position,
          toast: {
            left: toastRect.left,
            right: toastRect.right,
            top: toastRect.top,
            bottom: toastRect.bottom,
            width: toastRect.width,
          },
          preview: previewRect
            ? {
                left: previewRect.left,
                right: previewRect.right,
                top: previewRect.top,
                bottom: previewRect.bottom,
                width: previewRect.width,
              }
            : null,
        };
      });
      expect(containment.position, "the toast is anchored inside its local Storybook preview").toBe("absolute");
      expect(containment.preview).not.toBeNull();
      const bounds = JSON.stringify(containment);
      expect(containment.preview!.width, `Storybook preview has an available column width: ${bounds}`).toBeGreaterThan(0);
      expect(
        containment.toast.left,
        `toast stays inside its narrow preview: ${bounds}`,
      ).toBeGreaterThanOrEqual(containment.preview!.left - 1);
      expect(
        containment.toast.right,
        `toast stays inside its narrow preview: ${bounds}`,
      ).toBeLessThanOrEqual(containment.preview!.right + 1);
      expect(
        containment.toast.top,
        `toast stays inside its preview height: ${bounds}`,
      ).toBeGreaterThanOrEqual(containment.preview!.top - 1);
      expect(
        containment.toast.bottom,
        `toast stays inside its preview height: ${bounds}`,
      ).toBeLessThanOrEqual(containment.preview!.bottom + 1);
      expect(containment.preview!.right - containment.toast.right).toBeLessThan(32);
      expect(containment.preview!.bottom - containment.toast.bottom).toBeLessThan(32);
    }
    if ("lifecycleClass" in variation) {
      const lifecycleRoot = component.locator("xpath=ancestor::*[@data-phx-main][1]");
      await expect(lifecycleRoot).toHaveClass(new RegExp(`(?:^|\\s)${variation.lifecycleClass}(?:\\s|$)`));
      await expect(component.locator(variation.visibleMessage)).toBeVisible();
      await expect(component.locator(variation.hiddenMessage)).toBeHidden();
    }
    if (["alert", "search", "tablist", "group", "status"].includes(variation.role)) {
      const announcer = story.name === "Toast" ? component.locator(".tl-toast__message") : component;
      await expect(announcer).toHaveAttribute("role", variation.role);
    }
    if ("busy" in variation) {
      await expect(component).toHaveAttribute("aria-busy", "true");
    }
    if ("focusableHeading" in variation && variation.focusableHeading) {
      const heading = component.locator(".tl-empty__title");
      await expect(heading).toHaveText("You do not have access to this audit data");
      await expect(heading).toHaveAttribute("tabindex", "-1");
      expect((await heading.getAttribute("id"))?.length).toBeGreaterThan(0);
    }
    if ("capabilityText" in variation) {
      await expect(component.locator(".tl-empty__body code")).toHaveText(variation.capabilityText);
    }
    if ("buttonIcon" in variation && variation.buttonIcon) {
      const icon = component.locator(":scope > .tl-button__icon");
      await expect(icon).toHaveCount(1);
      await expect(icon).toHaveAttribute("aria-hidden", "true");
    }
    if ("decorativeIcon" in variation && variation.decorativeIcon) {
      const icon = component.locator(":scope > .tl-empty__icon");
      await expect(icon).toHaveCount(1);
      await expect(icon).toHaveAttribute("aria-hidden", "true");
      expect(await icon.locator("path").count()).toBeGreaterThan(0);
    }
    if ("tabSemantics" in variation) {
      const tabs = component.getByRole("tab");
      await expect(tabs).toHaveCount(variation.tabSemantics.length);
      for (const expected of variation.tabSemantics) {
        const tab = component.getByRole("tab", { name: expected.label, exact: true });
        await expect(tab).toHaveAttribute("id", expected.id);
        await expect(tab).toHaveAttribute("aria-controls", expected.controls);
        await expect(tab).toHaveAttribute("aria-selected", String(expected.selected));
        await expect(tab).toHaveAttribute("tabindex", expected.selected ? "0" : "-1");
        await expect(tab).not.toHaveAttribute("phx-click");

        const panel = page.locator(`#${expected.controls}`);
        await expect(panel, `${expected.label} has one matching panel`).toHaveCount(1);
        await expect(panel).toHaveAttribute("role", "tabpanel");
        await expect(panel).toHaveAttribute("aria-labelledby", expected.id);
        await expect(panel).toContainText(expected.panelText);
        if (expected.selected) await expect(panel).toBeVisible();
        else await expect(panel).toBeHidden();
      }
      const selectedIndex = variation.tabSemantics.findIndex((tab) => tab.selected);
      const nextIndex = (selectedIndex + 1) % variation.tabSemantics.length;
      await tabs.nth(selectedIndex).press("ArrowRight");
      await expect(tabs.nth(nextIndex)).toBeFocused();
      await expect(tabs.nth(nextIndex)).toHaveAttribute("aria-selected", "true");
      await expect(page.locator(`#${variation.tabSemantics[nextIndex].controls}`)).toBeVisible();
      await tabs.nth(selectedIndex).click();
    }
    if ("ariaDisabled" in variation) {
      await expect(component).toHaveAttribute("aria-disabled", String(variation.ariaDisabled));
    }
    if ("fieldValue" in variation && "fieldLabel" in variation) {
      await expect(component.getByRole("textbox", { name: variation.fieldLabel, exact: true })).toHaveValue(
        variation.fieldValue,
      );
    }
    if ("disabledChildren" in variation) {
      for (const child of variation.disabledChildren) {
        await expect(component.getByRole(child.role, { name: child.name, exact: true })).toBeDisabled();
      }
    }
    if ("segmentStates" in variation) {
      const buttons = component.getByRole("button");
      const allPressed = page.locator('.tl-segmented-control button[aria-pressed="true"]');
      const initialPressed = await allPressed.allTextContents();
      await expect(buttons).toHaveCount(variation.segmentStates.length);
      for (const expected of variation.segmentStates) {
        const button = component.getByRole("button", { name: expected.label, exact: true });
        await expect(button).toHaveAttribute("type", "button");
        await expect(button).toHaveAttribute("aria-pressed", String(expected.pressed));
      }
      const pressed = component.getByRole("button", { pressed: true });
      const selected = variation.segmentStates.findIndex((segment) => segment.pressed);
      const next = (selected + 1) % variation.segmentStates.length;
      const last = (selected + 2) % variation.segmentStates.length;

      await buttons.nth(next).click();
      await expect(pressed).toHaveText(variation.segmentStates[next].label);
      await expect(pressed).toHaveClass(/tl-segment--active/);
      const expectedPressed = [...initialPressed];
      expectedPressed[variationIndex] = variation.segmentStates[next].label;
      await expect(allPressed).toHaveText(expectedPressed);

      await buttons.nth(last).press("Space");
      await expect(pressed).toHaveText(variation.segmentStates[last].label);
      await buttons.nth(selected).press("Enter");
      await expect(pressed).toHaveText(variation.segmentStates[selected].label);
    }
    if (variation.role === "img") await expect(component).toHaveAttribute("alt", variation.name);
    if ("imageAlt" in variation) await expect(component).toHaveAttribute("alt", variation.imageAlt);
    if (variation.elementTag === "IMG") {
      await expect.poll(() => component.evaluate((element) => element instanceof HTMLImageElement && element.complete && element.naturalWidth > 0)).toBe(true);
    }
    if ("maxDimension" in variation) {
      const box = await component.boundingBox();
      expect(box, `${variation.id} has rendered dimensions`).not.toBeNull();
      expect(box!.width).toBeGreaterThan(0);
      expect(box!.height).toBeGreaterThan(0);
      expect(box!.width).toBeLessThanOrEqual(variation.maxDimension);
      expect(box!.height).toBeLessThanOrEqual(variation.maxDimension);
    }
    if ("href" in variation) {
      // Links either stay inside the preview as a fragment or point at another
      // Storybook story; the catalog never links off the documentation app.
      expect(variation.href, `${variation.id} stays inside Storybook`).toMatch(/^(#|\/dev\/storybook\/)/);
      await expect(component).toHaveAttribute("href", variation.href);
    }
    if ("disabled" in variation && variation.disabled) await expect(semantic).toBeDisabled();
    else if (variation.role === "button" || variation.role === "link") await expect(semantic).toBeEnabled();
    if (variation.role === "button") await expect(semantic).toHaveAttribute("type", "button");
    if ("contextRole" in variation) {
      const context = component.locator(`xpath=ancestor::*[@role="${variation.contextRole}"][1]`);
      await expect(context, `${variation.id} retains its surrounding status role`).toHaveCount(1);
      if ("contextText" in variation) await expect(context).toContainText(variation.contextText);
    } else if ("contextText" in variation) {
      const preview = variationBlock.locator(".threadline-ui[data-tl-theme]").first();
      await expect(preview).toContainText(variation.contextText);
    }
    if ("nestedButton" in variation) {
      const preview = variationBlock.locator(".threadline-ui[data-tl-theme]").first();
      await expect(preview.getByRole("button", { name: variation.nestedButton, exact: true })).toBeVisible();
    }
    if ("pagerButtons" in variation) {
      const buttons = component.getByRole("button");
      await expect(buttons, `${variation.id} renders only its declared pager directions`).toHaveCount(variation.pagerButtons.length);
      for (const button of variation.pagerButtons) {
        const control = component.getByRole("button", { name: button.name, exact: true });
        await expect(control).toBeVisible();
        if (button.disabled) await expect(control).toBeDisabled();
        else await expect(control).toBeEnabled();
      }
    }
    if ("tabs" in variation) {
      await expect(component).toHaveAttribute("role", "tablist");
      const preview = page.locator(".threadline-ui[data-tl-theme]").filter({ has: component }).first();
      for (const tab of variation.tabs) {
        const control = component.getByRole("tab", { name: tab.name, exact: true });
        await expect(control).toHaveAttribute("id", tab.id);
        await expect(control).toHaveAttribute("aria-controls", tab.panelId);
        await expect(control).toHaveAttribute("aria-selected", String(tab.selected));
        await expect(control).toHaveAttribute("tabindex", tab.selected ? "0" : "-1");
        const panel = preview.locator(`#${tab.panelId}`);
        await expect(panel).toHaveAttribute("role", "tabpanel");
        await expect(panel).toHaveAttribute("aria-labelledby", tab.id);
        if (tab.selected) {
          await expect(panel).toBeVisible();
          await expect(panel).toContainText(tab.panelText);
        } else {
          await expect(panel).toBeHidden();
        }
      }
    }
    if ("segments" in variation) {
      for (const segment of variation.segments) {
        const control = component.getByRole("button", { name: segment.name, exact: true });
        await expect(control).toHaveAttribute("aria-pressed", String(segment.selected));
        await expect(control).not.toHaveAttribute("phx-click");
      }
    }

    componentProofs.push({
      variationId: variation.id,
      componentId: "componentId" in variation ? variation.componentId : null,
      role: variation.role,
      accessibleName: variation.name || null,
      renderedText:
        "textParts" in variation
          ? variation.textParts.join(" ")
          : "text" in variation
            ? variation.text
            : "codeText" in variation
              ? variation.codeText
              : (await component.innerText()).trim(),
      state: variation.state,
      fixture: variation.fixture,
      disabled: "disabled" in variation ? Boolean(variation.disabled) : false,
      href: variation.role === "link" ? await semantic.getAttribute("href") : null,
      elementTag: "elementTag" in variation ? variation.elementTag : null,
      modifierClass: "modifierClass" in variation ? variation.modifierClass : null,
    });

    if (
      "overlayInteraction" in variation &&
      (variation.overlayInteraction.kind === "modal" || variation.overlayInteraction.kind === "drawer") &&
      variation.overlayInteraction.open
    ) {
      await component.getByRole("button", { name: "Cancel", exact: true }).click();
      await expect(component, `${variation.id} local Cancel closes the inspected preview`).toHaveCount(0);
    }
    if (
      "overlayInteraction" in variation &&
      variation.overlayInteraction.kind === "accordion" &&
      variation.overlayInteraction.open
    ) {
      const trigger = variationBlock.getByRole("button", {
        name: variation.overlayInteraction.triggerName,
        exact: true,
      });
      await trigger.click();
      await expect(trigger).toHaveAttribute("aria-expanded", "false");
      await expect(component, `${variation.id} production trigger closes its local region`).toBeHidden();
    }
  }

  await expectNoHorizontalOverflow(page);
  const viewport = await page.evaluate(() => ({
    width: window.innerWidth,
    height: window.innerHeight,
    deviceScaleFactor: window.devicePixelRatio,
    visualViewportScale: window.visualViewport?.scale ?? null,
    cssZoom: getComputedStyle(document.documentElement).zoom,
    browserChromeZoom: "not observable in the managed browser",
    documentWidth: document.documentElement.clientWidth,
    documentScrollWidth: document.documentElement.scrollWidth,
    horizontalOverflow: document.documentElement.scrollWidth - document.documentElement.clientWidth,
    productThemes: Array.from(document.querySelectorAll<HTMLElement>(".threadline-ui[data-tl-theme]"))
      .map((element) => element.dataset.tlTheme),
  }));
  expect(viewport.productThemes.length, "each native variation renders one product preview").toBe(story.variations.length);
  const expectedProductTheme = readFileSync(resolve(repositoryRoot, story.sourcePath), "utf8")
    .includes('theme_mode="storybook"') ? "storybook" : "dark";
  expect(viewport.productThemes.every((theme) => theme === expectedProductTheme)).toBe(true);

  return { viewport, components: componentProofs };
}

async function retainEvidence(
  testInfo: TestInfo,
  name: string,
  body: Buffer | string,
  contentType: string,
  target?: EvidenceTarget,
) {
  const destination = target ?? localEvidenceTarget(testInfo);
  const safeName = name.replace(/[^a-zA-Z0-9-]/g, "-").toLowerCase();
  const filename = `${destination.runId}-${safeName}`;
  const path = resolve(destination.artifactRoot, filename);
  mkdirSync(destination.artifactRoot, { recursive: true });
  writeFileSync(path, body, { flag: "wx" });
  await testInfo.attach(filename, { path, contentType });

  return `${destination.artifactPrefix}/${filename}`;
}

async function measureVisibleStoryContent(page: Page) {
  return page.evaluate(() => {
    const roots = Array.from(document.querySelectorAll<HTMLElement>(".threadline-ui[data-tl-theme]"));
    const selector = [
      ".tl-page__title",
      ".tl-page__lede",
      ".tl-detail-header__title",
      ".tl-kv__row",
      ".tl-secondary-ref",
      ".tl-code",
      ".tl-table-wrap",
      ".tl-data-table",
      ".tl-label",
      ".tl-control",
      ".tl-error",
      ".tl-alert",
      ".tl-modal",
      ".tl-coverage-verdict",
      ".tl-coverage-verdict__status",
      "h1",
      "h2",
      "h3",
      "p",
      "th",
      "td",
      "dt",
      "dd",
      "button",
      "a",
      "code",
      "[role=alert]",
      "[role=status]",
    ].join(",");
    const isClip = (value: string) => ["clip", "hidden", "auto", "scroll"].includes(value);
    const rect = (element: Element) => {
      const bounds = element.getBoundingClientRect();
      return {
        x: bounds.x,
        y: bounds.y,
        width: bounds.width,
        height: bounds.height,
        top: bounds.top,
        right: bounds.right,
        bottom: bounds.bottom,
        left: bounds.left,
      };
    };
    const targets = roots.flatMap((root) =>
      Array.from(root.querySelectorAll<HTMLElement>(selector))
        .filter((element) => !element.closest(".tl-sr-only"))
        .map((element) => {
        const style = getComputedStyle(element);
        const range = document.createRange();
        range.selectNodeContents(element);
        const textRects = Array.from(range.getClientRects()).map((bounds) => ({
          top: bounds.top,
          right: bounds.right,
          bottom: bounds.bottom,
          left: bounds.left,
          width: bounds.width,
          height: bounds.height,
        }));
        const clippingAncestors = [];

        for (
          let ancestor: HTMLElement | null = element;
          ancestor && root.contains(ancestor);
          ancestor = ancestor.parentElement
        ) {
          const ancestorStyle = getComputedStyle(ancestor);
          // Deliberate truncation is not unintentional clipping: reference IDs
          // render an abbreviated form (copyable in full) inside a clipped box.
          if (ancestorStyle.textOverflow === "ellipsis" || ancestor.classList.contains("tl-secondary-ref")) {
            continue;
          }
          const clipsX = isClip(ancestorStyle.overflowX);
          const clipsY = ["clip", "hidden"].includes(ancestorStyle.overflowY);
          if (!clipsX && !clipsY) continue;

          const ancestorRect = ancestor.getBoundingClientRect();
          const contentLeft = ancestorRect.left + ancestor.clientLeft;
          const contentTop = ancestorRect.top + ancestor.clientTop;
          const contentRight = contentLeft + ancestor.clientWidth;
          const contentBottom = contentTop + ancestor.clientHeight;
          const clipped = textRects.some(
            (textRect) =>
              (clipsX && (textRect.left < contentLeft - 1 || textRect.right > contentRight + 1)) ||
              (clipsY && (textRect.top < contentTop - 1 || textRect.bottom > contentBottom + 1)),
          );

          if (clipped) {
            clippingAncestors.push({
              className: typeof ancestor.className === "string" ? ancestor.className : "",
              id: ancestor.id || null,
              overflowX: ancestorStyle.overflowX,
              overflowY: ancestorStyle.overflowY,
              rect: rect(ancestor),
            });
          }
        }

        return {
          theme: root.getAttribute("data-tl-theme"),
          className: typeof element.className === "string" ? element.className : "",
          text: (element.innerText || element.textContent || "").trim().slice(0, 180),
          rect: rect(element),
          textRects,
          clippingAncestors,
          computed: {
            fontFamily: style.fontFamily,
            fontSize: style.fontSize,
            fontWeight: style.fontWeight,
            lineHeight: style.lineHeight,
            overflowWrap: style.overflowWrap,
            textOverflow: style.textOverflow,
            whiteSpace: style.whiteSpace,
            wordBreak: style.wordBreak,
          },
        };
      }),
    );

    return {
      viewport: {
        width: window.innerWidth,
        height: window.innerHeight,
        deviceScaleFactor: window.devicePixelRatio,
        visualViewportScale: window.visualViewport?.scale ?? null,
        cssZoom: getComputedStyle(document.documentElement).zoom,
        browserChromeZoom: "not observable in the managed headless browser; not inferred from device scale",
      },
      document: {
        clientWidth: document.documentElement.clientWidth,
        scrollWidth: document.documentElement.scrollWidth,
        scrollHeight: document.documentElement.scrollHeight,
        horizontalOverflow:
          document.documentElement.scrollWidth - document.documentElement.clientWidth,
      },
      threadlineThemes: roots.map((root) => root.getAttribute("data-tl-theme")),
      storybook: {
        colorModeEnabled: document.querySelector("[data-psb-color-mode]")?.getAttribute("data-psb-color-mode") ?? null,
        selectedColorMode: document.querySelector("#psb-colormode-dropdown")?.getAttribute("data-psb-selected-mode") ?? null,
        systemScheme: window.matchMedia("(prefers-color-scheme: dark)").matches ? "dark" : "light",
      },
      targets,
    };
  });
}

async function collectCoverageMountedEvidence(page: Page, testInfo: TestInfo, target: EvidenceTarget) {
  const region = page.getByRole("region", { name: "Selected schema readiness" });
  await expect(region).toBeVisible();

  const observations = [];
  for (const width of coverageMountedEvidenceWidths) {
    await page.setViewportSize({ width, height: 900 });
    await page.evaluate(() => new Promise<void>((resolveFrame) => requestAnimationFrame(() => requestAnimationFrame(resolveFrame))));

    const verdict = await region.evaluate((element) => {
      const box = (node: Element) => {
        const bounds = node.getBoundingClientRect();
        return { x: bounds.x, y: bounds.y, width: bounds.width, height: bounds.height, top: bounds.top, right: bounds.right, bottom: bounds.bottom, left: bounds.left };
      };
      const normalize = (value: string | null) => (value ?? "").replace(/\s+/g, " ").trim();
      const get = (selector: string) => element.querySelector<HTMLElement>(selector);
      const status = get(".tl-coverage-verdict__status");
      const heading = get(".tl-coverage-verdict__title");
      const counts = Array.from(element.querySelectorAll<HTMLElement>(".tl-coverage-verdict__count")).map((count) => ({
        label: normalize(count.querySelector("dt")?.textContent ?? null),
        value: normalize(count.querySelector("dd")?.textContent ?? null),
        rect: box(count),
      }));
      const nextStep = get(".tl-coverage-verdict__next-step");

      return {
        label: element.getAttribute("aria-label"),
        className: element.className,
        text: normalize((element as HTMLElement).innerText || element.textContent),
        rect: box(element),
        status: status ? { text: normalize(status.innerText || status.textContent), className: status.className, rect: box(status) } : null,
        heading: heading ? { text: normalize(heading.innerText || heading.textContent), rect: box(heading) } : null,
        counts,
        nextStep: nextStep ? { text: normalize(nextStep.innerText || nextStep.textContent), rect: box(nextStep) } : null,
      };
    });
    const layout = await measureVisibleStoryContent(page);
    const verdictTargets = layout.targets.filter((target) =>
      target.className.split(/\s+/).some((className) => className.startsWith("tl-coverage-verdict")),
    );
    const clipping = verdictTargets.flatMap((target) => target.clippingAncestors.map((ancestor) => ({
      target: target.text,
      targetClass: target.className,
      ancestor,
    })));

    expect(verdict.label).toBe("Selected schema readiness");
    expect(verdict.status?.text).toBeTruthy();
    expect(verdict.heading?.text).toBeTruthy();
    expect(verdict.counts.map(({ label }) => label)).toEqual(["Covered", "Needs a fix", "Not covered", "Expected gaps"]);
    expect(verdict.counts.every(({ value }) => /^\d+$/.test(value))).toBe(true);
    expect(verdict.nextStep?.text).toBeTruthy();
    expect(layout.document.horizontalOverflow).toBeLessThanOrEqual(1);
    expect(clipping).toEqual([]);

    const screenshot = await retainEvidence(
      testInfo,
      `coverage-mounted-${width}.png`,
      await page.screenshot({ animations: "disabled" }),
      "image/png",
      target,
    );
    observations.push({
      viewport: layout.viewport,
      document: layout.document,
      theme: layout.threadlineThemes,
      verdict,
      verdictContentRectangles: verdictTargets.map(({ className, text, rect, textRects }) => ({ className, text, rect, textRects })),
      clipping,
      screenshot,
    });
  }

  const artifact = await retainEvidence(
    testInfo,
    "coverage-mounted-observation.json",
    `${JSON.stringify({ route: coverageMountedPath, observations, limitations: ["The mounted route uses the seeded live database and real route/query/auth owners.", "No planned static fixture counts are assumed by this baseline."] }, null, 2)}\n`,
    "application/json",
    target,
  );
  return { observations, artifact };
}

async function collectCoverageStoryEvidence(
  page: Page,
  testInfo: TestInfo,
  story: { category: string; path: string; marker: string },
  target: EvidenceTarget,
) {
  if (isHistoricalCoverageBaseline(target)) {
    return collectHistoricalCoverageStoryEvidence(page, testInfo, story, target);
  }
  if (target.phase === "259") return collectPhase259CoverageStoryEvidence(page, testInfo, story, target);

  return collectOrdinaryCoverageStoryEvidence(page, testInfo, story, target);
}

async function collectOrdinaryCoverageStoryEvidence(
  page: Page,
  testInfo: TestInfo,
  story: { category: string; path: string; marker: string },
  target: EvidenceTarget,
) {
  // The warnings example is tracked-ready too, so look only in the tracked_ready one.
  const preview = page.locator("#tracked-ready-component .threadline-ui[data-tl-theme]").filter({
    has: page.locator(".tl-coverage-verdict--tracked-ready"),
  });
  const storyContent = preview.locator(".tl-storybook-preview");
  const region = storyContent.getByRole("region", { name: "Selected schema readiness", exact: true });
  const status = region.locator(".tl-coverage-verdict__status");
  const heading = region.locator(".tl-coverage-verdict__title");
  const countRows = region.locator(".tl-coverage-verdict__count");
  const nextStep = region.locator(".tl-coverage-verdict__next-step");
  const expectedHeading = "Coverage for public";
  const expectedCounts = [
    { label: "Covered", value: "3" },
    { label: "Needs a fix", value: "0" },
    { label: "Not covered", value: "0" },
    { label: "Expected gaps", value: "1" },
  ];

  await expectThreadlinePreview(page, story.marker);
  await expect(preview).toHaveCount(1);
  await expect(preview).toHaveAttribute("data-tl-theme", "storybook");
  await expect(storyContent).toHaveCount(1);
  await expect(storyContent).not.toHaveAttribute("aria-label");
  await expect(region).toHaveCount(1);
  await expect(status).toHaveText("Ready");
  await expect(heading).toHaveText(expectedHeading);
  // A Ready schema needs no next step.
  await expect(nextStep).toHaveCount(0);

  const responsiveMetrics = [];
  let hiddenCountNegativeControl = null;
  for (const width of coverageEvidenceWidths) {
    await page.setViewportSize({ width, height: 900 });
    await page.evaluate(() => new Promise<void>((resolveFrame) => requestAnimationFrame(() => requestAnimationFrame(resolveFrame))));
    expect(page.viewportSize()?.width, `Coverage metric viewport width`).toBe(width);
    await expect(region, `Coverage verdict is rendered at ${width}px`).toBeVisible();
    await expect(countRows, `Coverage metric cards at ${width}px`).toHaveCount(expectedCounts.length);

    const actualCounts = [];
    for (const [index, count] of expectedCounts.entries()) {
      const row = countRows.nth(index);
      const label = row.locator("dt");
      const value = row.locator("dd");
      await expect(row, `Coverage ${count.label} card at ${width}px`).toBeVisible();
      await assertRequiredStoryText(label, count.label, `Coverage ${count.label} label at ${width}px`);
      await assertRequiredStoryText(value, count.value, `Coverage ${count.label} value at ${width}px`);
      actualCounts.push({ label: await label.innerText(), value: await value.innerText() });
    }
    expect(actualCounts, `Coverage count label/value pairs at ${width}px`).toEqual(expectedCounts);

    const layout = await measureVisibleStoryContent(page);
    const countTargets = layout.targets.filter((target) =>
      target.className.split(/\s+/).includes("tl-coverage-verdict__count") ||
      expectedCounts.some((count) => [count.label, count.value].includes(target.text)),
    );
    const clipping = countTargets.flatMap((target) => target.clippingAncestors.map((ancestor) => ({
      target: target.text,
      targetClass: target.className,
      ancestor,
    })));
    expect(layout.document.horizontalOverflow, `Coverage has no page overflow at ${width}px`).toBeLessThanOrEqual(1);
    expect(clipping, `Coverage metric text is not clipped at ${width}px`).toEqual([]);

    if (width === 1280) {
      hiddenCountNegativeControl = await runHiddenStoryTextNegativeControl(countRows.nth(0), "Covered");
      expect(hiddenCountNegativeControl.passed, "the visibility predicate must reject a CSS-hidden Coverage metric card").toBe(true);
      await expect(countRows.nth(0), "the negative control restores the first Coverage metric card").toBeVisible();
    }
    responsiveMetrics.push({ width, actualCounts, document: layout.document, clipping });
  }

  const productText = (await storyContent.innerText()).replace(/\s+/g, " ").trim();
  for (const annotation of [
    "Audit readiness for public tables",
    "See which tables record changes and what needs attention.",
    "Route and job references",
    "Example fixture and state",
    "The one expected gap here is",
    "This supplied static fixture is not evidence that the reviewed host is ready.",
  ]) {
    expect(productText, `Storybook-authored annotation stays outside the themed preview: ${annotation}`).not.toContain(annotation);
  }

  await page.locator("#psb-read-more").click();
  const documentation = page.getByText(/Review audit readiness for/);
  await expect(documentation, "Storybook's native documentation summary is visible").toHaveCount(1);
  await expect(documentation).toBeVisible();
  expect(await documentation.evaluate((element) => element.closest(".threadline-ui") === null)).toBe(true);

  const artifact = await retainEvidence(
    testInfo,
    "coverage-story-observation.json",
    `${JSON.stringify({ route: story.path, status: await status.innerText(), heading: await heading.innerText(), productText, responsiveMetrics, hiddenCountNegativeControl }, null, 2)}\n`,
    "application/json",
    target,
  );
  expect(artifact.startsWith(`${target.artifactPrefix}/${target.runId}-`), "ordinary Coverage receipt uses its selected local evidence target").toBe(true);

  return { artifact };
}

async function collectHistoricalCoverageStoryEvidence(
  page: Page,
  testInfo: TestInfo,
  story: { category: string; path: string; marker: string },
  target: EvidenceTarget,
) {
  const preview = page.locator(".threadline-ui[data-tl-theme]").filter({ hasText: story.marker });
  const storyContent = preview.locator('section[aria-label="Static table audit readiness example"]');
  const region = storyContent.getByRole("region", { name: "Selected schema readiness", exact: true });
  const storyTitle = storyContent.getByRole("heading", { name: "Audit readiness for public tables", exact: true });
  const routeJobReferences = storyContent.locator('p[aria-label="Route and job references"]');
  const fixtureState = preview.getByText(
    "Fixture: fixture.coverage-readiness-ordinary · Represented state: tracked-ready",
    { exact: true },
  );
  const excludedMigrationTable = storyContent.getByText("schema_migrations", { exact: true });
  const status = region.locator(".tl-coverage-verdict__status");
  const heading = region.locator(".tl-coverage-verdict__title");
  const countRows = region.locator(".tl-coverage-verdict__count");
  const nextStep = region.locator(".tl-coverage-verdict__next-step");
  const disclaimerText =
    "The suggested verification command and refresh guidance above are prose only. Real selection, reads, refresh and remediation stay with the mounted Coverage route.";
  const disclaimer = storyContent.getByText(disclaimerText, { exact: true });
  const expectedHeading = "Coverage for public";
  const expectedCounts = [
    { label: "Covered", value: "3" },
    { label: "Not covered", value: "0" },
    { label: "Expected gaps", value: "1" },
  ];
  const expectedNextStep = "Run mix threadline.verify_coverage, then refresh.";

  await expectThreadlinePreview(page, story.marker);
  await expect(preview).toHaveCount(1);
  await expect(preview).toHaveAttribute("data-tl-theme", "dark");
  await expect(storyContent).toHaveCount(1);
  await expect(storyTitle).toBeVisible();
  await expect(routeJobReferences).toHaveText("Route route.coverage · Job job.operator-coverage-readiness");
  await expect(routeJobReferences.locator("code")).toHaveCount(2);
  await expect(fixtureState).toHaveCount(1);
  await expect(fixtureState.locator("code")).toHaveCount(2);
  await expect(excludedMigrationTable).toHaveCount(1);
  await expect(excludedMigrationTable).toBeVisible();
  await expect(region).toHaveCount(1);
  await expect(region).toBeVisible();
  await expect(status).toHaveText("Ready for tracked tables");
  await expect(heading).toHaveText(expectedHeading);
  await expect(countRows).toHaveCount(3);
  await expect(nextStep).toHaveText(expectedNextStep);
  await expect(disclaimer).toHaveCount(1);
  await expect(disclaimer).toBeVisible();

  // Restrict the static-control check to rendered story content. Storybook's
  // own navigation and embedded CSS are outside this boundary.
  const operativeControls = await storyContent
    .locator("button, input, select, textarea, a[href], [phx-click], [phx-submit], [phx-change], [phx-hook], [data-phx-link]")
    .evaluateAll((elements) =>
      elements.map((element) => ({
        tagName: element.tagName.toLowerCase(),
        text: (element.textContent ?? "").replace(/\s+/g, " ").trim(),
        attributes: Array.from(element.attributes).map(({ name, value }) => [name, value]),
      })),
    );
  expect(operativeControls, "the static Coverage story must not expose operative controls").toEqual([]);

  const observations = [];
  for (const width of coverageEvidenceWidths) {
    await page.setViewportSize({ width, height: 900 });
    await page.evaluate(() => new Promise<void>((resolveFrame) => requestAnimationFrame(() => requestAnimationFrame(resolveFrame))));
    const topViewport = await page.evaluate(() => {
      const storybookScroller = document.querySelector<HTMLElement>("#psb-live-container");
      if (storybookScroller) storybookScroller.scrollTop = 0;
      window.scrollTo(0, 0);
      return {
        windowScrollX: window.scrollX,
        windowScrollY: window.scrollY,
        storybookScrollTop: storybookScroller?.scrollTop ?? null,
      };
    });
    expect(topViewport.windowScrollY, `Coverage top viewport at ${width}px`).toBe(0);
    expect(topViewport.storybookScrollTop, `Storybook scroller reset at ${width}px`).toBe(0);
    await expect(storyTitle, `Coverage story title in the top viewport at ${width}px`).toBeInViewport();
    await expect(routeJobReferences, `Coverage route/job metadata in the top viewport at ${width}px`).toBeInViewport();
    const topScreenshot = await retainEvidence(
      testInfo,
      `coverage-story-${width}-top.png`,
      await page.screenshot({ animations: "disabled" }),
      "image/png",
      target,
    );
    await routeJobReferences.evaluate((element) => element.scrollIntoView({ block: "center", inline: "nearest" }));
    const metadataViewport = await routeJobReferences.evaluate((element) => {
      const scroller = document.querySelector<HTMLElement>("#psb-live-container");
      const rect = element.getBoundingClientRect();
      if (!scroller) return { present: false, fullyVisible: false, rect: null, scroller: null };
      const scrollerRect = scroller.getBoundingClientRect();
      const visibleTop = scrollerRect.top + scroller.clientTop;
      const visibleBottom = visibleTop + scroller.clientHeight;
      return {
        present: true,
        fullyVisible: rect.top >= visibleTop && rect.bottom <= visibleBottom && rect.top >= 0 && rect.bottom <= window.innerHeight,
        rect: { top: rect.top, bottom: rect.bottom, left: rect.left, right: rect.right },
        scroller: { top: visibleTop, bottom: visibleBottom, scrollTop: scroller.scrollTop },
      };
    });
    expect(metadataViewport.present, `Storybook scroller exists at ${width}px`).toBe(true);
    expect(metadataViewport.fullyVisible, `Coverage route/job metadata fits the visible scrollport at ${width}px`).toBe(true);
    await expect(fixtureState, `Coverage fixture metadata in the route/job viewport at ${width}px`).toBeInViewport({ ratio: 1 });
    const metadataScreenshot = await retainEvidence(
      testInfo,
      `coverage-story-${width}-metadata.png`,
      await page.screenshot({ animations: "disabled" }),
      "image/png",
      target,
    );
    await assertRequiredStoryText(fixtureState, "fixture.coverage-readiness-ordinary", `Coverage fixture/state at ${width}px`);
    const actualCounts = await countRows.evaluateAll((rows) =>
      rows.map((row) => ({
        label: (row.querySelector("dt")?.innerText ?? row.querySelector("dt")?.textContent ?? "").replace(/\s+/g, " ").trim(),
        value: (row.querySelector("dd")?.innerText ?? row.querySelector("dd")?.textContent ?? "").replace(/\s+/g, " ").trim(),
      })),
    );
    expect(actualCounts, `Coverage count label/value pairs at ${width}px`).toEqual(expectedCounts);

    const textTargets: Array<{ name: string; locator: Locator; expected: string }> = [
      { name: "status", locator: status, expected: "Ready for tracked tables" },
      { name: "heading", locator: heading, expected: expectedHeading },
      ...expectedCounts.flatMap((count, index) => [
        { name: `count-${index + 1}-label`, locator: countRows.nth(index).locator("dt"), expected: count.label },
        { name: `count-${index + 1}-value`, locator: countRows.nth(index).locator("dd"), expected: count.value },
      ]),
      { name: "next-step", locator: nextStep, expected: expectedNextStep },
      { name: "disclaimer", locator: disclaimer, expected: disclaimerText },
    ];
    const textVisibility = [];
    for (const textTarget of textTargets) {
      const visibility = await assertRequiredStoryText(
        textTarget.locator,
        textTarget.expected,
        `Coverage ${textTarget.name} at ${width}px`,
      );
      textVisibility.push({ name: textTarget.name, ...visibility });
    }

    let negativeControl = null;
    if (width === 1280) {
      negativeControl = await runHiddenStoryTextNegativeControl(status, "Ready for tracked tables");
      expect(negativeControl.passed, "the visibility predicate must reject a hidden Coverage verdict").toBe(true);
      await expect(status, "the negative control must restore the authored status style").toHaveText("Ready for tracked tables");
      await expect(status).toBeVisible();
    }

    const layout = await measureVisibleStoryContent(page);
    expect(layout.threadlineThemes, `Coverage authored theme at ${width}px`).toEqual(["dark"]);
    const verdictTargets = layout.targets.filter((target) =>
      target.className.split(/\s+/).some((className) => className.startsWith("tl-coverage-verdict")) ||
      ["Covered", "Not covered", "Expected gaps", "3", "0", "1", disclaimerText].includes(target.text),
    );
    const clipping = verdictTargets.flatMap((target) => target.clippingAncestors.map((ancestor) => ({
      target: target.text,
      targetClass: target.className,
      ancestor,
    })));
    const actualText = (await region.innerText()).replace(/\s+/g, " ").trim();

    expect(actualText).toContain(expectedHeading);
    expect(actualText).toContain("Covered 3");
    expect(actualText).toContain("Not covered 0");
    expect(actualText).toContain("Expected gaps 1");
    expect(actualText).toContain(expectedNextStep);
    expect(layout.document.horizontalOverflow).toBeLessThanOrEqual(1);
    expect(clipping).toEqual([]);

    const scrollBefore = await page.evaluate(() => ({ x: window.scrollX, y: window.scrollY }));
    const verticalScroll = await scrollReportedStoryToLowerContent(page);
    const textShowability = [];
    for (const textTarget of textTargets) {
      await textTarget.locator.scrollIntoViewIfNeeded();
      const visibility = await inspectVisibleStoryText(textTarget.locator, textTarget.expected);
      const viewport = await textTarget.locator.evaluate((element) => {
        const rect = element.getBoundingClientRect();
        return {
          width: window.innerWidth,
          height: window.innerHeight,
          scrollX: window.scrollX,
          scrollY: window.scrollY,
          rect: { top: rect.top, right: rect.right, bottom: rect.bottom, left: rect.left, width: rect.width, height: rect.height },
          intersectsViewport: rect.width > 0 && rect.height > 0 && rect.right > 0 && rect.bottom > 0 && rect.left < window.innerWidth && rect.top < window.innerHeight,
        };
      });
      expect(
        visibility.visible && visibility.textMatches && visibility.textRectCount > 0 && viewport.intersectsViewport,
        `Coverage ${textTarget.name} can be brought into view at ${width}px`,
      ).toBe(true);
      textShowability.push({ name: textTarget.name, visibility, viewport });
    }

    const screenshot = await retainEvidence(
      testInfo,
      `coverage-story-${width}.png`,
      await storyContent.screenshot({ animations: "disabled" }),
      "image/png",
      target,
    );
    const containerGeometry = await storyContent.evaluate((content) => {
      const rect = (element: Element) => {
        const bounds = element.getBoundingClientRect();
        return { x: bounds.x, y: bounds.y, width: bounds.width, height: bounds.height, top: bounds.top, right: bounds.right, bottom: bounds.bottom, left: bounds.left };
      };
      const describe = (element: HTMLElement | null) => element ? {
        rect: rect(element),
        clientWidth: element.clientWidth,
        scrollWidth: element.scrollWidth,
        clientHeight: element.clientHeight,
        scrollHeight: element.scrollHeight,
        overflowX: getComputedStyle(element).overflowX,
        overflowY: getComputedStyle(element).overflowY,
      } : null;
      const root = content.closest<HTMLElement>(".threadline-ui[data-tl-theme]");
      const previewContainer = root?.querySelector<HTMLElement>("[data-threadline-preview-container='true']") ?? null;
      return {
        intendedPreviewContainer: "[data-threadline-preview-container='true']",
        threadlineTheme: root?.getAttribute("data-tl-theme") ?? null,
        threadlineRoot: describe(root ?? null),
        previewContainer: describe(previewContainer),
        storyContent: describe(content),
      };
    });
    const clock = await page.evaluate(() => ({ observedAt: new Date().toISOString(), epochMilliseconds: Date.now() }));
    observations.push({
      viewport: layout.viewport,
      document: layout.document,
      threadlineTheme: layout.threadlineThemes,
      storybookMode: layout.storybook,
      clock,
      containerGeometry,
      actualCounts,
      actualText,
      textVisibility,
      textShowability,
      topViewport,
      topScreenshot,
      metadataViewport,
      metadataScreenshot,
      verticalScroll: { before: scrollBefore, afterLowerContentScroll: verticalScroll, afterTargetScrolls: await page.evaluate(() => ({ x: window.scrollX, y: window.scrollY })) },
      negativeControl,
      verdictContentRectangles: verdictTargets.map(({ className, text, rect, textRects }) => ({ className, text, rect, textRects })),
      clipping,
      screenshot,
    });
  }

  const artifact = await retainEvidence(
    testInfo,
    "coverage-story-observation.json",
    `${JSON.stringify({ route: story.path, fixtureMarker: story.marker, fixtureId: "fixture.coverage-readiness-ordinary", representedState: "tracked-ready", captureId: target.runId, observations, comparisonLimits: ["This static Storybook route uses a supplied fixture, not the mounted route's database query.", "The route shell and available behavior differ from the mounted baseline; no pixel-matched whole-page comparison is claimed.", "Storybook's mode is recorded independently from the authored dark Threadline theme.", "The managed browser clock is sampled at capture; no historical story image exists for a same-route comparison."] }, null, 2)}\n`,
    "application/json",
    target,
  );
  return { observations, artifact };
}

async function setStorybookColorMode(page: Page, mode: "light" | "dark") {
  const dropdown = page.locator("#psb-colormode-dropdown");
  const currentMode = await dropdown.getAttribute("data-psb-selected-mode");
  if (currentMode !== mode) {
    // The Storybook chrome menu can sit under the preview header; set the
    // dev-only chrome state directly instead of fighting its z-order.
    await page.evaluate((next) => {
      document.documentElement.classList.toggle("psb:dark", next === "dark");
      document
        .querySelector("#psb-colormode-dropdown")
        ?.setAttribute("data-psb-selected-mode", next);
    }, mode);
  }
  await expect(dropdown).toHaveAttribute("data-psb-selected-mode", mode);
  await expect
    .poll(() => page.locator("html").evaluate((root) => root.classList.contains("psb:dark") ? "dark" : "light"))
    .toBe(mode);
}

async function collectPhase259CoverageStoryEvidence(
  page: Page,
  testInfo: TestInfo,
  story: { category: string; path: string; marker: string },
  target: EvidenceTarget,
) {
  const preview = page.locator(".threadline-ui[data-tl-theme]").filter({ hasText: story.marker });
  const storyContent = preview.locator(".tl-coverage-readiness-story");
  const region = storyContent.getByRole("region", { name: "Selected schema readiness", exact: true });
  const status = region.locator(".tl-coverage-verdict__status");
  const heading = region.locator(".tl-coverage-verdict__title");
  const countRows = region.locator(".tl-coverage-verdict__count");
  const nextStep = region.locator(".tl-coverage-verdict__next-step");
  const expectedHeading = "Coverage for public";
  const expectedNextStep = "Run mix threadline.verify_coverage, then refresh.";
  const expectedCounts = [
    { label: "Covered", value: "3" },
    { label: "Not covered", value: "0" },
    { label: "Expected gaps", value: "1" },
  ];

  const assertApprovedHeadingMetrics = (
    metrics: { fontFamily: string; fontSize: string; fontWeight: string; lineHeight: string; letterSpacing: string } | null,
    width: number,
  ) => {
    expect(metrics, `computed Coverage heading metrics at ${width}px`).not.toBeNull();
    if (!metrics) throw new Error(`Missing computed Coverage heading metrics at ${width}px`);
    expect(metrics.fontFamily).toContain("Threadline Familjen Grotesk");
    expect(metrics.fontWeight).toBe("600");
    const expectedFontSize = width === 320 ? 20 : width === 375 ? 21.75 : 28;
    const fontSize = Number.parseFloat(metrics.fontSize);
    expect(fontSize, `approved heading size at ${width}px`).toBeCloseTo(expectedFontSize, 2);
    expect(Number.parseFloat(metrics.lineHeight) / fontSize, `approved heading line-height at ${width}px`).toBeCloseTo(1.2, 2);
    expect(Number.parseFloat(metrics.letterSpacing) / fontSize, `approved heading tracking at ${width}px`).toBeCloseTo(-0.01, 3);
  };

  await expect(preview).toHaveCount(1);
  await expect(preview).toHaveAttribute("data-tl-theme", "dark");
  await expect(storyContent).toHaveCount(1);
  await expect(storyContent).not.toHaveAttribute("aria-label");
  await expect(region).toHaveCount(1);
  await expect(status).toHaveText("Ready for tracked tables");
  await expect(heading).toHaveText(expectedHeading);
  await expect(countRows).toHaveCount(3);
  await expect(nextStep).toHaveText(expectedNextStep);
  await page.evaluate(async () => { await document.fonts.ready; });
  const productHeadings = preview.locator("h1, h2, h3");
  if (target.state === "after") {
    await expect(productHeadings).toHaveCount(1);
    await expect(preview.locator("h2.tl-coverage-verdict__title")).toHaveCount(1);
  }

  const staticControls = await storyContent
    .locator("button, input, select, textarea, a[href], [phx-click], [phx-submit], [phx-change], [phx-hook], [data-phx-link]")
    .evaluateAll((elements) => elements.map((element) => element.outerHTML));
  expect(staticControls, "static fixture content must not expose operative controls").toEqual([]);

  const documentation = page.getByText(/Review audit readiness for/);
  await expect(documentation, "Storybook's native documentation summary is visible").toHaveCount(1);
  await expect(documentation).toBeVisible();
  const documentationBoundary = await documentation.evaluate((element) => element.closest(".threadline-ui") === null);
  expect(documentationBoundary, "Storybook documentation must remain outside the product theme wrapper").toBe(true);
  const documentationText = (await documentation.innerText()).replace(/\s+/g, " ").trim();
  const documentationEvidence = { summary: documentationText, outsideThreadlineTheme: documentationBoundary };

  const previewText = (await storyContent.innerText()).replace(/\s+/g, " ").trim();
  for (const annotation of [
    "Audit readiness for public tables",
    "See which tables record changes and what needs attention.",
    "Route and job references",
    "Example fixture and state",
    "The one expected gap here is",
    "This supplied static fixture is not evidence that the reviewed host is ready.",
  ]) {
    expect(previewText, `Storybook-authored annotation stays outside the themed preview: ${annotation}`).not.toContain(annotation);
  }

  expect(documentationText).toBe(
    "Review audit readiness for /coverage (route.coverage) / job.operator-coverage-readiness with fixture.coverage-readiness-ordinary; this is static, not a host DB read.",
  );
  for (const marker of [
    "/coverage",
    "route.coverage",
    "job.operator-coverage-readiness",
    "fixture.coverage-readiness-ordinary",
    "this is static, not a host DB read",
  ]) {
    expect(documentationText, `native Storybook summary must include ${marker}`).toContain(marker);
  }

  const observations = [];
  const topViewWidths = [320, 375];
  for (const width of topViewWidths) {
    await page.setViewportSize({ width, height: 900 });
    for (const mode of ["light", "dark"] as const) {
      await setStorybookColorMode(page, mode);
      const topViewport = await page.evaluate(() => {
        const scroller = document.querySelector<HTMLElement>("#psb-live-container");
        if (scroller) scroller.scrollTop = 0;
        window.scrollTo(0, 0);
        const bounds = (element: Element | null) => {
          if (!element) return null;
          const rect = element.getBoundingClientRect();
          return { x: rect.x, y: rect.y, top: rect.top, right: rect.right, bottom: rect.bottom, left: rect.left, width: rect.width, height: rect.height };
        };
        const scrollerRect = scroller?.getBoundingClientRect();
        const visible = scroller && scrollerRect ? {
          left: Math.max(0, scrollerRect.left + scroller.clientLeft),
          top: Math.max(0, scrollerRect.top + scroller.clientTop),
          right: Math.min(window.innerWidth, scrollerRect.left + scroller.clientLeft + scroller.clientWidth),
          bottom: Math.min(window.innerHeight, scrollerRect.top + scroller.clientTop + scroller.clientHeight),
          scrollTop: scroller.scrollTop,
        } : null;
        const status = document.querySelector(".tl-coverage-verdict__status");
        const heading = document.querySelector(".tl-coverage-verdict__title");
        const headingStyle = heading ? getComputedStyle(heading) : null;
        const fits = (rect: ReturnType<typeof bounds>) => Boolean(rect && visible &&
          rect.top >= visible.top && rect.bottom <= visible.bottom &&
          rect.left >= visible.left && rect.right <= visible.right && rect.height > 0 && rect.width > 0);
        const statusRect = bounds(status);
        const headingRect = bounds(heading);
        const root = document.documentElement;
        return {
          scroll: { windowX: window.scrollX, windowY: window.scrollY, storybookTop: scroller?.scrollTop ?? null },
          scrollport: visible,
          statusRect,
          headingRect,
          statusFits: fits(statusRect),
          headingFits: fits(headingRect),
          headingStyle: headingStyle ? {
            fontFamily: headingStyle.fontFamily,
            fontSize: headingStyle.fontSize,
            fontWeight: headingStyle.fontWeight,
            lineHeight: headingStyle.lineHeight,
            letterSpacing: headingStyle.letterSpacing,
          } : null,
          viewport: {
            width: window.innerWidth,
            height: window.innerHeight,
            deviceScaleFactor: window.devicePixelRatio,
            visualViewportScale: window.visualViewport?.scale ?? null,
            cssZoom: getComputedStyle(root).zoom,
            browserChromeZoom: "not observable in the managed headless browser; not inferred from device scale",
          },
          document: { clientWidth: root.clientWidth, scrollWidth: root.scrollWidth, horizontalOverflow: root.scrollWidth - root.clientWidth },
          shell: {
            selectedMode: document.querySelector("#psb-colormode-dropdown")?.getAttribute("data-psb-selected-mode") ?? null,
            actualMode: root.classList.contains("psb:dark") ? "dark" : "light",
            systemScheme: window.matchMedia("(prefers-color-scheme: dark)").matches ? "dark" : "light",
          },
          productTheme: document.querySelector(".threadline-ui[data-tl-theme]")?.getAttribute("data-tl-theme") ?? null,
          statusText: status?.textContent?.replace(/\s+/g, " ").trim() ?? null,
          headingText: heading?.textContent?.replace(/\s+/g, " ").trim() ?? null,
        };
      });
      expect(topViewport.scroll.windowY, `window begins at the top for ${width}px ${mode}`).toBe(0);
      expect(topViewport.scroll.storybookTop, `Storybook scrollport begins at the top for ${width}px ${mode}`).toBe(0);
      expect(topViewport.scrollport, `Storybook scrollport exists for ${width}px ${mode}`).not.toBeNull();
      expect(topViewport.shell.selectedMode).toBe(mode);
      expect(topViewport.shell.actualMode).toBe(mode);
      expect(topViewport.productTheme).toBe("dark");
      expect(topViewport.viewport).toMatchObject({ width, height: 900, deviceScaleFactor: 1, visualViewportScale: 1, cssZoom: "1" });
      expect(topViewport.statusText).toBe("Ready for tracked tables");
      expect(topViewport.headingText).toBe(expectedHeading);
    if (target.state === "after") {
      assertApprovedHeadingMetrics(topViewport.headingStyle, width);
      expect(topViewport.document.scrollWidth, `no horizontal overflow at ${width}px ${mode}`).toBe(topViewport.document.clientWidth);
    }
      if (target.state === "after") {
        expect(topViewport.statusFits, `status fits the initial Storybook scrollport at ${width}px ${mode}`).toBe(true);
        expect(topViewport.headingFits, `complete heading fits the initial Storybook scrollport at ${width}px ${mode}`).toBe(true);
      }

      const clipping = await region.evaluate((root) => {
        const items = Array.from(root.querySelectorAll<HTMLElement>(".tl-coverage-verdict__status, .tl-coverage-verdict__title, .tl-coverage-verdict__count, .tl-coverage-verdict__next-step"));
        return items.flatMap((item) => {
          const rect = item.getBoundingClientRect();
          const clippedBy = [];
          for (let ancestor = item.parentElement; ancestor && root.contains(ancestor); ancestor = ancestor.parentElement) {
            const style = getComputedStyle(ancestor);
            const ancestorRect = ancestor.getBoundingClientRect();
            if (["hidden", "clip"].includes(style.overflowX) && (rect.left < ancestorRect.left || rect.right > ancestorRect.right)) {
              clippedBy.push({ element: ancestor.tagName.toLowerCase(), axis: "x" });
            }
            if (["hidden", "clip"].includes(style.overflowY) && (rect.top < ancestorRect.top || rect.bottom > ancestorRect.bottom)) {
              clippedBy.push({ element: ancestor.tagName.toLowerCase(), axis: "y" });
            }
          }
          return clippedBy.map((ancestor) => ({ item: item.className, ancestor }));
        });
      });
      if (target.state === "after") expect(clipping, `verdict content is not clipped at ${width}px ${mode}`).toEqual([]);

      const screenshot = await retainEvidence(
        testInfo,
        `coverage-story-${width}-top-${mode}.png`,
        await page.screenshot({ animations: "disabled" }),
        "image/png",
        target,
      );
      observations.push({ width, mode, systemScheme: topViewport.shell.systemScheme, topViewport, clipping, screenshot });
    }
  }

  await setStorybookColorMode(page, "dark");
  const wideChecks = [];
  for (const width of [768, 1280]) {
    await page.setViewportSize({ width, height: 900 });
    await page.evaluate(() => new Promise<void>((resolveFrame) => requestAnimationFrame(() => requestAnimationFrame(resolveFrame))));
    await expect(status).toHaveText("Ready for tracked tables");
    await expect(heading).toHaveText(expectedHeading);
    await expect(countRows).toHaveCount(3);
    await expect(nextStep).toHaveText(expectedNextStep);
    const actualCounts = await countRows.evaluateAll((rows) => rows.map((row) => ({
      label: (row.querySelector("dt")?.innerText ?? row.querySelector("dt")?.textContent ?? "").replace(/\s+/g, " ").trim(),
      value: (row.querySelector("dd")?.innerText ?? row.querySelector("dd")?.textContent ?? "").replace(/\s+/g, " ").trim(),
    })));
    expect(actualCounts, `exact Coverage counts at ${width}px`).toEqual(expectedCounts);
    const headingStyle = await heading.evaluate((element) => {
      const style = getComputedStyle(element);
      return {
        fontFamily: style.fontFamily,
        fontSize: style.fontSize,
        fontWeight: style.fontWeight,
        lineHeight: style.lineHeight,
        letterSpacing: style.letterSpacing,
      };
    });
    if (target.state === "after") assertApprovedHeadingMetrics(headingStyle, width);
    const overflow = await page.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth);
    expect(overflow, `no horizontal overflow at ${width}px`).toBe(0);
    wideChecks.push({ width, actualCounts, headingStyle, nextStep: await nextStep.innerText(), overflow });
  }

  await page.setViewportSize({ width: 1280, height: 900 });
  const hiddenTextNegativeControl = await runHiddenStoryTextNegativeControl(status, "Ready for tracked tables");
  expect(hiddenTextNegativeControl.passed, "hidden-text control rejects an invisible readiness status").toBe(true);
  await expect(status).toBeVisible();

  let expandedDocumentation = null;
  if (target.state === "after") {
    await expect(page.locator("#psb-read-more")).toHaveCount(0);
    const caption = page.getByText("Check which tables are audited in the selected schema.", { exact: true });
    await expect(caption).toBeVisible();
    expandedDocumentation = await caption.innerText();
  }

  const artifact = await retainEvidence(
    testInfo,
    "coverage-story-observation.json",
    `${JSON.stringify({
      route: story.path,
      fixtureId: "fixture.coverage-readiness-ordinary",
      representedState: "tracked-ready",
      captureState: target.state,
      captureId: target.runId,
      documentation: { ...documentationEvidence, expandedBody: expandedDocumentation },
      observations,
      wideChecks,
      hiddenTextNegativeControl,
      limitations: [
        "This static Storybook route uses the supplied fixture, not the mounted route's database query.",
        "Mounted Coverage retains authorization, schema selection, database reads, refresh and remediation.",
        "Browser chrome zoom is not observable in the managed headless browser.",
      ],
    }, null, 2)}\n`,
    "application/json",
    target,
  );
  return { observations, wideChecks, hiddenTextNegativeControl, artifact };
}

async function inspectDataTableScroll(page: Page) {
  const tableWrap = page.locator(".tl-table-wrap").first();
  if ((await tableWrap.count()) === 0) return null;

  return tableWrap.evaluate((element) => {
    const container = element as HTMLElement;
    const visibleCells = () => {
      const bounds = container.getBoundingClientRect();
      return Array.from(container.querySelectorAll<HTMLElement>("th, td"))
        .map((cell) => {
          const rect = cell.getBoundingClientRect();
          return {
            text: (cell.innerText || cell.textContent || "").trim().replace(/\s+/g, " "),
            rect: { left: rect.left, right: rect.right, width: rect.width },
            visible: rect.right > bounds.left && rect.left < bounds.right,
          };
        })
        .filter((cell) => cell.visible)
        .slice(0, 24);
    };
    const snapshot = () => ({
      scrollLeft: container.scrollLeft,
      clientWidth: container.clientWidth,
      scrollWidth: container.scrollWidth,
      visibleCells: visibleCells(),
    });

    container.scrollLeft = 0;
    const start = snapshot();
    container.scrollLeft = container.scrollWidth;
    const end = snapshot();
    container.scrollLeft = 0;

    return {
      className: container.className,
      overflowX: getComputedStyle(container).overflowX,
      viewportWidth: window.innerWidth,
      start,
      end,
      restoredScrollLeft: container.scrollLeft,
    };
  });
}

async function scrollReportedStoryToLowerContent(page: Page) {
  return page.evaluate(() => {
    const documentScroller = document.scrollingElement as HTMLElement | null;
    const elements = [
      ...(documentScroller ? [documentScroller] : []),
      ...Array.from(document.querySelectorAll<HTMLElement>("*")),
    ];
    const uniqueElements = Array.from(new Set(elements));
    const scrollable = uniqueElements.filter((element) => {
      const overflowY = getComputedStyle(element).overflowY;
      return (
        (element === documentScroller || ["auto", "scroll"].includes(overflowY)) &&
        element.scrollHeight > element.clientHeight + 1
      );
    });
    const describe = (element: HTMLElement) => ({
      tagName: element.tagName.toLowerCase(),
      id: element.id || null,
      className: typeof element.className === "string" ? element.className : "",
      rect: (() => {
        const bounds = element.getBoundingClientRect();
        return { x: bounds.x, y: bounds.y, width: bounds.width, height: bounds.height };
      })(),
      clientHeight: element.clientHeight,
      scrollHeight: element.scrollHeight,
      scrollTop: element.scrollTop,
    });
    const before = scrollable.map(describe);

    for (const element of scrollable) element.scrollTop = element.scrollHeight;

    return {
      before,
      after: scrollable.map(describe),
    };
  });
}

async function collectReportedStoryLayout(
  page: Page,
  story: { category: string; path: string; marker: string },
  testInfo: TestInfo,
  evidenceTarget: EvidenceTarget,
) {
  const measurements = [];
  let viewportScreenshot: string | null = null;
  let narrowScreenshot: string | null = null;

  for (const width of reportedViewportWidths) {
    await page.setViewportSize({ width, height: 900 });
    await page.evaluate(() => new Promise<void>((resolveFrame) => requestAnimationFrame(() => requestAnimationFrame(resolveFrame))));
    const layout = await measureVisibleStoryContent(page);
    let requiredContent: Record<string, unknown> | null = null;

    if (story.path === "/dev/storybook/components/data/data_panel") {
      const selector = dataTablePanelChecks.map(({ selector: panelSelector }) => panelSelector).join(", ");
      const actualPanelIds = await page.locator(selector).evaluateAll((elements) => elements.map((element) => element.id).sort());
      const expectedPanelIds = dataTablePanelChecks.map(({ id }) => id).sort();
      expect.soft(actualPanelIds, `Data Panel must retain the exact required state set at ${width}px`).toEqual(expectedPanelIds);

      const panelObservations = [];
      for (const panel of dataTablePanelChecks) {
        panelObservations.push({
          id: panel.id,
          expectedText: panel.text,
          observation: await assertRequiredStoryText(
            page.locator(panel.selector),
            panel.text,
            `Data Panel ${panel.id} at ${width}px`,
          ),
        });
      }

      let negativeControl = null;
      if (width === 1280) {
        const errorPanel = dataTablePanelChecks.find(({ id }) => id === "data-panel-story-single-error-region-error")!;
        negativeControl = await runHiddenStoryTextNegativeControl(page.locator(errorPanel.selector), errorPanel.text);
        expect.soft(negativeControl.passed, "the visibility predicate must reject hidden Data Panel error text").toBe(true);
      }

      requiredContent = { expectedPanelIds, actualPanelIds, panelObservations, negativeControl };
    }

    measurements.push({ ...layout, requiredContent });

    const unexpectedClips = layout.targets.flatMap((target) =>
      target.clippingAncestors.filter((ancestor) =>
        !(
          [
            "/dev/storybook/components/data/data_table",
            storybookRouteForSourceRef("catalog-export-screen-long-text"),
            storybookRouteForSourceRef("catalog-retention-screen-long-text"),
          ].includes(story.path) &&
          ancestor.className.split(/\s+/).includes("tl-table-wrap") &&
          ["auto", "scroll"].includes(ancestor.overflowX)
        ),
      ).map((ancestor) => ({
        target: target.text,
        targetClass: target.className,
        ancestor,
      })),
    );

    expect.soft(
      layout.document.horizontalOverflow,
      `${story.path} must not overflow the document at ${width}px`,
    ).toBeLessThanOrEqual(1);
    expect.soft(
      unexpectedClips,
      `${story.path} has no unintentional local text clipping at ${width}px`,
    ).toEqual([]);

    if (width === 320) {
      narrowScreenshot = await retainEvidence(
        testInfo,
        `${story.category}-320-${captureState}.png`,
        await page.screenshot({ animations: "disabled" }),
        "image/png",
        evidenceTarget,
      );
    }

    if (width === 1280) {
      viewportScreenshot = await retainEvidence(
        testInfo,
        `${story.category}-1280-${captureState}.png`,
        await page.screenshot({ animations: "disabled" }),
        "image/png",
        evidenceTarget,
      );

    }
  }

  let tableScroll = null;
  if (story.path === "/dev/storybook/components/data/data_table") {
    await page.setViewportSize({ width: 320, height: 900 });
    await page.evaluate(() => new Promise<void>((resolveFrame) => requestAnimationFrame(() => requestAnimationFrame(resolveFrame))));
    tableScroll = await inspectDataTableScroll(page);
    await page.setViewportSize({ width: 1280, height: 900 });
  }

  const verticalScroll = await scrollReportedStoryToLowerContent(page);
  await page.evaluate(() => new Promise<void>((resolveFrame) => requestAnimationFrame(() => requestAnimationFrame(resolveFrame))));
  const lowerContent = await measureVisibleStoryContent(page);
  const movedVertically = verticalScroll.after.some((container, index) =>
    container.scrollTop > (verticalScroll.before[index]?.scrollTop ?? 0) + 1,
  );
  let lowerScreenshot: string | null = null;

  if (
    movedVertically &&
    ["data display", "data table", "data panel", "operations export"].includes(story.category)
  ) {
    lowerScreenshot = await retainEvidence(
      testInfo,
      `${story.category}-lower-content-${captureState}.png`,
      await page.screenshot({ animations: "disabled" }),
      "image/png",
      evidenceTarget,
    );
  }

  const receipt = {
    route: story.path,
    fixtureMarker: story.marker,
    widths: reportedViewportWidths,
    measurements,
    tableScroll,
    verticalScroll,
    lowerContent,
    screenshots: {
      viewport: viewportScreenshot,
      narrow: narrowScreenshot,
      lowerContent: lowerScreenshot,
    },
    limitations: [
      "Managed headless browser chrome zoom is not observable; CSS zoom and visualViewport scale are recorded at each width.",
      "A table-wrap horizontal scroll is recorded as an intentional scroll container, not classified as document clipping.",
    ],
  };
  const receiptArtifact = await retainEvidence(
    testInfo,
    `${story.category}-responsive-layout.json`,
    `${JSON.stringify(receipt, null, 2)}\n`,
    "application/json",
    evidenceTarget,
  );
  expect(
    receiptArtifact.startsWith(`${evidenceTarget.artifactPrefix}/${evidenceTarget.runId}-`),
    "responsive layout receipt uses the selected capture destination and ID",
  ).toBe(true);
  if (lowerScreenshot) {
    expect(
      lowerScreenshot.startsWith(`${evidenceTarget.artifactPrefix}/${evidenceTarget.runId}-`),
      "lower-content screenshot uses the selected capture destination and ID",
    ).toBe(true);
  }

  return { ...receipt, receiptArtifact };
}

async function collectReportedStoryScenario(
  page: Page,
  story: { category: string; path: string; marker: string },
  testInfo: TestInfo,
  evidenceTarget: EvidenceTarget,
) {
  let scenario: Record<string, unknown>;

  switch (story.path) {
    case "/dev/storybook/components/guides/data_display": {
      const nativeDocumentation = await inspectPageStoryDocumentation(page, story.path as keyof typeof pageStoryDocumentation);
      const docBody = page.locator("[data-storybook-guide]").first();
      const ownerLinks = await docBody.locator('a[href^="/dev/storybook/components/"]').evaluateAll((links) =>
        links.map((link) => (link as HTMLAnchorElement).getAttribute("href")),
      );
      await expect(page.locator(".threadline-ui")).toHaveCount(0);
      scenario = { nativeDocumentation, ownerLinks, productPreviewCount: 0 };
      break;
    }
    case "/dev/storybook/components/data/data_table": {
      const tableVariations = await page.locator(".tl-table-wrap table").evaluateAll((elements) =>
        elements.map((table) => ({
          id: table.id,
          label: table.getAttribute("aria-label"),
          rowCount: table.querySelectorAll("tbody > tr").length,
        })),
      );
      scenario = { tableVariations };
      break;
    }
    case "/dev/storybook/components/data/data_panel": {
      const panelVariations = await page.locator(".tl-data-panel").evaluateAll((elements) =>
        elements.map((panel) => ({
          id: panel.id,
          state: panel.getAttribute("data-state"),
          text: (panel.textContent ?? "").trim().replace(/\s+/g, " "),
        })),
      );
      scenario = { panelVariations };
      break;
    }
    case "/dev/storybook/components/guides/overlays": {
      const nativeDocumentation = await inspectPageStoryDocumentation(page, story.path as keyof typeof pageStoryDocumentation);
      const docBody = page.locator("[data-storybook-guide]").first();
      const ownerLinks = await docBody.locator('a[href^="/dev/storybook/"]').evaluateAll((links) =>
        links.map((link) => (link as HTMLAnchorElement).getAttribute("href")),
      );
      const expectedOwners = [
        "/dev/storybook/components/overlays/toast",
        "/dev/storybook/components/overlays/reconnect_banner",
        "/dev/storybook/components/overlays/tooltip",
        "/dev/storybook/components/overlays/popover",
        "/dev/storybook/components/overlays/dropdown",
        "/dev/storybook/components/overlays/accordion",
        storybookRouteForSourceRef("storybook-overlay-modal-owner"),
        storybookRouteForSourceRef("storybook-overlay-drawer-owner"),
        "/dev/storybook/components/page/tabs",
        "/dev/storybook/components/page/segmented_control",
      ];
      expect(ownerLinks, "the guide links to focused component owners only").toEqual(expectedOwners);
      await expect(page.locator(".threadline-ui")).toHaveCount(0);
      scenario = { ownerLinks, productPreviewCount: 0, nativeDocumentation };
      break;
    }
    case "/dev/storybook/components/guides/forms": {
      const docBody = page.locator("[data-storybook-guide]").first();
      const ownerLinks = docBody.locator('a[href^="/dev/storybook/components/forms/"]');
      await expect(page.locator(".threadline-ui"), "native form guide has no Threadline product preview").toHaveCount(0);
      await expect(ownerLinks, "form guide links directly to each focused form component").toHaveCount(9);
      const hrefs = await ownerLinks.evaluateAll((links) => links.map((link) => (link as HTMLAnchorElement).getAttribute("href")));
      expect(new Set(hrefs).size, "form guide links must resolve to unique owners").toBe(hrefs.length);
      for (const href of hrefs) expect(href).toMatch(/^\/dev\/storybook\/components\/forms\//);
      scenario = {
        focusedFormLinks: hrefs,
        nativeDocumentation: await inspectPageStoryDocumentation(page, story.path as keyof typeof pageStoryDocumentation),
      };
      break;
    }
    case "/dev/storybook/screens/transactions/reply_and_close": {
      const preview = page.locator('[data-threadline-screen-preview="true"] .threadline-ui').first();
      await expect(preview.getByRole("heading", { level: 1 })).toHaveText("Transaction");
      await expect(preview.getByTestId("operator-nav-shell")).toBeVisible();
      await expect(preview.locator(".tl-change")).toHaveCount(2);
      scenario = {
        productContent: await preview.innerText(),
        nativeDocumentation: await inspectPageStoryDocumentation(page, story.path as keyof typeof pageStoryDocumentation),
      };
      break;
    }
    case storybookRouteForSourceRef("catalog-export-screen-ordinary"): {
      const preview = page.locator(".threadline-ui[data-tl-theme]").first();
      await expect(preview).toContainText("Completed");
      scenario = {
        productContent: await preview.innerText(),
        nativeDocumentation: await inspectPageStoryDocumentation(page, story.path as keyof typeof pageStoryDocumentation),
      };
      break;
    }
    case storybookRouteForSourceRef("catalog-retention-screen-ordinary"): {
      const preview = page.locator(".threadline-ui[data-tl-theme]").first();
      await expect(preview).toContainText("Recent cleanups");
      await expect(preview).toContainText("Completed");
      scenario = {
        productContent: await preview.innerText(),
        nativeDocumentation: await inspectPageStoryDocumentation(page, story.path as keyof typeof pageStoryDocumentation),
      };
      break;
    }
    case storybookRouteForSourceRef("catalog-acme-4521-investigation-flow"): {
      const flow = page.locator(".psb-investigation-flow");
      const nativeDocumentation = await inspectPageStoryDocumentation(page, story.path as keyof typeof pageStoryDocumentation);
      await expect(flow).toBeVisible();
      const stepHeadings = flow.locator(".psb-user-flow__step-title");
      await expect(stepHeadings).toHaveText([
        "Start in RelayDesk",
        "Find the ticket update",
        "Inspect the transaction",
        "Read the saved reply",
      ]);
      const screens = flow.locator('[data-threadline-screen-preview="true"]');
      await expect(screens).toHaveCount(3);
      await expect(screens.nth(0)).toContainText("walk-acme-4521-close");
      await expect(screens.nth(1)).toContainText("ticket_replies");
      await expect(screens.nth(1)).toContainText("ticket_replied_and_closed");
      await expect(screens.nth(2)).toContainText("[REDACTED]");
      await expect(flow.locator("[data-phx-main]")).toHaveCount(0);
      scenario = {
        nativeDocumentation,
        productPreviewCount: await screens.count(),
        stepHeadings: await stepHeadings.allTextContents(),
      };
      break;
    }
    case "/dev/storybook/components/overlays/modal": {
      const preview = page.locator(".threadline-ui[data-tl-theme]").first();
      const modalContainer = page.locator(".tl-modal-container");
      const dialog = page.getByRole("dialog");
      const trigger = preview.getByRole("button", { name: "Open standard dialog", exact: true });
      await page.setViewportSize({ width: 1280, height: 900 });
      const shellScreenshot = await retainEvidence(
        testInfo,
        `modal-shell-preview-${captureState}.png`,
        await page.screenshot({ animations: "disabled", fullPage: true }),
        "image/png",
        evidenceTarget,
      );
      const nativeDocumentation = await inspectOverlayNativeDocumentation(
        page,
        story.path as keyof typeof overlayNativeDocumentation,
        evidenceTarget.phase === "259" && evidenceTarget.state === "after",
      );
      const hasBodyScrollLock = () =>
        page.locator("body").evaluate((body) => body.classList.contains("overflow-hidden"));
      const initiallyOpen = await dialog.count();
      await expect(trigger).toBeVisible();
      expect(initiallyOpen, "the Modal story must enter closed").toBe(0);

      const openFromTrigger = async () => {
        await expect(trigger).toBeVisible();
        await trigger.click();
        await expect(modalContainer).toBeVisible();
        await expect(dialog).toBeVisible();
        await expect.poll(hasBodyScrollLock, { message: "opening the Modal must lock body scrolling" }).toBe(true);
      };

      const assertDismissed = async (path: string) => {
        await expect(modalContainer, `${path} must remove its modal container`).toHaveCount(0);
        await expect(dialog, `${path} must remove its dialog`).toHaveCount(0);
        await expect
          .poll(hasBodyScrollLock, { message: `${path} must release the body scroll lock` })
          .toBe(false);
        await expect(trigger, `${path} must leave the review trigger usable`).toBeVisible();
        await expect(trigger).toBeEnabled();
      };

      await openFromTrigger();
      expect(
        await dialog.evaluate((element) => element.closest(".threadline-ui") !== null),
        "the actual Modal sample must remain inside the Threadline product preview",
      ).toBe(true);
      const openState = {
        title: await dialog.locator("h2").innerText(),
        text: (await dialog.innerText()).trim().replace(/\s+/g, " "),
        buttons: await dialog.getByRole("button").allTextContents(),
        confirmationValue: await dialog.locator("#storybook-prune-confirm").inputValue(),
        url: page.url(),
      };
      await expect(dialog.locator("h2")).toHaveText("Prune retention window permanently?");
      // The confirmation starts empty: the operator must type the word themselves.
      await expect(dialog.locator("#storybook-prune-confirm")).toHaveValue("");
      if (evidenceTarget.phase === "259" && evidenceTarget.state === "before") {
        await expect(dialog).toContainText(
          "Type default exactly. This static preview documents focus and keyboard expectations only.",
        );
      } else {
        await expect(dialog).toContainText(
          "Permanently remove audit records older than the configured retention window.",
        );
      }
      const pruneButton = dialog.getByRole("button", { name: "Prune records permanently", exact: true });
      await expect(pruneButton).toHaveAttribute("type", "button");
      const pruneBindings = await pruneButton.evaluate((button) =>
        Array.from(button.attributes)
          .map((attribute) => attribute.name)
          .filter((name) => /^(phx-|on[a-z]+$|href$|formaction$|formmethod$|form$)/i.test(name)),
      );
      expect(pruneBindings, "the illustrative prune button must remain unwired").toEqual([]);
      const openScreenshot = await retainEvidence(
        testInfo,
        `modal-open-${captureState}.png`,
        await page.screenshot({ animations: "disabled" }),
        "image/png",
        evidenceTarget,
      );
      const openViewportLayouts = [];
      for (const width of reportedViewportWidths) {
        await page.setViewportSize({ width, height: 900 });
        await page.evaluate(() => new Promise<void>((resolveFrame) => requestAnimationFrame(() => requestAnimationFrame(resolveFrame))));
        const layout = await measureVisibleStoryContent(page);
        const modal = layout.targets.find((target) => target.className.split(/\s+/).includes("tl-modal"));
        const unexpectedClips = layout.targets.flatMap((target) =>
          target.clippingAncestors.map((ancestor) => ({
            target: target.text,
            targetClass: target.className,
            ancestor,
          })),
        );
        const modalBox = await dialog.locator(".tl-modal").evaluate((element) => {
          const node = element as HTMLElement;
          const bounds = node.getBoundingClientRect();
          return {
            rect: { x: bounds.x, y: bounds.y, width: bounds.width, height: bounds.height },
            scrollHeight: node.scrollHeight,
            clientHeight: node.clientHeight,
            overflowY: getComputedStyle(node).overflowY,
          };
        });

        expect(layout.document.horizontalOverflow, `the open Modal must not overflow the document at ${width}px`).toBeLessThanOrEqual(1);
        expect(unexpectedClips, `the open Modal must not clip local text at ${width}px`).toEqual([]);
        expect(modalBox.rect.x, `the open Modal must stay inside the viewport at ${width}px`).toBeGreaterThanOrEqual(-1);
        expect(modalBox.rect.x + modalBox.rect.width, `the open Modal must stay inside the viewport at ${width}px`).toBeLessThanOrEqual(width + 1);
        expect(modal, `the visible Modal content must be measured at ${width}px`).toBeDefined();
        openViewportLayouts.push({
          viewport: layout.viewport,
          document: layout.document,
          modal,
          modalBox,
        });
      }
      await page.setViewportSize({ width: 1280, height: 900 });
      await page.evaluate(() => new Promise<void>((resolveFrame) => requestAnimationFrame(() => requestAnimationFrame(resolveFrame))));
      const responsiveLayout = await retainEvidence(
        testInfo,
        `modal-open-responsive-layout-${captureState}.json`,
        `${JSON.stringify(openViewportLayouts, null, 2)}\n`,
        "application/json",
        evidenceTarget,
      );
      await dialog.getByRole("button", { name: "Cancel", exact: true }).click();
      await assertDismissed("Cancel");

      await openFromTrigger();
      await page.keyboard.press("Escape");
      await assertDismissed("Escape");

      await openFromTrigger();
      await page.locator(".tl-modal-scrim").click({ position: { x: 8, y: 8 } });
      await assertDismissed("backdrop click");

      scenario = {
        initialState: { openPanels: initiallyOpen, trigger: await trigger.innerText() },
        nativeDocumentation,
        openedState: openState,
        closePaths: {
          cancel: { closed: true },
          escape: { closed: true },
          backdrop: { closed: true },
        },
        destructiveAction: { buttonUnwired: true, clicked: false },
        shellScreenshot,
        openScreenshot,
        responsiveLayout,
      };
      break;
    }
    case "/dev/storybook/components/overlays/drawer": {
      const preview = page.locator(".threadline-ui[data-tl-theme]").first();
      const drawerContainer = page.locator(".tl-drawer-container");
      const dialog = page.getByRole("dialog");
      const trigger = preview.getByRole("button", { name: "Open audit filters", exact: true });
      await page.setViewportSize({ width: 1280, height: 900 });
      const shellScreenshot = await retainEvidence(
        testInfo,
        `drawer-shell-preview-${captureState}.png`,
        await page.screenshot({ animations: "disabled", fullPage: true }),
        "image/png",
        evidenceTarget,
      );
      const nativeDocumentation = await inspectOverlayNativeDocumentation(
        page,
        story.path as keyof typeof overlayNativeDocumentation,
        evidenceTarget.phase === "259" && evidenceTarget.state === "after",
      );
      const initialRoute = page.url();
      const initiallyOpen = await dialog.count();
      await expect(trigger).toBeVisible();
      expect(initiallyOpen, "the Drawer story must enter closed").toBe(0);
      await trigger.click();
      await expect(drawerContainer).toBeVisible();
      await expect(dialog).toBeVisible();
      const visibleLayers = await page.locator(".tl-modal-container, .tl-drawer-container").evaluateAll((layers) =>
        layers.filter((layer) => getComputedStyle(layer).display !== "none").length,
      );
      expect(visibleLayers, "the Drawer story must open only its own overlay layer").toBe(1);
      expect(
        await dialog.evaluate((element) => element.closest(".threadline-ui") !== null),
        "the actual Drawer sample must remain inside the Threadline product preview",
      ).toBe(true);
      await expect(dialog.getByRole("heading", { name: "Audit filter drawer", exact: true })).toBeVisible();
      await expect(dialog.locator("h2")).toHaveAttribute("id", "drawer-story-single-default-title");
      await expect(dialog).toHaveAttribute("aria-labelledby", "drawer-story-single-default-title");
      await expect(dialog).toHaveAttribute("aria-describedby", "drawer-story-single-default-description");
      await expect(dialog.getByLabel("Audit Action")).toHaveValue("ticket.reopened");
      await expect(dialog.locator("#drawer-action")).toHaveValue("ticket.reopened");
      if (evidenceTarget.phase === "259" && evidenceTarget.state === "before") {
        await expect(dialog).toContainText("Use Apply filters or Cancel to close this preview.");
      } else {
        await expect(dialog).toContainText("Filter the activity list to matching audit actions.");
      }
      const openScreenshot = await retainEvidence(
        testInfo,
        `drawer-open-${captureState}.png`,
        await page.screenshot({ animations: "disabled" }),
        "image/png",
        evidenceTarget,
      );
      await dialog.getByRole("button", { name: "Apply filters", exact: true }).click();
      await expect(drawerContainer).toHaveCount(0);
      await expect(dialog).toHaveCount(0);
      await expect(trigger).toBeVisible();
      expect(page.url(), "local Drawer controls must not navigate to a mounted filter route").toBe(initialRoute);

      scenario = {
        initialState: { openPanels: initiallyOpen, trigger: await trigger.innerText() },
        nativeDocumentation,
        openedState: {
          title: "Audit filter drawer",
          action: "ticket.reopened",
          visibleLayers,
          route: initialRoute,
        },
        closePaths: { applyFilters: { closed: true, routeUnchanged: true } },
        shellScreenshot,
        openScreenshot,
      };
      break;
    }
    default:
      scenario = { route: story.path, observed: false };
  }

  const artifact = await retainEvidence(
    testInfo,
    `${story.category}-scenario.json`,
    `${JSON.stringify({ route: story.path, fixtureMarker: story.marker, ...scenario }, null, 2)}\n`,
    "application/json",
    evidenceTarget,
  );
  return { ...scenario, artifact };
}

test.describe("operator Storybook maintainer lane", () => {
  test("date and time picker applies a keyboard-selected draft and respects the date range", async ({ page }) => {
    await page.goto(`${storybookIndexPath}/components/forms/date_time`);
    await page.locator("[data-phx-main].phx-connected").first().waitFor({ state: "attached" });

    const preview = page.locator("#selected-component");
    const field = preview.locator('input[type="datetime-local"]');
    const trigger = preview.getByRole("button", { name: "Open calendar" });
    const picker = preview.getByRole("dialog", { name: "Choose date and time" });

    await trigger.press("Enter");
    const selected = picker.locator('[data-calendar-day="2026-05-28"]');
    await expect(selected).toBeFocused();
    await expect(picker.locator('[data-calendar-day="2026-05-25"]')).toBeDisabled();
    await selected.press("ArrowRight");
    const next = picker.locator('[data-calendar-day="2026-05-29"]');
    await expect(next).toBeFocused();
    await next.press("Space");
    const time = picker.getByRole("group", { name: "Time (24-hour)", exact: true });
    const hours = time.getByRole("spinbutton", { name: "Hours" });
    const minutes = time.getByRole("spinbutton", { name: "Minutes" });
    const apply = picker.getByRole("button", { name: "Apply" });
    await hours.fill("12");
    await hours.press("ArrowUp");
    await minutes.fill("60");
    await expect(apply).toBeDisabled();
    await minutes.fill("45");
    await expect(field).toHaveValue("2026-05-28T00:00");
    await minutes.press("Enter");
    await expect(field).toHaveValue("2026-05-29T13:45");
    await expect(trigger).toBeFocused();

    await trigger.click();
    await picker.locator('[data-calendar-action="choose-month"]').click();
    await expect(picker.getByRole("group", { name: "Choose a month" })).toBeVisible();
    await page.keyboard.press("Escape");
    await expect(trigger).toBeFocused();
    await expect(field).toHaveValue("2026-05-29T13:45");

    await field.evaluate((element: HTMLInputElement) => {
      element.step = "0.125";
      element.min = "2026-05-29T13:45:15.5";
    });
    await trigger.click();
    const seconds = time.getByRole("textbox", { name: "Seconds" });
    await expect(seconds).toHaveValue("00");
    await seconds.fill("15.25");
    await expect(apply).toBeDisabled();
    await seconds.fill("15.6");
    await expect(apply).toBeDisabled();
    await seconds.fill("15,625");
    await apply.click();
    await expect(field).toHaveValue("2026-05-29T13:45:15.625");
    await expect(trigger).toBeFocused();
  });

  test("light/system Playwright lane includes only the bounded Storybook smoke", () => {
    const config = readFileSync(resolve(process.cwd(), "playwright.config.ts"), "utf8");

    expect(config).toContain("desktop-chromium-light");
    expect(config).toContain("operator-storybook\\.spec\\.ts");
    expect(config).not.toContain("operator-.*\\.spec\\.ts");
  });

  test("renders the Storybook index with local assets and Threadline framing", async ({
    page,
  }) => {
    await page.goto(storybookIndexPath);

    await expect(page).toHaveURL(/\/dev\/storybook/);
    await expect(page.locator("body")).toContainText(/Storybook|Threadline/i);
    await expect(
      page.locator(
        '[href*="/dev/storybook/assets"], [src*="/dev/storybook/assets"]',
      ).first(),
    ).toBeAttached();
  });

  test("Acme investigation links Timeline, transaction, and row history in order", async ({ page }) => {
    await page.goto(storybookRouteForSourceRef("catalog-acme-4521-investigation-flow"));

    const flow = page.locator(".psb-investigation-flow");
    await expect(flow).toBeVisible();
    const transactionStep = flow.locator("#investigation-step-transaction");
    const stepLink = transactionStep.getByRole("heading", { name: "Inspect the transaction" }).getByRole("link");
    await stepLink.click();
    await expect(page).toHaveURL(/#investigation-step-transaction$/);
    await expect(transactionStep.getByRole("heading", { level: 1 })).toHaveText("Transaction");
    const relayDeskShortcut = flow
      .locator("#investigation-step-relaydesk")
      .getByRole("link", { name: "Acme ticket #4521 timeline", exact: true });
    await relayDeskShortcut.click();
    await expect(page).toHaveURL(/#investigation-step-timeline$/);

    const timeline = flow.locator("#investigation-step-timeline");
    const search = timeline.getByRole("search");
    for (const label of ["Table", "Actor kind", "Actor ID", "From (UTC)", "To (UTC)"]) {
      await expect(search.getByLabel(label, { exact: true })).toBeVisible();
    }
    await expect(search.getByLabel("From (UTC)", { exact: true })).toHaveValue("");
    await expect(search.getByLabel("To (UTC)", { exact: true })).toHaveValue("");
    await expect(timeline.getByRole("region", { name: "Active Timeline filters" })).toContainText("walk-acme-4521-close");

    const advanced = search.locator(".tl-timeline-more-filters");
    const moreFilters = advanced.locator("summary");
    await expect(moreFilters).toHaveText("More filters");
    const requestOrJobID = advanced.getByLabel("Request or job ID", { exact: true });
    await expect(advanced).toHaveAttribute("open", "");
    await expect(requestOrJobID).toBeVisible();
    await expect(requestOrJobID).toHaveValue("walk-acme-4521-close");
    await expect(advanced.getByLabel("Schema", { exact: true })).toBeVisible();
    await moreFilters.click();
    await expect(requestOrJobID).toBeHidden();
    await moreFilters.click();
    await expect(requestOrJobID).toHaveValue("walk-acme-4521-close");
    await moreFilters.click();

    const ticketUpdate = timeline.getByTestId("timeline-row").filter({ hasText: "UPDATE" });
    await expect(ticketUpdate.getByText("tickets", { exact: true })).toBeVisible();
    await ticketUpdate.click({ position: { x: 4, y: 12 } });
    await expect(page).toHaveURL(/#investigation-step-transaction$/);
    await expect(flow.locator("#investigation-step-transaction")).toBeVisible();

    await flow.locator("#investigation-step-transaction").getByRole("link", { name: "Row history", exact: true }).click();
    await expect(page).toHaveURL(/#investigation-step-history$/);
    await expect(flow.getByTestId("row-history-drawer")).toBeVisible();

    await flow.getByRole("link", { name: "Close", exact: true }).click();
    await expect(page).toHaveURL(/#investigation-step-transaction$/);
    await flow.locator('#investigation-step-transaction a[href="#investigation-step-timeline"]').click();
    await expect(page).toHaveURL(/#investigation-step-timeline$/);
  });

  test("Phase258 Coverage mounted verdict evidence", async ({ page }, testInfo) => {
    const target = phase258EvidenceTarget();
    test.skip(!target, "Phase 258 mounted evidence runs only when its explicit capture environment is selected.");
    if (target === null) return;

    const finishResourceCapture = beginResourceCapture(page);
    await login(page);
    await page.goto(coverageMountedPath);
    await expect(page).toHaveURL(/\/audit\/coverage\?schema=public$/);
    await expect(page.getByRole("heading", { name: "Audit coverage" })).toBeVisible();
    await expect(page.getByRole("region", { name: "Selected schema readiness" })).toBeVisible();

    const resources = await finishResourceCapture();
    const identity = collectPhase258ServingIdentity(page, coverageMountedPath, resources, target);
    const identityArtifact = await retainEvidence(
      testInfo,
      "coverage-mounted-process-and-source.json",
      `${JSON.stringify(identity, null, 2)}\n`,
      "application/json",
      target,
    );
    assertPhase258ServingIdentity(identity);

    const inlineAssets = await collectServedInlineAssets(page);
    const assetsArtifact = await retainEvidence(
      testInfo,
      "coverage-mounted-served-assets.json",
      `${JSON.stringify(inlineAssets, null, 2)}\n`,
      "application/json",
      target,
    );
    assertServedInlineAssets(inlineAssets);

    const observation = await collectCoverageMountedEvidence(page, testInfo, target);
    console.info(
      `[phase-258 mounted baseline] identity=${identityArtifact} assets=${assetsArtifact} observation=${observation.artifact}`,
    );
  });

// What a story shows once it has opened in the browser. The test after the
// catalog fails on a key that names no story, so a renamed story cannot leave its
// assertions behind, unrun.
const exportJobsIn = (preview: Locator) => preview.locator('[data-testid="export-job"]');
const exportJobCount = (count: number) => async (preview: Locator) => {
  await expect(exportJobsIn(preview)).toHaveCount(count);
};
const showsText = (text: string) => async (preview: Locator) => {
  await expect(preview).toContainText(text);
};
const showsAlert = (text: string) => async (preview: Locator) => {
  await expect(preview.getByRole("alert").filter({ hasText: text })).toBeVisible();
};
const noExportJobs = async (preview: Locator) => {
  await expect(exportJobsIn(preview)).toHaveCount(0);
  await expect(preview.getByRole("heading", { name: "No export jobs", exact: true })).toBeVisible();
};
const longExportId = "req_4521_carrier_return_label_regenerate_fr_CA_c786935f20e84a2d8cf5bd62be498113";
const longExportCorrelation =
  "The first return label expired before the customer could print it. Maya Chen reopened ticket #4521 and requested a replacement from the carrier.";
const longExportJob = (jobId: string) => async (preview: Locator) => {
  const jobs = exportJobsIn(preview);
  await expect(jobs).toHaveCount(1);
  await expect(jobs.first()).toHaveAttribute("id", jobId);
  const copiedValues = await jobs.first().locator("code[data-tl-copy]").evaluateAll((elements) =>
    elements.map((element) => element.getAttribute("data-tl-copy")),
  );
  expect(copiedValues).toContain(longExportCorrelation);
};

// Every Audit cleanup story keeps its page heading, and shows one thing of its own.
const cleanupScreen = (title: string, shows: (preview: Locator) => Promise<void>) => async (preview: Locator) => {
  await expect(preview).toHaveAttribute("data-tl-theme", "storybook");
  await expect(preview.getByRole("heading", { level: 1 })).toHaveText(title);
  await shows(preview);
};
const cleanupHistory = (shows: (preview: Locator) => Promise<void>) =>
  cleanupScreen("Audit cleanup", async (preview) => {
    await expect(preview.getByRole("heading", { name: "Recent cleanups", exact: true })).toBeVisible();
    await shows(preview);
  });
const startCleanup = (shows: (preview: Locator) => Promise<void>) => cleanupScreen("Start a cleanup", shows);

const storyExpectations: Record<string, (preview: Locator) => Promise<void>> = {
  "groups/detail_header": async (preview) => {
    await expect(preview.getByRole("heading", { name: "ReplyDock ticket #4521", exact: true })).toBeVisible();
    await expect(preview.getByRole("heading", { name: "Reply added", exact: true })).toBeVisible();
    const reference = preview.getByRole("button", { name: "Copy request or job ID" });
    await expect(reference).toHaveAttribute("title", /req_4521_reply_and_close/);
    await expect(preview.locator("details")).toHaveCount(0);
  },

  "sections/exports/empty": noExportJobs,
  "sections/exports/error": showsAlert("Export history could not be loaded"),
  "sections/exports/denied": showsText("You don’t have access to exports."),
  "sections/exports/many": exportJobCount(4),
  "sections/exports/long_text": longExportJob(`operation-exports-long-text-job-${longExportId}`),
  "sections/exports/scoped_unavailable": showsText("Export job history isn’t available for this scoped view."),

  "screens/exports/ready_to_download": async (preview) => {
    await expect(exportJobsIn(preview)).toHaveCount(1);
    await expect(exportJobsIn(preview).first()).toContainText("Completed");
  },
  "screens/exports/no_exports_yet": noExportJobs,
  "screens/exports/history_cant_load": showsAlert("Export history could not be loaded"),
  "screens/exports/no_access": showsText("You don’t have access to exports."),
  "screens/exports/file_unavailable": async (preview) => {
    await expect(exportJobsIn(preview)).toHaveCount(1);
    await expect(exportJobsIn(preview).first()).toContainText("File unavailable");
  },
  "screens/exports/preparing_and_failed": exportJobCount(4),
  "screens/exports/long_ids_and_filters": async (preview) => {
    await expect(exportJobsIn(preview)).toHaveCount(1);
    const copiedValues = await exportJobsIn(preview).first().locator("code[data-tl-copy]").evaluateAll((elements) =>
      elements.map((element) => element.getAttribute("data-tl-copy")),
    );
    expect(copiedValues).toContain(longExportCorrelation);
  },
  "screens/exports/read_only_support_view": showsText("Export job history isn’t available for this scoped view."),
  "screens/exports/expired": async (preview) => {
    await expect(exportJobsIn(preview)).toHaveCount(1);
    await expect(exportJobsIn(preview).first()).toContainText("Export expired");
    await expect(preview.getByRole("link", { name: "Download export" })).toHaveCount(0);
  },
  "screens/exports/from_results_invalid_filters": showsAlert("Results filters couldn’t be applied."),

  "screens/evidence/every_kind": async (preview) => {
    await expect(preview.locator("article.tl-evidence__record")).toHaveCount(6);
    await expect(preview.getByRole("link", { name: "Check coverage" })).toHaveCount(1);
  },
  "screens/evidence/failed_export": async (preview) => {
    await expect(preview).toContainText("Failed export");
    await expect(preview.getByRole("link", { name: "Open exports" })).toHaveCount(1);
  },
  "screens/evidence/unsupported_result": async (preview) => {
    await expect(preview).toContainText("Unsupported");
    await expect(preview).toContainText("Custom or unrecognized recorded metadata (values hidden).");
  },

  "screens/redaction/tables_not_configured": showsText("2 deployed tables have no configured policy to compare."),

  "screens/retention/ordinary": cleanupHistory(showsText("Completed")),
  "screens/retention/empty": cleanupHistory(async (preview) => {
    await expect(preview.getByRole("heading", { name: "No cleanups recorded", exact: true })).toBeVisible();
  }),
  "screens/retention/error": cleanupHistory(showsAlert("Cleanup history could not be loaded")),
  "screens/retention/partial": cleanupHistory(showsText("Not started")),
  "screens/retention/many": cleanupHistory(showsText("Failed")),
  "screens/retention/long_text": cleanupHistory(async (preview) => {
    await expect(preview).toContainText("2147483647");
    await expect(preview).toContainText(`service_account/${longExportId}`);
  }),
  "screens/retention/loading": cleanupHistory(showsText("Loading cleanup history…")),
  "screens/retention/running": cleanupHistory(showsText("recorded so far")),
  "screens/retention/already_running": cleanupHistory(showsText("A cleanup is already running")),
  "screens/retention/cleanup_off": cleanupHistory(showsText("Automatic cleanup is off")),
  "screens/retention/not_running": cleanupScreen("Audit cleanup", showsText("until your app starts the cleanup job")),
  "screens/retention/saved_results": cleanupHistory(async (preview) => {
    await expect(preview.getByRole("heading", { name: "Cleanup results", exact: true })).toBeVisible();
  }),
  "screens/retention/saved_results_cant_load": cleanupHistory(showsText("Cleanup results could not be loaded")),
  "screens/retention/denied": async (preview) => {
    await expect(preview).toContainText("Audit cleanup isn’t turned on");
  },
  "screens/retention/start_cleanup/loading": startCleanup(async (preview) => {
    await expect(preview.getByRole("status").filter({ hasText: "Estimating deletions" })).toBeVisible();
  }),
  "screens/retention/start_cleanup/zero": startCleanup(async (preview) => {
    await expect(preview).toContainText("Nothing to delete");
    await expect(preview.getByRole("button", { name: "Start the cleanup" })).toHaveCount(0);
  }),
  "screens/retention/start_cleanup/records_to_delete": startCleanup(async (preview) => {
    await expect(preview.getByRole("button", { name: "Start the cleanup" })).toHaveCount(1);
  }),
  "screens/retention/start_cleanup/estimate_failed": startCleanup(showsText("The deletion estimate isn’t available.")),
  "screens/retention/start_cleanup/start_refused": startCleanup(showsText("your request couldn’t be recorded")),
  "screens/retention/start_cleanup/start_unconfirmed": startCleanup(showsAlert("It may still be queued.")),
  "screens/retention/start_cleanup/cleanup_active": startCleanup(async (preview) => {
    const start = preview.getByRole("button", { name: "Start the cleanup" });
    await expect(start).toBeDisabled();
    await expect(start).toHaveAccessibleDescription(/wait for it to finish before you start another/);
  }),
  "screens/retention/start_cleanup/confirm": startCleanup(async (preview) => {
    await expect(preview.getByRole("dialog")).toContainText("This action cannot be undone.");
  }),
  "screens/retention/start_cleanup/name_did_not_match": startCleanup(async (preview) => {
    await expect(preview.getByRole("dialog")).toContainText("The policy name did not match.");
  }),
};

async function exercisePhase261CatalogRoute(
  page: Page,
  testInfo: TestInfo,
  story: (typeof phase261CatalogStories)[number],
  expectedContent?: string,
) {
  const target = evidenceTargetForStory(testInfo, story.path);
  const caseKey = testInfo.title.replace(/[^a-zA-Z0-9-]/g, "-").toLowerCase();
  const storySource = readFileSync(resolve(repositoryRoot, story.sourcePath), "utf8");
  const finishResourceCapture = beginResourceCapture(page);
  await page.setViewportSize({ width: 1280, height: 900 });
  const legacyGuideRoutes = new Set([
    "/dev/storybook/forms/field",
    "/dev/storybook/data_display/data_table",
  ]);
  const currentBeforeGuideCapture =
    process.env.THREADLINE_PHASE261_CAPTURE_STATE === "before" && legacyGuideRoutes.has(story.path);
  const archivedExample = story.routeKey.startsWith("components/guides/") || [
    "components/data/data_panel",
    "components/data/stale_banner",
    "components/forms/combobox",
    "components/forms/label",
    "components/forms/field",
    "components/forms/error_summary",
    "components/forms/radio",
    "components/forms/switch",
    "components/page/tabs",
  ].includes(story.routeKey);

  await page.goto(currentBeforeGuideCapture || archivedExample ? story.path : storybookIndexPath);
  if (archivedExample) {
    const sidebar = page.locator("#psb-sidebar");
    await expect(sidebar.locator('[phx-value-path$="/components/guides"]')).toHaveCount(0);
    await expect(sidebar.locator(`a[href="${story.path}"]`)).toHaveCount(0);
  } else if (!currentBeforeGuideCapture) {
    await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
    const routeLink = page.locator(`a[href="${story.path}"]`).first();
    const sidebar = page.locator("#psb-sidebar nav");
    // Locate the folder by its unique `phx-value-path`, never by its visible
    // label: distinct folders legitimately share a label ("Audit cleanup" exists
    // under both User Flows and Screens), and text lookup would be ambiguous.
    // The visible label is still asserted, against the folder's `_.index.exs`.
    const ensureFolderOpen = async (folderKey: string) => {
      const folder = sidebar.locator(`[phx-value-path="${storybookIndexPath}/${folderKey}"]`).first();
      await expect(folder, `${folderKey} must be discoverable in the native Storybook sidebar`).toBeVisible();
      await expect(folder, `${folderKey} must carry its index folder name`).toHaveText(storybookFolderLabel(folderKey));
      if ((await folder.getAttribute("phx-click")) === "open-folder") {
        await folder.click();
        await expect.poll(() => folder.getAttribute("phx-click"), { timeout: 15_000 }).toBe("close-folder");
      }
    };
    // Open each ancestor folder from the top down (Screens → Results,
    // Audit cleanup, Start a cleanup, ...).
    const folderChain = story.routeKey.split("/").slice(0, -1);
    for (let depth = 1; depth <= folderChain.length; depth += 1) {
      if (await routeLink.isVisible()) break;
      await ensureFolderOpen(folderChain.slice(0, depth).join("/"));
    }
    await expect(routeLink, `${story.path} must be a native Storybook link`).toBeVisible();
    await routeLink.focus();
    await expect(routeLink, "native Storybook links must be keyboard reachable").toBeFocused();
    await page.keyboard.press("Enter");
    await expect.poll(() => new URL(page.url()).pathname, { timeout: 15_000 }).toBe(story.path);
  }
  await expect.poll(() => new URL(page.url()).pathname, { timeout: 15_000 }).toBe(story.path);
  await expect(page.locator("#psb-live-container")).toBeVisible();
  // Decide preview vs. documentation from what the story actually rendered, not
  // from a marker string in its source: stories may render a live preview through
  // a helper module (RetentionPreview, InvestigationPreview, operator_screen)
  // without naming `threadline_preview` themselves.
  await expect(
    page.locator(".threadline-ui[data-tl-theme], [data-storybook-guide]").first(),
    `${story.path} must render either a Threadline preview or a documentation page`,
  ).toBeVisible();
  const hasThreadlinePreview = (await page.locator(".threadline-ui[data-tl-theme]").count()) > 0;
  if (currentBeforeGuideCapture) {
    await inspectPageStoryDocumentation(page, story.path as keyof typeof pageStoryDocumentation);
  } else if (hasThreadlinePreview) {
    await expect(page.locator(".threadline-ui[data-tl-theme]:visible").first()).toBeVisible();
  } else {
    expect(storySource).toContain("Storybook documentation only.");
    await inspectPageStoryDocumentation(page, story.path as keyof typeof pageStoryDocumentation);
    await expect(page.locator("[data-storybook-guide]").first()).toBeVisible();
    await expect(page.locator(".threadline-ui[data-tl-theme]")).toHaveCount(0);
  }
  if (expectedContent) {
    await expect(page.locator(".threadline-ui[data-tl-theme]:visible").first()).toContainText(expectedContent);
  }

  // Looked up by exact route key, outside every branch above, so that a story
  // with assertions cannot skip them.
  await storyExpectations[story.routeKey]?.(page.locator(".threadline-ui[data-tl-theme]:visible").first());

  const sourceOwners = story.sourceRefs.map((reference) => {
    const source = readFileSync(resolve(repositoryRoot, reference.path), "utf8");
    expect(source, `inventory locator ${reference.id} must resolve`).toContain(reference.locator);
    return {
      id: reference.id,
      path: reference.path,
      locator: reference.locator,
      sha256: sha256(source),
    };
  });
  const resources = await finishResourceCapture();
  const servingIdentity = collectServingIdentity(page, story.path, resources);
  assertServingIdentity(servingIdentity);
  expect(servingIdentity.candidate.sourceDigests[story.sourcePath]).toMatch(/^[a-f0-9]{64}$/);

  const servingIdentityArtifact = await retainEvidence(
    testInfo,
    `phase261-${caseKey}-serving-identity.json`,
    `${JSON.stringify(servingIdentity, null, 2)}\n`,
    "application/json",
    target,
  );
  const observations = [];
  const screenshots = [];
  for (const width of [320, 375, 1280]) {
    for (const shellMode of ["light", "dark"] as const) {
      await page.setViewportSize({ width, height: 900 });
      await setStorybookColorMode(page, shellMode);
      const layout = await page.evaluate(() => {
        const documentWidth = document.documentElement.clientWidth;
        const visiblePreviews = Array.from(
          document.querySelectorAll<HTMLElement>(".threadline-ui[data-tl-theme]"),
        ).filter((element) => {
          const styles = getComputedStyle(element);
          const bounds = element.getBoundingClientRect();
          return (
            styles.display !== "none" &&
            styles.visibility !== "hidden" &&
            bounds.width > 0 &&
            bounds.height > 0
          );
        });
        const previewRects = visiblePreviews.map((element) => {
          const bounds = element.getBoundingClientRect();
          return { left: bounds.left, right: bounds.right, width: bounds.width };
        });
        return {
          viewportWidth: window.innerWidth,
          documentWidth,
          documentScrollWidth: document.documentElement.scrollWidth,
          previewRects,
          productThemes: visiblePreviews.map((element) => element.dataset.tlTheme ?? ""),
          cssZoom: getComputedStyle(document.documentElement).zoom,
          visualViewportScale: window.visualViewport?.scale ?? null,
          devicePixelRatio: window.devicePixelRatio,
        };
      });
      expect(layout.viewportWidth).toBe(width);
      expect(layout.documentScrollWidth).toBeLessThanOrEqual(layout.documentWidth);
      if (hasThreadlinePreview && !currentBeforeGuideCapture) {
        expect(layout.previewRects.length).toBeGreaterThan(0);
        expect(
          layout.previewRects.every((bounds) => bounds.left >= -1 && bounds.right <= layout.documentWidth + 1),
        ).toBe(true);
        expect(layout.productThemes.every(Boolean)).toBe(true);
      } else {
        expect(layout.previewRects).toEqual([]);
        expect(layout.productThemes).toEqual([]);
      }

      if (capturingEvidence) {
        const screenshot = await retainEvidence(
          testInfo,
          `phase261-${caseKey}-${width}-${shellMode}.png`,
          await page.screenshot({ animations: "disabled", fullPage: true }),
          "image/png",
          target,
        );
        screenshots.push({ viewport: width, shellMode, path: screenshot });
      }
      observations.push({ shellMode, ...layout });
    }
  }

  const receipt = {
    phase: 261,
    captureState: target.state,
    captureId: target.runId,
    route: story.path,
    previewBoundary: hasThreadlinePreview ? "threadline-ui" : "native-documentation",
    sourceOwners,
    servingAppIdentity: servingIdentity,
    observations,
    screenshots,
    comparisonLimits: [
      "Static Storybook previews establish presentation and native navigation only.",
      "Mounted routes retain authorization, database reads, refresh, downloads, focus lifecycle and mutations.",
      "Managed browser chrome zoom is not observable; CSS zoom, visual viewport scale and device scale are recorded.",
    ],
  };
  const receiptArtifact = await retainEvidence(
    testInfo,
    `phase261-${caseKey}-responsive.json`,
    `${JSON.stringify(receipt, null, 2)}\n`,
    "application/json",
    target,
  );
  expect(receiptArtifact.startsWith(`${target.artifactPrefix}/${target.runId}-`)).toBe(true);
  console.info(`[phase-261 catalog] route=${story.path} identity=${servingIdentityArtifact} receipt=${receiptArtifact}`);
}

test("Phase261 native discovery", async ({ page }, testInfo) => {
  const buttonStory = phase261CatalogStories.find(
    (story) => story.routeKey === "components/actions/button",
  );
  if (!buttonStory) throw new Error("The canonical inventory has no Button Storybook source owner");

  await exercisePhase261CatalogRoute(
    page,
    testInfo,
    buttonStory,
    "Apply",
  );
});

for (const story of phase261CatalogStories) {
  test(`Phase261 catalog ${story.routeKey}`, async ({ page }, testInfo) => {
    // The catalog sets its own widths and themes, so on the phone project it
    // repeats the desktop run. operator-storybook-render.spec.ts opens every
    // story on the phone and fits it at these widths. A capture records both.
    test.skip(
      testInfo.project.name === "mobile-chromium" && !capturingEvidence,
      "operator-storybook-render.spec.ts checks each story on the phone.",
    );
    await exercisePhase261CatalogRoute(page, testInfo, story);
  });
}

test("every per-story assertion names a story in the catalog", () => {
  const catalog = new Set(phase261CatalogStories.map((story) => story.routeKey));
  expect(Object.keys(storyExpectations).filter((routeKey) => !catalog.has(routeKey))).toEqual([]);
});

test("primitive folder names open their component directories", async ({ page, isMobile }) => {
  // The native sidebar is `hidden lg:block`; folder links only exist in the
  // desktop layout. The desktop project covers this affordance.
  test.skip(isMobile, "The Storybook sidebar folder links are desktop-only.");
  await page.goto("/dev/storybook/components/actions/button");
  await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
  const sidebar = page.locator("#psb-sidebar nav");
  await expect(sidebar.getByText("Guides", { exact: true })).toHaveCount(0);

  for (const folder of ["Actions", "Display", "Forms", "Data", "Page", "Overlays"]) {
    const path = `/dev/storybook/components/${folder.toLowerCase()}`;
    const link = sidebar.getByRole("link", { name: folder, exact: true });
    await expect(link).toHaveAttribute("href", path);
    await link.press("Enter");
    await page.waitForURL((url) => url.pathname === path);
    const directory = page.getByRole("navigation", { name: `${folder} components`, exact: true });
    await expect(directory.getByRole("link").first()).toBeVisible();
    const hrefs = await directory.getByRole("link").evaluateAll((links) =>
      links.map((link) => link.getAttribute("href")),
    );
    expect(hrefs.every((href) => href?.startsWith(`${path}/`))).toBe(true);
    // Mirrors `@archived_catalog_paths` in lib/threadline_phoenix_web/storybook.ex.
    const archivedNames = ["data_panel", "stale_banner", "combobox", "error_summary", "field", "label", "radio", "switch", "tabs"];
    expect(hrefs.some((href) => archivedNames.some((name) => href?.endsWith(`/${name}`)))).toBe(false);
    await expect(directory.locator(".threadline-ui")).toHaveCount(0);
  }

  const tooltipPath = "/dev/storybook/components/overlays/tooltip";
  await page.getByRole("navigation", { name: "Overlays components" })
    .getByRole("link", { name: "Tooltip", exact: true }).click();
  await page.waitForURL((url) => url.pathname === tooltipPath);
  await expect(page.getByRole("heading", { name: "Tooltip", exact: true })).toBeVisible();

  const tabsPath = "/dev/storybook/components/page/tabs";
  await page.goto(tabsPath);
  await expect(page.getByRole("heading", { name: "Tabs", exact: true })).toBeVisible();
  await expect(sidebar.locator(`a[href="${tabsPath}"]`)).toHaveCount(0);
});

// An overlay drawn open where it stands must not behave as an open overlay: it
// takes no focus, locks no scroll, and on a phone nothing of it is cut off.
for (const story of ["sections/search_tools", "sections/delete_saved_search"]) {
  test(`${story} draws its overlays in place without taking focus or page scroll`, async ({ page }) => {
    await page.setViewportSize({ width: 320, height: 800 });
    await page.goto(`/dev/storybook/${story}`);
    await expect(page.locator("[data-phx-main].phx-connected")).toBeAttached();

    const dialogs = page.locator('.tl-storybook-contained-dialog :is(.tl-drawer-wrapper, .tl-modal-wrapper)[role="dialog"]');
    const sections = await page.locator("section.psb-user-flow__step").count();
    await expect(dialogs).toHaveCount(sections);
    // A mount command would have focused the dialog by now.
    await page.waitForTimeout(500);

    const found = await dialogs.evaluateAll((elements) => ({
      nothingFocused: document.activeElement === document.body,
      scrollLocked: document.body.classList.contains("overflow-hidden"),
      dialogs: elements.map((dialog) => {
        const panel = dialog.querySelector<HTMLElement>(":scope > :is(.tl-drawer, .tl-modal)")!;
        const box = panel.getBoundingClientRect();
        const preview = dialog.closest(".tl-storybook-contained-dialog")!.getBoundingClientRect();
        return {
          id: dialog.id,
          drawn: box.width > 0 && box.height > 0,
          modal: dialog.hasAttribute("aria-modal"),
          events: dialog.querySelectorAll("[phx-click], [phx-submit], a[href^='/audit']").length,
          outsidePreview: Math.max(preview.left - box.left, box.right - preview.right, preview.top - box.top, box.bottom - preview.bottom, 0),
          cutHeight: panel.scrollHeight - panel.clientHeight,
          cutWidth: panel.scrollWidth - panel.clientWidth,
        };
      }),
    }));

    expect(found.nothingFocused, "nothing takes focus on load").toBe(true);
    expect(found.scrollLocked, "the page is not scroll locked").toBe(false);
    for (const dialog of found.dialogs) {
      expect(dialog, dialog.id).toMatchObject({ drawn: true, modal: false, events: 0 });
      expect(dialog.outsidePreview, `${dialog.id} stays inside its preview`).toBeLessThanOrEqual(1);
      expect(dialog.cutHeight, `${dialog.id} is whole from top to bottom`).toBeLessThanOrEqual(1);
      expect(dialog.cutWidth, `${dialog.id} is whole from side to side`).toBeLessThanOrEqual(1);
    }
  });
}

test("drawer preview keeps clipboard feedback compact at the bottom right", async ({ page }) => {
  await page.context().grantPermissions(["clipboard-read", "clipboard-write"]);
  await page.goto("/dev/storybook/components/overlays/row_history_drawer#long-values");
  await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);

  const preview = page.locator("#long-values-component");
  const drawer = preview.locator(".tl-row-history-drawer");
  await drawer.getByRole("button", { name: "Copy delivery_reference", exact: true }).click();
  const toast = preview.locator(".tl-copy-toast");
  await expect(toast.getByRole("status").locator(".tl-toast__body")).toHaveText("Copied to clipboard");

  const canvas = preview.locator(".tl-storybook-row-history-preview");
  const [toastBox, canvasBox] = await Promise.all([toast.boundingBox(), canvas.boundingBox()]);
  expect(toastBox!.height).toBeLessThan(80);
  const bottomInset = canvasBox!.y + canvasBox!.height - toastBox!.y - toastBox!.height;
  const rightInset = canvasBox!.x + canvasBox!.width - toastBox!.x - toastBox!.width;
  for (const inset of [bottomInset, rightInset]) {
    expect(inset).toBeGreaterThanOrEqual(0);
    expect(inset).toBeLessThan(32);
  }
});

test("transaction summary handles optional facts, long references, and unavailable data", async ({ page }) => {
  await page.context().grantPermissions(["clipboard-read", "clipboard-write"]);
  await page.goto("/dev/storybook/sections/transaction_summary");
  await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);

  const ordinary = page.locator("#ticket-reply").getByRole("region", { name: "Transaction summary" });
  await expect(ordinary.getByRole("heading", { level: 1 })).toHaveText("Acme ticket #4521");
  await expect(ordinary.locator(".tl-transaction-summary__facts dt")).toHaveText(["Actor", "Captured", "Audit action"]);
  const timestamp = ordinary.getByRole("button", { name: /^Copy exact captured time/ });
  const tooltip = ordinary.getByRole("tooltip", { includeHidden: true });
  // The story renders on the server's clock. A time outside the current UTC year shows its year.
  const year = new Date().getUTCFullYear() === 2026 ? "" : ", 2026";
  await expect(timestamp.locator("time")).toHaveText(`May 26${year}, 2:30 PM UTC`);
  await expect(ordinary.locator("details")).toHaveCount(0);
  await expect(tooltip).toBeHidden();
  await timestamp.focus();
  await expect(tooltip).toBeVisible();
  await expect(tooltip).toHaveText("2026-05-26T14:30:00Z");
  await page.keyboard.press("Escape");
  await expect(tooltip).toBeHidden();
  if (await page.evaluate(() => matchMedia("(hover: hover)").matches)) {
    await timestamp.evaluate((element: HTMLElement) => element.blur());
    await timestamp.hover();
    await expect(tooltip).toBeVisible();
    await expect(timestamp).toHaveCSS("text-decoration-line", "none");
  }
  await timestamp.click();
  await expect.poll(() => page.evaluate(() => navigator.clipboard.readText())).toBe("2026-05-26T14:30:00Z");
  const transactionId = ordinary.getByRole("button", { name: "Copy transaction ID" });
  const requestId = ordinary.getByRole("button", { name: "Copy request or job ID" });
  const [requestRow, transactionRow] = await Promise.all(
    [requestId, transactionId].map((button) => button.locator("xpath=../..").boundingBox()),
  );
  expect(transactionRow!.y).toBeGreaterThanOrEqual(requestRow!.y + requestRow!.height);
  expect(transactionRow!.x).toBeCloseTo(requestRow!.x);
  await expect(transactionId).toHaveAttribute("data-tl-copy", "ba526824-0f20-40c6-a1e0-996bd9ede650");
  await transactionId.press("Enter");
  await expect.poll(() => page.evaluate(() => navigator.clipboard.readText())).toBe(
    "ba526824-0f20-40c6-a1e0-996bd9ede650",
  );

  const numericActor = page.locator("#integer-actor-id").getByRole("button", { name: "Copy actor ref" });
  await expect(numericActor).toHaveText("user/8431905117");
  await numericActor.press("Enter");
  await expect.poll(() => page.evaluate(() => navigator.clipboard.readText())).toBe("user/8431905117");

  const captureOnly = page.locator("#capture-only").getByRole("region", { name: "Transaction summary" });
  await expect(captureOnly).toContainText("Unknown");
  await expect(captureOnly.locator("dt")).toHaveText(["Actor", "Captured", "Transaction ID"]);

  await page.setViewportSize({ width: 320, height: 900 });
  const imported = page.locator("#long-references").getByRole("region", { name: "Transaction summary" });
  await expect(imported.getByRole("heading", { level: 1 })).toContainText("東京");
  const overflow = await imported.evaluate((element) => element.scrollWidth - element.clientWidth);
  expect(overflow).toBeLessThanOrEqual(1);
  await imported.getByRole("button", { name: "Copy request or job ID" }).press("Enter");
  await expect.poll(() => page.evaluate(() => navigator.clipboard.readText())).toBe(
    "acme-enterprise-support-translation-sync-2026-05-26-apac-import-260491",
  );

  const unavailable = page.locator("#transaction-unavailable");
  await expect(unavailable.getByText("Transaction details unavailable")).toBeVisible();
  await expect(unavailable.getByRole("link", { name: "Open timeline" })).toHaveAttribute(
    "href",
    "/dev/storybook/screens/timeline/several_changes_one_transaction",
  );

  await page.goto("/dev/storybook/sections/audit_changes#similar-ticket-updates");
  const integerRecord = page
    .locator("#similar-ticket-updates")
    .getByRole("button", { name: "Copy record ID" })
    .and(page.locator('button[data-tl-copy="4817"]'));
  await expect(integerRecord).toHaveText("4817");
  await integerRecord.press("Enter");
  await expect.poll(() => page.evaluate(() => navigator.clipboard.readText())).toBe("4817");
});

test("rapid clipboard copies replace the toast in place", async ({ page }) => {
  await page.context().grantPermissions(["clipboard-read", "clipboard-write"]);
  await page.goto("/dev/storybook/groups/clipboard_feedback#copy-a-reference");
  await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
  const preview = page.locator("#copy-a-reference");
  const toast = preview.locator(".tl-copy-toast");
  await preview.getByRole("button", { name: "Copy delivery reference" }).click();
  await expect(toast.locator(".tl-toast__body")).toHaveText("Copied to clipboard");
  const first = await toast.elementHandle();
  await preview.getByRole("button", { name: "Copy ticket ID" }).click();
  await expect.poll(() => first!.evaluate((element) => element.isConnected)).toBe(false);
  await expect(toast).toHaveCount(1);
  await expect(toast.locator(".tl-toast__body")).toHaveText("Copied to clipboard");
  await expect.poll(() => page.evaluate(() => navigator.clipboard.readText())).toBe("4521");
  await expect(toast).toHaveCount(0, { timeout: 6_000 });
});

for (const story of phase260FocusedStories) {
  test(`Phase260 focused component ${story.name} (${story.routeKey})`, async ({ page, isMobile }, testInfo) => {
    if (story.variations.some((variation) => "inlineReferenceValue" in variation)) {
      await page.context().grantPermissions(["clipboard-read", "clipboard-write"]);
    }
    const evidenceTarget = evidenceTargetForStory(testInfo, story.path);
    const route = `${story.path}`;
    await page.setViewportSize({ width: 1280, height: 900 });
    const finishResourceCapture = beginResourceCapture(page);
    await page.goto(route);
    const resources = await finishResourceCapture();
    const servingIdentity = collectServingIdentity(page, story.path, resources);
    assertServingIdentity(servingIdentity);
    await expect(page.locator("[data-phx-main][data-phx-root-id]")).toHaveClass(/phx-connected/);

    if (evidenceTarget.phase === "260") {
      expect(evidenceTarget.state).toBe("after");
      expect(servingIdentity.candidate.dirtyPaths, "Phase260 captures must identify a committed clean source revision").toEqual([]);
      expect(servingIdentity.candidate.revision).toMatch(/^[a-f0-9]{40}$/);
      expect(servingIdentity.candidate.sourceDigests[story.sourcePath]).toMatch(/^[a-f0-9]{64}$/);
      expect(servingIdentity.candidate.sourceDigests[story.productionSourcePath]).toMatch(/^[a-f0-9]{64}$/);
    }

    const servingIdentityArtifact = await retainEvidence(
      testInfo,
      `${story.routeKey}-serving-identity.json`,
      `${JSON.stringify(servingIdentity, null, 2)}\n`,
      "application/json",
      evidenceTarget,
    );
    const documentation = await inspectPhase260VariationDocumentation(page, story);
    const firstAnchor = documentation.variations[0];
    await page.goto(`${story.path}${firstAnchor.href}`);
    await expect(page.locator(`[id="${firstAnchor.targetId}"]`), "the first native variation link opens directly").toBeInViewport();
    expect(page.url().endsWith(firstAnchor.href), "the direct variation link remains in the Storybook route").toBe(true);

    const observations = [];
    const screenshots = [];
    for (const width of [320, 375, 1280]) {
      for (const shellMode of ["light", "dark"] as const) {
        await setStorybookColorMode(page, shellMode);
        await page.evaluate(() => {
          const scroller = document.querySelector<HTMLElement>("#psb-live-container");
          if (scroller) scroller.scrollTop = 0;
          window.scrollTo(0, 0);
        });
        const observation = await inspectPhase260Viewport(page, story, width, isMobile);
        if (capturingEvidence) {
          const screenshot = await retainEvidence(
            testInfo,
            `${story.routeKey}-${width}-${shellMode}.png`,
            await page.screenshot({ animations: "disabled", fullPage: true }),
            "image/png",
            evidenceTarget,
          );
          screenshots.push({ viewport: width, shellMode, path: screenshot });
        }
        observations.push({ shellMode, ...observation });
      }
    }

    const receipt = {
      phase: 260,
      captureState: evidenceTarget.state,
      captureId: evidenceTarget.runId,
      route: story.path,
      productionFunction: story.productionFunction,
      fixtureProvenance: story.fixture,
      fixtureDetails: story.fixtureDetails,
      authoredProductThemes: [...new Set(observations.flatMap(({ viewport }) => viewport.productThemes))],
      nativeDocumentation: documentation,
      servingAppIdentity: servingIdentity,
      observations,
      screenshots,
      comparisonLimits: [
        "This is an after capture for the focused static Storybook route; no matched before image is claimed.",
        "The Storybook shell mode is recorded separately from the authored Threadline product theme.",
        "Managed browser chrome zoom is not observable; device scale, visualViewport scale and CSS zoom are recorded.",
        "Static button previews do not prove mounted authorization, submissions, route transitions or mutations.",
      ],
    };
    const receiptArtifact = await retainEvidence(
      testInfo,
      `${story.routeKey}-responsive-variations.json`,
      `${JSON.stringify(receipt, null, 2)}\n`,
      "application/json",
      evidenceTarget,
    );
    expect(receiptArtifact.startsWith(`${evidenceTarget.artifactPrefix}/${evidenceTarget.runId}-`)).toBe(true);
    console.info(`[phase-260 focused component] route=${story.path} identity=${servingIdentityArtifact} receipt=${receiptArtifact}`);
  });
}

test("Phase261 focused component guide (components/guides/actions_display_page)", async ({ page }, testInfo) => {
  const storyPath = "/dev/storybook/components/guides/actions_display_page";
  const captureTarget = phase261EvidenceTarget();
  const evidenceTarget = captureTarget ?? localEvidenceTarget(testInfo);

  await page.setViewportSize({ width: 1280, height: 900 });
  const finishResourceCapture = beginResourceCapture(page);
  await page.goto(storyPath);
  const resources = await finishResourceCapture();
  const servingIdentity = collectServingIdentity(page, storyPath, resources);
  assertServingIdentity(servingIdentity);
  if (captureTarget) {
    expect(captureTarget.state).toBe("after");
    expect(servingIdentity.candidate.dirtyPaths, "guide capture uses a committed clean source revision").toEqual([]);
    expect(servingIdentity.candidate.sourceDigests["examples/threadline_phoenix/storybook/components/guides/actions_display_page.story.exs"]).toMatch(/^[a-f0-9]{64}$/);
  }

  const identityArtifact = await retainEvidence(
    testInfo,
    "actions-display-page-guide-serving-identity.json",
    `${JSON.stringify(servingIdentity, null, 2)}\n`,
    "application/json",
    evidenceTarget,
  );
  const documentation = await inspectPageStoryDocumentation(page, storyPath);
  const docBody = page.locator("[data-storybook-guide]").first();
  const ownerLinks = docBody.locator('a[href^="/dev/storybook/components/"]');
  await expect(ownerLinks).toHaveCount(31);
  const hrefs = await ownerLinks.evaluateAll((links) => links.map((link) => (link as HTMLAnchorElement).getAttribute("href")));
  expect(new Set(hrefs).size, "component guide links must be unique").toBe(hrefs.length);
  for (const href of hrefs) {
    expect(href).toMatch(/^\/dev\/storybook\/components\/(actions|display|page)\//);
    const response = await page.request.get(new URL(href ?? "", page.url()).toString());
    expect(response.status(), `${href} resolves to a Storybook route`).toBe(200);
  }
  await expect(page.locator(".threadline-ui"), "native guide content has no Threadline product preview").toHaveCount(0);

  const viewports = [];
  for (const width of [320, 375, 1280]) {
    for (const shellMode of ["light", "dark"] as const) {
      await page.setViewportSize({ width, height: 900 });
      await setStorybookColorMode(page, shellMode);
      await page.evaluate(() => window.scrollTo(0, 0));
      const layout = await page.evaluate(() => ({
        documentWidth: document.documentElement.clientWidth,
        documentScrollWidth: document.documentElement.scrollWidth,
        horizontalOverflow: Math.max(0, document.documentElement.scrollWidth - document.documentElement.clientWidth),
      }));
      expect(layout.horizontalOverflow, `the native guide stays contained at ${width}px`).toBe(0);
      const screenshotPath = await retainEvidence(
        testInfo,
        `actions-display-page-guide-${width}-${shellMode}.png`,
        await page.screenshot({ animations: "disabled", fullPage: true }),
        "image/png",
        evidenceTarget,
      );
      viewports.push({ width, shellMode, ...layout, screenshotPath });
    }
  }

  const receiptArtifact = await retainEvidence(
    testInfo,
    "actions-display-page-guide-responsive-links.json",
    `${JSON.stringify({ route: storyPath, documentation, links: hrefs, viewports }, null, 2)}\n`,
    "application/json",
    evidenceTarget,
  );
  console.info(`[phase-261 Actions/Display/Page guide] identity=${identityArtifact} receipt=${receiptArtifact}`);
});

test("Phase261 focused component guide (components/guides/overlays)", async ({ page }, testInfo) => {
  const storyPath = "/dev/storybook/components/guides/overlays";
  const captureTarget = phase261EvidenceTarget();
  const evidenceTarget = captureTarget ?? localEvidenceTarget(testInfo);

  await page.setViewportSize({ width: 1280, height: 900 });
  const finishResourceCapture = beginResourceCapture(page);
  await page.goto(storyPath);
  const resources = await finishResourceCapture();
  const servingIdentity = collectServingIdentity(page, storyPath, resources);
  assertServingIdentity(servingIdentity);
  if (captureTarget) {
    expect(captureTarget.state).toBe("after");
    expect(servingIdentity.candidate.dirtyPaths, "guide capture uses a committed clean source revision").toEqual([]);
    expect(
      servingIdentity.candidate.sourceDigests["examples/threadline_phoenix/storybook/components/guides/overlays.story.exs"],
    ).toMatch(/^[a-f0-9]{64}$/);
  }

  const identityArtifact = await retainEvidence(
    testInfo,
    "overlay-component-guide-serving-identity.json",
    `${JSON.stringify(servingIdentity, null, 2)}\n`,
    "application/json",
    evidenceTarget,
  );
  const documentation = await inspectPageStoryDocumentation(page, storyPath);
  const docBody = page.locator("[data-storybook-guide]").first();
  const ownerLinks = await docBody.locator('a[href^="/dev/storybook/"]').evaluateAll((links) =>
    links.map((link) => (link as HTMLAnchorElement).getAttribute("href")),
  );
  expect(ownerLinks).toEqual([
    "/dev/storybook/components/overlays/toast",
    "/dev/storybook/components/overlays/reconnect_banner",
    "/dev/storybook/components/overlays/tooltip",
    "/dev/storybook/components/overlays/popover",
    "/dev/storybook/components/overlays/dropdown",
    "/dev/storybook/components/overlays/accordion",
    storybookRouteForSourceRef("storybook-overlay-modal-owner"),
    storybookRouteForSourceRef("storybook-overlay-drawer-owner"),
    "/dev/storybook/components/page/tabs",
    "/dev/storybook/components/page/segmented_control",
  ]);
  for (const href of ownerLinks) {
    const response = await page.request.get(new URL(href ?? "", page.url()).toString());
    expect(response.status(), `${href} resolves to a Storybook route`).toBe(200);
  }
  await expect(page.locator(".threadline-ui"), "catalog guidance contains no Threadline product preview").toHaveCount(0);

  const viewports = [];
  for (const width of [320, 375, 1280]) {
    for (const shellMode of ["light", "dark"] as const) {
      await page.setViewportSize({ width, height: 900 });
      await setStorybookColorMode(page, shellMode);
      await page.evaluate(() => window.scrollTo(0, 0));
      const layout = await page.evaluate(() => ({
        documentWidth: document.documentElement.clientWidth,
        documentScrollWidth: document.documentElement.scrollWidth,
        horizontalOverflow: Math.max(0, document.documentElement.scrollWidth - document.documentElement.clientWidth),
      }));
      expect(layout.horizontalOverflow, `the native guide stays contained at ${width}px`).toBe(0);
      const screenshotPath = await retainEvidence(
        testInfo,
        `overlay-component-guide-${width}-${shellMode}.png`,
        await page.screenshot({ animations: "disabled", fullPage: true }),
        "image/png",
        evidenceTarget,
      );
      viewports.push({ width, shellMode, ...layout, screenshotPath });
    }
  }

  const receiptArtifact = await retainEvidence(
    testInfo,
    "overlay-component-guide-responsive-links.json",
    `${JSON.stringify({ route: storyPath, documentation, ownerLinks, viewports }, null, 2)}\n`,
    "application/json",
    evidenceTarget,
  );
  console.info(`[phase-261 overlay guide] identity=${identityArtifact} receipt=${receiptArtifact}`);
});

test("Phase261 focused component guide (components/guides/data_display)", async ({ page }, testInfo) => {
  const storyPath = "/dev/storybook/components/guides/data_display";
  const captureTarget = phase261EvidenceTarget();
  const evidenceTarget = captureTarget ?? localEvidenceTarget(testInfo);

  await page.setViewportSize({ width: 1280, height: 900 });
  const finishResourceCapture = beginResourceCapture(page);
  await page.goto(storyPath);
  const resources = await finishResourceCapture();
  const servingIdentity = collectServingIdentity(page, storyPath, resources);
  assertServingIdentity(servingIdentity);
  if (captureTarget) {
    expect(captureTarget.state).toBe("after");
    expect(servingIdentity.candidate.dirtyPaths, "guide capture uses a committed clean source revision").toEqual([]);
    expect(
      servingIdentity.candidate.sourceDigests["examples/threadline_phoenix/storybook/components/guides/data_display.story.exs"],
    ).toMatch(/^[a-f0-9]{64}$/);
  }

  const identityArtifact = await retainEvidence(
    testInfo,
    "data-display-component-guide-serving-identity.json",
    `${JSON.stringify(servingIdentity, null, 2)}\n`,
    "application/json",
    evidenceTarget,
  );
  const documentation = await inspectPageStoryDocumentation(page, storyPath);
  const docBody = page.locator("[data-storybook-guide]").first();
  const ownerLinks = docBody.locator('a[href^="/dev/storybook/components/"]');
  const expectedHrefs = [
    "/dev/storybook/components/display/ref",
    "/dev/storybook/components/display/kv",
    "/dev/storybook/components/display/code_block",
    "/dev/storybook/components/page/page_header",
    "/dev/storybook/components/page/pager",
    "/dev/storybook/components/page/toolbar",
    "/dev/storybook/components/page/detail_header",
    "/dev/storybook/components/page/tabs",
    "/dev/storybook/components/page/segmented_control",
    "/dev/storybook/components/data/data_table",
    "/dev/storybook/components/data/data_panel",
  ];
  await expect(ownerLinks).toHaveCount(expectedHrefs.length);
  const hrefs = await ownerLinks.evaluateAll((links) => links.map((link) => (link as HTMLAnchorElement).getAttribute("href")));
  expect(hrefs).toEqual(expectedHrefs);
  for (const href of hrefs) {
    const link = docBody.locator(`a[href="${href}"]`);
    expect(await link.evaluate((element) => element.closest(".threadline-ui") === null)).toBe(true);
    const response = await page.request.get(new URL(href ?? "", page.url()).toString());
    expect(response.status(), `${href} resolves to an individual component story`).toBe(200);
  }

  await expect(page.locator(".threadline-ui"), "the guide contains no Threadline product preview").toHaveCount(0);

  const viewports = [];
  for (const width of [320, 375, 1280]) {
    for (const shellMode of ["light", "dark"] as const) {
      await page.setViewportSize({ width, height: 900 });
      await setStorybookColorMode(page, shellMode);
      await page.evaluate(() => window.scrollTo(0, 0));
      const layout = await page.evaluate(() => ({
        documentWidth: document.documentElement.clientWidth,
        documentScrollWidth: document.documentElement.scrollWidth,
        horizontalOverflow: Math.max(0, document.documentElement.scrollWidth - document.documentElement.clientWidth),
      }));
      expect(layout.horizontalOverflow, `the Data Display guide stays contained at ${width}px`).toBe(0);
      const screenshotPath = await retainEvidence(
        testInfo,
        `data-display-guide-${width}-${shellMode}.png`,
        await page.screenshot({ animations: "disabled", fullPage: true }),
        "image/png",
        evidenceTarget,
      );
      viewports.push({ width, shellMode, ...layout, screenshotPath });
    }
  }

  const receiptArtifact = await retainEvidence(
    testInfo,
    "data-display-component-guide-responsive-links.json",
    `${JSON.stringify({ route: storyPath, documentation, links: hrefs, viewports }, null, 2)}\n`,
    "application/json",
    evidenceTarget,
  );
  console.info(`[phase-261 Data Display guide] identity=${identityArtifact} receipt=${receiptArtifact}`);
});

for (const story of representativeStories) {
    test(`renders the representative ${story.category} story`, async ({ page }, testInfo) => {
      if (reportedStoryPaths.has(story.path)) {
        const evidenceTarget = evidenceTargetForStory(testInfo, story.path);
        await page.setViewportSize({ width: 1280, height: 900 });
        const finishResourceCapture = beginResourceCapture(page);
        await page.goto(story.path);
        const resources = await finishResourceCapture();
        const identity =
          story.path === coverageStoryPath
            ? evidenceTarget.phase === "259"
              ? collectPhase259ServingIdentity(page, story.path, resources, evidenceTarget)
              : evidenceTarget.phase === "258"
                ? collectPhase258ServingIdentity(page, story.path, resources, evidenceTarget)
                : collectServingIdentity(page, story.path, resources)
            : evidenceTarget.phase === "259" &&
                (phase259PageStoryPaths.has(story.path) ||
                  story.path === "/dev/storybook/components/overlays/modal" ||
                  story.path === "/dev/storybook/components/overlays/drawer")
              ? collectPhase259ServingIdentity(page, story.path, resources, evidenceTarget)
              : collectServingIdentity(page, story.path, resources);
        const identityArtifact = await retainEvidence(
          testInfo,
          `${story.category}-process-and-source.json`,
          `${JSON.stringify(identity, null, 2)}\n`,
          "application/json",
          evidenceTarget,
        );

        if (story.path === coverageStoryPath) {
          if (evidenceTarget.phase === "259") {
            console.info(`[phase-259 identity] ${identityArtifact} ${JSON.stringify(identity.listener)}`);
            expect((identity as ReturnType<typeof collectPhase259ServingIdentity>).phase259.captureId).toBe(evidenceTarget.runId);
            assertPhase259ServingIdentity(identity as ReturnType<typeof collectPhase259ServingIdentity>);
          } else if (evidenceTarget.phase === "258") {
            console.info(`[phase-258 identity] ${identityArtifact} ${JSON.stringify(identity.listener)}`);
            assertPhase258ServingIdentity(identity as ReturnType<typeof collectPhase258ServingIdentity>);
          } else {
            console.info(`[phase-${evidenceTarget.phase} identity] ${identityArtifact} ${JSON.stringify(identity.listener)}`);
          }
        } else if (
          evidenceTarget.phase === "259" &&
          (phase259PageStoryPaths.has(story.path) ||
            story.path === "/dev/storybook/components/overlays/modal" ||
            story.path === "/dev/storybook/components/overlays/drawer")
        ) {
          const phaseIdentity = identity as ReturnType<typeof collectPhase259ServingIdentity>;
          console.info(`[phase-259 page identity] ${identityArtifact} ${JSON.stringify(identity.listener)}`);
          expect(phaseIdentity.phase259.captureId).toBe(evidenceTarget.runId);
          assertPhase259ServingIdentity(phaseIdentity);
        } else {
          console.info(`[phase-${evidenceTarget.phase} identity] ${identityArtifact} ${JSON.stringify(identity.listener)}`);
          assertServingIdentity(identity);
        }

        await expectRepresentativeStory(page, story);
        let contentArtifact: string;
        if (isDocumentationOnlyStory(story.path)) {
          const documentationEvidence = {
            route: story.path,
            purpose: story.marker,
            text: await page.locator("[data-storybook-guide]").innerText(),
            threadlinePreviewCount: await page.locator(".threadline-ui").count(),
          };
          contentArtifact = await retainEvidence(
            testInfo,
            `${story.category}-native-documentation.json`,
            `${JSON.stringify(documentationEvidence, null, 2)}\n`,
            "application/json",
            evidenceTarget,
          );
        } else {
          const inlineAssets = await collectServedInlineAssets(page);
          contentArtifact = await retainEvidence(
            testInfo,
            `${story.category}-inline-assets.json`,
            `${JSON.stringify(inlineAssets, null, 2)}\n`,
            "application/json",
            evidenceTarget,
          );
          assertServedInlineAssets(inlineAssets);
        }

        if (story.path === coverageStoryPath) {
          const observation = await collectCoverageStoryEvidence(page, testInfo, story, evidenceTarget);
          console.info(`[phase-${evidenceTarget.phase} rendered] route=${story.path} identity=${identityArtifact} content=${contentArtifact} observation=${observation.artifact}`);
          return;
        }

        const layout = await collectReportedStoryLayout(page, story, testInfo, evidenceTarget);
        const scenario = await collectReportedStoryScenario(page, story, testInfo, evidenceTarget);
        console.info(
          `[phase-257 rendered] route=${story.path} identity=${identityArtifact} content=${contentArtifact} layout=${layout.receiptArtifact} scenario=${scenario.artifact}`,
        );
        return;
      }

      await page.goto(story.path);
      await expectRepresentativeStory(page, story);
    });
  }

  for (const width of viewportWidths) {
    test(`keeps representative stories within the ${width}px viewport`, async ({
      page,
    }) => {
      await page.setViewportSize({ width, height: 900 });

      for (const story of representativeStories.filter(({ path }) => path !== coverageStoryPath)) {
        await page.goto(story.path);
        await expectResponsiveRepresentativeStory(page, story);
      }
    });
  }

  test("Acme #4521 transaction preview uses full Storybook content width at the shell breakpoint", async ({
    page,
  }, testInfo) => {
    const storyPath = "/dev/storybook/screens/transactions/reply_and_close";
    const preview = page.locator('[data-threadline-screen-preview="true"] .threadline-ui');
    const responsiveContentSelectors = [
      ".tl-page__title",
      ".tl-transaction-summary__facts > div",
      ".tl-transaction-summary__references > div",
      ".tl-change__heading",
      ".tl-change__table",
      ".tl-change__field-name",
      ".tl-diff__axis-label",
      ".tl-value",
      ".tl-secondary-ref",
    ];

    await page.setViewportSize({ width: 320, height: 900 });
    await page.goto(storyPath);
    await expect(preview).toBeVisible();
    await expect(preview.getByRole("heading", { level: 1 })).toHaveText("Transaction");
    await expect(preview.getByRole("heading", { name: "2 audit changes" })).toBeVisible();
    const metadata = preview.getByRole("region", { name: "Transaction summary" });
    for (const [label, value] of [
      ["Audit action", "ticket_replied_and_closed"],
      ["Actor", "closer@acme.example.com"],
      ["Request or job ID", "walk-acme-4521-close"],
    ] as const) {
      const term = metadata.locator("dt").filter({ hasText: new RegExp(`^${label}$`) });
      await expect(term).toHaveCount(1);
      await expect(term.locator("xpath=../dd")).toContainText(value);
    }
    const replyChange = preview.locator(".tl-change").filter({ hasText: "ticket_replies" });
    const ticketChange = preview.locator(".tl-change").filter({ hasText: "tickets" });
    await expect(preview.locator(".tl-change")).toHaveCount(2);
    await expect(replyChange.locator(".tl-change__heading")).toHaveText("Inserted into ticket_replies");
    await expect(ticketChange.locator(".tl-change__heading")).toHaveText("Updated tickets");
    for (const field of ["body", "internal_note_body"]) {
      const key = replyChange.locator(".tl-change__field-name").filter({ hasText: new RegExp(`^${field}$`) });
      const row = key.locator("xpath=..");
      await expect(row).toHaveCount(1);
      await expect(row.locator(".tl-diff__axis-label")).toHaveCount(0);
    }
    await expect(replyChange).toContainText("Thanks — we're closing this out.");
    await expect(replyChange.getByRole("button", { name: "Copy body after value" })).toBeVisible();
    await expect(replyChange.getByRole("button", { name: "Copy internal_note_body after value" })).toHaveCount(0);
    await expect(replyChange).toContainText("[REDACTED]");
    const statusKey = ticketChange.locator(".tl-change__field-name").filter({ hasText: /^status$/ });
    const statusRow = statusKey.locator("xpath=..");
    await expect(statusRow).toContainText("Before");
    await expect(statusRow).toContainText("After");
    await expect(statusRow).toContainText("open");
    await expect(statusRow).toContainText("closed");

    const measurements = [];

    for (const width of [320, 767, 768, 769]) {
      await page.setViewportSize({ width, height: 900 });

      for (const selector of responsiveContentSelectors) {
        const elements = preview.locator(selector);
        const count = await elements.count();
        expect.soft(
          count,
          `VISUAL BASELINE [storybook 4521 responsive content presence] ${selector} must be represented at ${width}px`,
        ).toBeGreaterThan(0);

        for (let index = 0; index < count; index += 1) {
          await expect.soft(
            elements.nth(index),
            `VISUAL BASELINE [storybook 4521 responsive content visibility] ${selector} #${index + 1} must be visible at ${width}px`,
          ).toBeVisible();
        }
      }

      const measurement = await preview.evaluate((root, { viewportWidth, targetSelectors }) => {
        const rect = (element: Element) => {
          const bounds = element.getBoundingClientRect();
          return {
            x: bounds.x,
            y: bounds.y,
            width: bounds.width,
            height: bounds.height,
            top: bounds.top,
            right: bounds.right,
            bottom: bounds.bottom,
            left: bounds.left,
          };
        };
        const isClipping = (value: string) =>
          ["auto", "clip", "hidden", "scroll"].includes(value);
        const container = root.querySelector<HTMLElement>(":scope > main");
        const rootRect = root.getBoundingClientRect();
        const rootStyle = getComputedStyle(root);
        const borderRight = Number.parseFloat(rootStyle.borderRightWidth) || 0;
        const paddingLeft = Number.parseFloat(rootStyle.paddingLeft) || 0;
        const paddingRight = Number.parseFloat(rootStyle.paddingRight) || 0;
        const contentRight = rootRect.right - borderRight - paddingRight;
        const gridTracks = rootStyle.gridTemplateColumns.match(/[\d.]+px/g);
        const mainTrack = gridTracks?.at(-1);
        const contentWidth = mainTrack ? Number.parseFloat(mainTrack) : root.clientWidth - paddingLeft - paddingRight;
        const contentLeft = contentRight - contentWidth;
        const containerRect = container?.getBoundingClientRect();
        const containerStyle = container ? getComputedStyle(container) : null;
        const contentTargets = targetSelectors.flatMap((selector) =>
          Array.from(root.querySelectorAll<HTMLElement>(selector)).map((element) => {
            const style = getComputedStyle(element);
            const range = document.createRange();
            range.selectNodeContents(element);
            const textRects = Array.from(range.getClientRects()).map((textRect) => ({
              x: textRect.x,
              y: textRect.y,
              width: textRect.width,
              height: textRect.height,
              top: textRect.top,
              right: textRect.right,
              bottom: textRect.bottom,
              left: textRect.left,
            }));
            const clippingAncestors = [];

            for (let ancestor: HTMLElement | null = element; ancestor && root.contains(ancestor); ancestor = ancestor.parentElement) {
              const ancestorStyle = getComputedStyle(ancestor);
              if (ancestorStyle.display === "inline") continue;
              const clipsX = isClipping(ancestorStyle.overflowX);
              // The story may scroll vertically; that is not clipped content.
              const clipsY = ["clip", "hidden"].includes(ancestorStyle.overflowY);
              if (!clipsX && !clipsY) continue;

              const ancestorRect = ancestor.getBoundingClientRect();
              const contentLeft = ancestorRect.left + ancestor.clientLeft;
              const contentTop = ancestorRect.top + ancestor.clientTop;
              const contentRight = contentLeft + ancestor.clientWidth;
              const contentBottom = contentTop + ancestor.clientHeight;
              const clipped = textRects.some((textRect) =>
                (clipsX && (textRect.left < contentLeft - 1 || textRect.right > contentRight + 1)) ||
                (clipsY && (textRect.top < contentTop - 1 || textRect.bottom > contentBottom + 1)),
              );

              if (clipped) {
                clippingAncestors.push({
                  className: typeof ancestor.className === "string" ? ancestor.className : "",
                  id: ancestor.id || null,
                  overflowX: ancestorStyle.overflowX,
                  overflowY: ancestorStyle.overflowY,
                  rect: rect(ancestor),
                });
              }
            }

            return {
              className: typeof element.className === "string" ? element.className : "",
              clippingAncestors,
              computed: {
                overflowWrap: style.overflowWrap,
                textOverflow: style.textOverflow,
                whiteSpace: style.whiteSpace,
                wordBreak: style.wordBreak,
              },
              rect: rect(element),
              scroll: {
                clientHeight: element.clientHeight,
                clientWidth: element.clientWidth,
                scrollHeight: element.scrollHeight,
                scrollWidth: element.scrollWidth,
              },
              selector: targetSelectors.find((targetSelector) => element.matches(targetSelector)),
              text: (element.textContent ?? "").trim().replace(/\s+/g, " "),
              textRects,
            };
          }),
        );
        const documentRoot = document.documentElement;

        return {
          route: "/dev/storybook/screens/transactions/reply_and_close",
          viewportWidth,
          root: {
            rect: {
              x: rootRect.x,
              y: rootRect.y,
              width: rootRect.width,
              height: rootRect.height,
              left: rootRect.left,
              right: rootRect.right,
            },
            clientWidth: root.clientWidth,
            scrollWidth: root.scrollWidth,
            contentWidth,
            contentLeft,
            contentRight,
            display: rootStyle.display,
            gridTemplateColumns: rootStyle.gridTemplateColumns,
            gridTemplateRows: rootStyle.gridTemplateRows,
          },
          container: container && containerRect && containerStyle
            ? {
                rect: {
                  x: containerRect.x,
                  y: containerRect.y,
                  width: containerRect.width,
                  height: containerRect.height,
                  left: containerRect.left,
                  right: containerRect.right,
                },
                clientWidth: container.clientWidth,
                scrollWidth: container.scrollWidth,
                gridColumn: containerStyle.gridColumn,
                gridRow: containerStyle.gridRow,
                display: containerStyle.display,
              }
            : null,
          document: {
            clientWidth: documentRoot.clientWidth,
            scrollWidth: documentRoot.scrollWidth,
            horizontalOverflow: documentRoot.scrollWidth - documentRoot.clientWidth,
          },
          contentTargets,
          availableContentWidth: contentWidth,
          expectedContentBounds: { left: contentLeft, right: contentRight },
        };
      }, { viewportWidth: width, targetSelectors: responsiveContentSelectors });

      measurements.push(measurement);
    }

    const proofDirectory = resolve(process.cwd(), "../tmp/phase-255");
    const runLabel = process.env.THREADLINE_PHASE255_GEOMETRY_RUN ?? "unlabeled";
    const diagnostics = {
      test: testInfo.title,
      sourceRevision: process.env.THREADLINE_PHASE255_SOURCE_REVISION ?? null,
      route: storyPath,
      measurements,
    };
    const diagnosticsPath = resolve(proofDirectory, `storybook-geometry-${runLabel}.json`);

    mkdirSync(proofDirectory, { recursive: true });
    writeFileSync(diagnosticsPath, `${JSON.stringify(diagnostics, null, 2)}\n`);
    await testInfo.attach(`storybook-geometry-${runLabel}`, {
      body: Buffer.from(`${JSON.stringify(diagnostics, null, 2)}\n`),
      contentType: "application/json",
    });

    for (const measurement of measurements) {
      const context = JSON.stringify(measurement);

      if (!measurement.container) {
        expect(measurement.container, context).not.toBeNull();
        continue;
      }

      expect(Number.isFinite(measurement.container.rect.width), context).toBe(true);
      expect(measurement.contentTargets.length, context).toBeGreaterThan(0);
      expect(Number.isFinite(measurement.document.horizontalOverflow), context).toBe(true);
      expect.soft(
        Math.abs(measurement.container.rect.width - measurement.availableContentWidth),
        `VISUAL BASELINE [storybook 4521 content width] preview container width must match available content width within 2px at ${measurement.viewportWidth}px: ${context}`,
      ).toBeLessThanOrEqual(2);
      expect.soft(
        measurement.container.rect.left,
        `VISUAL BASELINE [storybook 4521 content bounds] preview container must remain inside the root content at ${measurement.viewportWidth}px: ${context}`,
      ).toBeGreaterThanOrEqual(measurement.expectedContentBounds.left - 2);
      expect.soft(
        measurement.container.rect.right,
        `VISUAL BASELINE [storybook 4521 content bounds] preview container must remain inside the root content at ${measurement.viewportWidth}px: ${context}`,
      ).toBeLessThanOrEqual(measurement.expectedContentBounds.right + 2);
      expect.soft(
        measurement.container.scrollWidth,
        `VISUAL BASELINE [storybook 4521 inner content] preview contents must fit inside their container at ${measurement.viewportWidth}px: ${context}`,
      ).toBeLessThanOrEqual(measurement.container.clientWidth + 2);
      expect.soft(
        measurement.document.horizontalOverflow,
        `VISUAL BASELINE [storybook 4521 document overflow] must stay within 1px at ${measurement.viewportWidth}px: ${context}`,
      ).toBeLessThanOrEqual(1);
      for (const target of measurement.contentTargets) {
        expect.soft(
          target.textRects.length,
          `VISUAL BASELINE [storybook 4521 responsive text layout] ${target.selector} text must have a rendered line box at ${measurement.viewportWidth}px: ${JSON.stringify(target)}`,
        ).toBeGreaterThan(0);
        expect.soft(
          target.clippingAncestors,
          `VISUAL BASELINE [storybook 4521 text clipping] at ${measurement.viewportWidth}px: ${JSON.stringify(target)}`,
        ).toEqual([]);
      }
    }
  });
});

// A preview control is disabled only when the mounted one is. An inert link in
// a screen preview loses its destination and must not take on a disabled look.
test("an inert link in a screen preview looks enabled and goes nowhere", async ({ page }) => {
  await page.goto("/dev/storybook/screens/exports/preparing_and_failed");
  const link = page
    .locator("[data-threadline-screen-preview] a.tl-button--primary", { hasText: "Download export" })
    .first();

  await expect(link).toHaveAttribute("data-threadline-preview-link", "");
  await expect(link).not.toHaveAttribute("href");
  await expect(link).not.toHaveAttribute("aria-disabled");

  // White text on anything but the accent fill cannot be read.
  await expect
    .poll(() =>
      link.evaluate((element) => {
        const accent = document.createElement("span");
        accent.style.background = "var(--tl-color-accent)";
        element.parentElement!.append(accent);
        const filled = getComputedStyle(element).backgroundColor === getComputedStyle(accent).backgroundColor;
        accent.remove();
        return filled;
      }),
    )
    .toBe(true);
});
