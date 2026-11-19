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
const dataTableLongId = `chg_00000000-0000-4000-8000-182182182182/correlation/${"threadline-".repeat(8)}`;
const dataTableHeaders = [
  "Audit Change",
  "Subject",
  "Audit Action",
  "Actor",
  "Severity",
  "Previous value",
  "Current value",
  "Captured at",
];
const dataTableRows = [
  {
    key: "row-1",
    status: "warning",
    cells: [
      dataTableLongId,
      "ticket:4521",
      "ticket.reopened",
      "Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45.",
      "warning",
      "null",
      "open",
      "2026-06-27T01:12:00Z",
    ],
  },
  {
    key: "row-2",
    status: "danger",
    cells: [
      "chg_00000000-0000-4000-8000-182-data-display-2",
      "ticket_reply:991",
      "reply.redacted",
      "system:policy",
      "danger",
      "visible",
      "null",
      "2026-06-26 21:12 America/New_York",
    ],
  },
  {
    key: "row-3",
    status: "success",
    cells: [
      "chg_00000000-0000-4000-8000-182-data-display-3",
      "audit_export:ndjson",
      "export.downloaded",
      "support.operator@example.invalid",
      "success",
      "queued",
      "downloaded",
      "2026-06-27T01:18:30Z",
    ],
  },
];
const captureState =
  process.env.THREADLINE_PHASE260_CAPTURE_STATE ??
  process.env.THREADLINE_PHASE259_CAPTURE_STATE ??
  process.env.THREADLINE_PHASE258_CAPTURE_STATE ??
  process.env.THREADLINE_PHASE257_CAPTURE_STATE ??
  "local";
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
  { category: "foundation", path: "/dev/storybook/foundations/index", marker: "Follow what happened" },
  { category: "button", path: "/dev/storybook/components/actions/button", marker: "Open Audit Transaction" },
  { category: "form", path: "/dev/storybook/components/guides/forms", marker: "Form component guide" },
  { category: "state", path: "/dev/storybook/states/data_state", marker: "Browse each production state separately." },
  { category: "overlay", path: "/dev/storybook/components/overlays/modal", marker: "Review prune confirmation" },
  { category: "drawer", path: "/dev/storybook/components/overlays/drawer", marker: "Open audit filters" },
  { category: "data display", path: "/dev/storybook/components/guides/data_display", marker: "Data Display component guide" },
  { category: "data table", path: "/dev/storybook/components/data/data_table", marker: "ticket.reopened" },
  { category: "data panel", path: "/dev/storybook/components/data/data_panel", marker: "No audit changes yet" },
  { category: "disclosures", path: "/dev/storybook/components/guides/overlays", marker: "Overlay component directory" },
  {
    category: "transaction excerpt",
    path: "/dev/storybook/screens/transactions/acme_4521_excerpt",
    marker: "Audit Transaction",
  },
  {
    category: "Export screen ordinary state",
    path: storybookRouteForSourceRef("catalog-export-screen-ordinary"),
    marker: "Completed",
  },
  {
    category: "Retention screen ordinary state",
    path: storybookRouteForSourceRef("catalog-retention-screen-ordinary"),
    marker: "Estimated AuditChange candidates",
  },
  {
    category: "Acme investigation flow",
    path: storybookRouteForSourceRef("catalog-acme-4521-investigation-flow"),
    marker: "Storybook documentation only.",
  },
  {
    category: "screen coverage tracked-ready",
    path: "/dev/storybook/screens/coverage/tracked_ready",
    marker: "Ready for tracked tables in public: 3 covered, 1 expected gaps excluded.",
  },
];
const documentationOnlyStoryPaths = new Set([
  "/dev/storybook/components/guides/actions_display_page",
  "/dev/storybook/components/guides/forms",
  "/dev/storybook/components/guides/data_display",
  "/dev/storybook/components/guides/overlays",
  "/dev/storybook/states/data_state",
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
    purpose: "Stat Tile component variations",
    fixture: "ThreadlinePhoenixWeb.Storybook.Fixtures",
    fixtureDetails: "zero_count and operations_exports(:ordinary/:many) fixture counts",
    limitation: "These counts describe static fixture records; they do not read the host database.",
    variations: [
      { id: "zero", componentId: "stat-tile-story-single-zero", role: "generic", name: "", text: "Audit Changes 0", state: "zero fixture count", fixture: "Fixtures.sample(\"zero_count\").count", modifierClass: "tl-card--metric", elementTag: "DIV" },
      { id: "one", componentId: "stat-tile-story-single-one", role: "generic", name: "", text: "Export jobs 1", state: "one ordinary Export job", fixture: "Fixtures.operations_exports(:ordinary).jobs_count", modifierClass: "tl-card--metric", elementTag: "DIV" },
      { id: "many", componentId: "stat-tile-story-single-many", role: "generic", name: "", text: "Export jobs 5", state: "five Export jobs", fixture: "Fixtures.operations_exports(:many).jobs_count", modifierClass: "tl-card--metric", elementTag: "DIV" },
      { id: "long_label", componentId: "stat-tile-story-single-long-label", role: "generic", name: "", text: "Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer. 10,000+", state: "long audit summary label", fixture: "Fixtures.sample(\"long_string\") and component_assigns(\"primitives\").stat_tile.value", modifierClass: "tl-card--metric", elementTag: "DIV" },
    ],
  },
  {
    name: "Reference",
    path: "/dev/storybook/components/display/ref",
    routeKey: "components/display/ref",
    productionSourcePath: "lib/threadline/operator_surface/ui/display.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Display.ref/1",
    purpose: "Reference component variations",
    fixture: "ThreadlinePhoenixWeb.Storybook.Fixtures",
    fixtureDetails: "ordinary Data Display reference and long_id, non_ascii, and null_fields samples",
    limitation: "The static preview exposes the component's copy affordance and full-value fallback; it does not verify clipboard delivery.",
    variations: [
      { id: "ordinary", componentId: "ref-story-single-ordinary", role: "generic", name: "", textIncludes: ["Copy"], referenceValue: "chg_00000000-0000-4000-8000-182-data-display-2", copyLabel: "Copy ordinary Audit Change reference", state: "ordinary complete reference", fixture: "existing Data Display fixture identifier", modifierClass: "tl-ref", elementTag: "SPAN" },
      { id: "long_id", componentId: "ref-story-single-long-id", role: "generic", name: "", textIncludes: ["Copy"], referenceValue: "chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline-", copyLabel: "Copy long Audit Change reference", fullValue: "chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline-", state: "truncated long reference with full-value fallback", fixture: "Fixtures.sample(\"long_id\")", modifierClass: "tl-ref", elementTag: "SPAN" },
      { id: "non_ascii", componentId: "ref-story-single-non-ascii", role: "generic", name: "", textIncludes: ["Copy"], referenceValue: "Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45.", copyLabel: "Copy non-ASCII Audit Change reference", state: "non-ASCII reference text", fixture: "Fixtures.sample(\"non_ascii\")", modifierClass: "tl-ref", elementTag: "SPAN" },
      { id: "null_value", componentId: "ref-story-single-null-value", role: "generic", name: "", textIncludes: ["Copy"], referenceValue: "", copyLabel: "Copy previous Audit Change value", state: "null input renders as an empty reference value", fixture: "Fixtures.sample(\"null_fields\").previous is nil", modifierClass: "tl-ref", elementTag: "SPAN" },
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
      { id: "populated", componentId: "kv-story-single-populated", role: "generic", name: "", textIncludes: ["ticket.reopened", "support.operator@example.invalid", "ticket:4521"], state: "ordinary populated metadata", fixture: "fixed ticket.reopened audit example", modifierClass: "tl-kv", elementTag: "DL" },
      { id: "null_fields", componentId: "kv-story-single-null-fields", role: "generic", name: "", textIncludes: ["null", "policy.retention_window_days", "Empty string"], state: "null and empty string remain distinct", fixture: "Fixtures.sample(\"null_fields\")", modifierClass: "tl-kv", elementTag: "DL" },
      { id: "timezone_boundary", componentId: "kv-story-single-timezone-boundary", role: "generic", name: "", textIncludes: ["2026-06-27T01:12:00Z", "2026-06-26 21:12 America/New_York"], state: "UTC and local timezone values", fixture: "Fixtures.sample(\"timezone_boundary\")", modifierClass: "tl-kv", elementTag: "DL" },
      { id: "long_values", componentId: "kv-story-single-long-values", role: "generic", name: "", textIncludes: ["Audit Transaction retained 147 Audit Changes", "東京-42", "Revision reçue à 09:45"], state: "long and non-ASCII metadata", fixture: "Fixtures.sample(\"long_string\") and Fixtures.sample(\"non_ascii\")", modifierClass: "tl-kv", elementTag: "DL" },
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
      { id: "ordinary", componentId: "code-block-story-single-ordinary", role: "generic", name: "", codeText: "{\"audit_action\":\"ticket.reopened\",\"captured_at\":\"2026-06-27T01:12:00Z\"}", state: "ordinary JSON sample", fixture: "ticket.reopened and timezone_boundary", modifierClass: "tl-code", elementTag: "PRE" },
      { id: "long_content", componentId: "code-block-story-single-long-content", role: "generic", name: "", codeText: "Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer.", state: "complete long audit summary", fixture: "Fixtures.sample(\"long_string\")", modifierClass: "tl-code", elementTag: "PRE" },
      { id: "non_ascii", componentId: "code-block-story-single-non-ascii", role: "generic", name: "", codeText: "Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45.", state: "non-ASCII code text", fixture: "Fixtures.sample(\"non_ascii\")", modifierClass: "tl-code", elementTag: "PRE" },
      { id: "null_value", componentId: "code-block-story-single-null-value", role: "generic", name: "", codeText: "{\"previous\":null,\"current\":\"policy.retention_window_days\"}", state: "JSON null field", fixture: "Fixtures.sample(\"null_fields\")", modifierClass: "tl-code", elementTag: "PRE" },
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
    fixtureDetails: "component_assigns(\"primitives\").button and Fixtures.sample(\"long_string\")",
    limitation: "Static buttons are unbound previews. Host authorization, submissions, route transitions, and mutations remain owned by mounted application screens.",
    variations: [
      { id: "primary", componentId: "button-story-single-primary", role: "button", name: "Open Audit Transaction", text: "Open Audit Transaction", state: "enabled primary action", fixture: "button.primary_label" },
      { id: "secondary", componentId: "button-story-single-secondary", role: "button", name: "Refresh Timeline", text: "Refresh Timeline", state: "enabled secondary action", fixture: "stable operator label" },
      { id: "quiet_primary", componentId: "button-story-single-quiet-primary", role: "button", name: "Review Audit Action", text: "Review Audit Action", state: "quiet primary action", fixture: "stable operator label" },
      { id: "danger", componentId: "button-story-single-danger", role: "button", name: "Prune old Audit Changes", text: "Prune old Audit Changes", state: "inert danger action", fixture: "stable operator label" },
      { id: "ghost", componentId: "button-story-single-ghost", role: "button", name: "Cancel", text: "Cancel", state: "inert ghost action", fixture: "stable operator label" },
      { id: "icon", componentId: "button-story-single-icon", role: "button", name: "More actions", text: "", state: "decorative icon with accessible name", fixture: "local decorative SVG" },
      { id: "compact", componentId: "button-story-single-compact", role: "button", name: "Quick filters", text: "Quick filters", state: "compact spacing modifier", fixture: "stable operator label" },
      { id: "disabled", componentId: "button-story-single-disabled", role: "button", name: "Refresh disabled", text: "Refresh disabled", state: "disabled source-unavailable control", fixture: "button.disabled_label", disabled: true },
      { id: "long_label", componentId: "button-story-single-long-label", role: "button", name: "Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer.", text: "Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer.", state: "long primary label", fixture: "Fixtures.sample(\"long_string\")" },
    ],
  },
  {
    name: "Icon Button",
    path: "/dev/storybook/components/actions/icon_button",
    routeKey: "components/actions/icon_button",
    productionSourcePath: "lib/threadline/operator_surface/ui/actions.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Actions.icon_button/1",
    purpose: "Icon Button component variations",
    fixture: "ThreadlinePhoenixWeb.Storybook.Fixtures",
    fixtureDetails: "component_assigns(\"primitives\").icon_button and Fixtures.sample(\"long_string\")",
    limitation: "Static icon buttons are unbound; mounted screens own authorization and host actions.",
    variations: [
      { id: "default", componentId: "icon-button-story-single-default", role: "button", name: "Copy Audit Change reference", text: "", state: "enabled icon-only action", fixture: "component_assigns(\"primitives\").icon_button.label" },
      { id: "disabled", componentId: "icon-button-story-single-disabled", role: "button", name: "Refresh unavailable", text: "", state: "native disabled state", fixture: "disabled fixture state", disabled: true },
      { id: "long_label", componentId: "icon-button-story-single-long-label", role: "button", name: "Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer.", text: "", state: "long accessible name", fixture: "Fixtures.sample(\"long_string\")" },
    ],
  },
  {
    name: "Link",
    path: "/dev/storybook/components/actions/link",
    routeKey: "components/actions/link",
    productionSourcePath: "lib/threadline/operator_surface/ui/actions.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Actions.link/1",
    purpose: "Link component variations",
    fixture: "ThreadlinePhoenixWeb.Storybook.Fixtures",
    fixtureDetails: "component_assigns(\"primitives\").link and Fixtures.sample(\"long_id\")",
    limitation: "The fragments keep this static preview local. Mounted navigation and authorization remain owned by the host application.",
    variations: [
      { id: "deep", componentId: "link-story-single-deep", role: "link", name: "Open audit transaction", text: "Open audit transaction", href: "#transaction-detail", state: "local deep-link example", fixture: "stable operator label" },
      { id: "back", componentId: "link-story-single-back", role: "link", name: "Return to Timeline", text: "Return to Timeline", href: "#timeline", state: "local back-link example", fixture: "component_assigns(\"primitives\").link.label" },
      { id: "long_reference", componentId: "link-story-single-long-reference", role: "link", name: "Open Audit Change chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline-", text: "Open Audit Change chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline-", href: "#audit-change", state: "long local reference", fixture: "Fixtures.sample(\"long_id\")" },
    ],
  },
  {
    name: "Badge",
    path: "/dev/storybook/components/display/badge",
    routeKey: "components/display/badge",
    productionSourcePath: "lib/threadline/operator_surface/ui/display.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Display.badge/1",
    purpose: "Badge component variations",
    fixture: "ThreadlinePhoenixWeb.Storybook.Fixtures",
    fixtureDetails: "component_assigns(\"primitives\").badge.variants and the long_string/non_ascii samples",
    limitation: "Static badges show fixed labels. Host state and authorization remain owned by mounted screens.",
    variations: [
      { id: "info", componentId: "badge-story-single-info", role: "generic", name: "", text: "info", state: "info status label", fixture: "component_assigns(\"primitives\").badge.variants", modifierClass: "tl-chip--info", elementTag: "SPAN" },
      { id: "warning", componentId: "badge-story-single-warning", role: "generic", name: "", text: "warning", state: "warning status label", fixture: "component_assigns(\"primitives\").badge.variants", modifierClass: "tl-chip--warning", elementTag: "SPAN" },
      { id: "danger", componentId: "badge-story-single-danger", role: "generic", name: "", text: "danger", state: "danger status label", fixture: "component_assigns(\"primitives\").badge.variants", modifierClass: "tl-chip--danger", elementTag: "SPAN" },
      { id: "success", componentId: "badge-story-single-success", role: "generic", name: "", text: "success", state: "success status label", fixture: "component_assigns(\"primitives\").badge.variants", modifierClass: "tl-chip--success", elementTag: "SPAN" },
      { id: "accent", componentId: "badge-story-single-accent", role: "generic", name: "", text: "accent", state: "accent label", fixture: "production-supported accent variant", modifierClass: "tl-chip--accent", elementTag: "SPAN" },
      { id: "muted", componentId: "badge-story-single-muted", role: "generic", name: "", text: "muted", state: "muted label", fixture: "production-supported muted variant", modifierClass: "tl-chip--muted", elementTag: "SPAN" },
      { id: "neutral", componentId: "badge-story-single-neutral", role: "generic", name: "", text: "neutral", state: "neutral label", fixture: "component_assigns(\"primitives\").badge.variants", modifierClass: "tl-chip--neutral", elementTag: "SPAN" },
      { id: "long_text", componentId: "badge-story-single-long-text", role: "generic", name: "", text: "Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer. · Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45.", state: "long Unicode status label", fixture: "Fixtures.sample(\"long_string\") + Fixtures.sample(\"non_ascii\")", modifierClass: "tl-chip--warning", elementTag: "SPAN" },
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
    fixtureDetails: "component_assigns(\"primitives\").alert and Fixtures.sample(\"non_ascii\")",
    limitation: "Static alerts do not report a live host request or database result.",
    variations: [
      { id: "info", componentId: "alert-story-single-info", role: "alert", name: "", text: "Info: The audit transaction is ready to review.", state: "info alert with role=alert", fixture: "stable operator label", modifierClass: "tl-alert--info", elementTag: "DIV" },
      { id: "warning", componentId: "alert-story-single-warning", role: "alert", name: "", text: "Warning: The source is reconnecting; the last known timeline remains visible.", state: "warning alert with role=alert", fixture: "stable operator label", modifierClass: "tl-alert--warning", elementTag: "DIV" },
      { id: "success", componentId: "alert-story-single-success", role: "alert", name: "", text: "Success: The Evidence export is ready for review.", state: "success alert with role=alert", fixture: "stable operator label", modifierClass: "tl-alert--success", elementTag: "DIV" },
      { id: "error", componentId: "alert-story-single-error", role: "alert", name: "", text: "Error: The audit record could not be loaded. Retry from the mounted screen.", state: "error alert with role=alert", fixture: "stable operator label", modifierClass: "tl-alert--error", elementTag: "DIV" },
      { id: "long_text", componentId: "alert-story-single-long-text", role: "alert", name: "", text: "Warning: Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer. — Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45.", state: "long Unicode warning message", fixture: "Fixtures.sample(\"long_string\") + Fixtures.sample(\"non_ascii\")", modifierClass: "tl-alert--warning", elementTag: "DIV" },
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
      { id: "labeled_context", componentId: "divider-story-single-labeled-context", role: "separator", name: "", text: "", state: "separator with adjacent labels", fixture: "Current retention policy and Next scheduled review", modifierClass: "tl-divider", elementTag: "HR", contextText: "Current retention policy Next scheduled review" },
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
      { id: "descriptive_alt", componentId: "avatar-story-single-descriptive-alt", role: "img", name: "Support operator avatar placeholder", text: "", state: "named placeholder image", fixture: "embedded circular SVG placeholder", modifierClass: "tl-avatar", elementTag: "IMG", imageAlt: "Support operator avatar placeholder" },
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
      { id: "title_body", componentId: "card-story-single-title-body", role: "generic", name: "", text: "Audit Transaction #4521 ticket.reopened changed the reply status.", state: "title and body slots", fixture: "ticket.reopened example", modifierClass: "tl-card", elementTag: "DIV" },
      { id: "with_actions", componentId: "card-story-single-with-actions", role: "generic", name: "", text: "Retention review Updated 2 hours ago Two Audit Transactions are ready for review. Review retention", state: "title meta body and actions slots", fixture: "fixed retention review example", modifierClass: "tl-card", elementTag: "DIV", nestedButton: "Review retention" },
      { id: "warning", componentId: "card-story-single-warning", role: "generic", name: "", text: "Coverage needs review One expected table is excluded from readiness.", state: "warning card variant", fixture: "fixed Coverage example", modifierClass: "tl-card--warning", elementTag: "DIV" },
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
    fixtureDetails: "The same Audit Transaction and ticket.reopened labels in each variation",
    limitation: "The component story compares static spacing; it does not model page routing or host data.",
    variations: [
      { id: "stack", componentId: "stack-story-single-stack", role: "generic", name: "", text: "Audit Transaction ticket.reopened", textParts: ["Audit Transaction", "ticket.reopened"], state: "stack spacing", fixture: "stable product labels", modifierClass: "tl-stack--stack", elementTag: "DIV" },
      { id: "section", componentId: "stack-story-single-section", role: "generic", name: "", text: "Audit Transaction ticket.reopened", textParts: ["Audit Transaction", "ticket.reopened"], state: "section spacing", fixture: "stable product labels", modifierClass: "tl-stack--section", elementTag: "DIV" },
      { id: "inline", componentId: "stack-story-single-inline", role: "generic", name: "", text: "Audit Transaction ticket.reopened", textParts: ["Audit Transaction", "ticket.reopened"], state: "inline spacing", fixture: "stable product labels", modifierClass: "tl-stack--inline", elementTag: "DIV" },
      { id: "tight", componentId: "stack-story-single-tight", role: "generic", name: "", text: "Audit Transaction ticket.reopened", textParts: ["Audit Transaction", "ticket.reopened"], state: "tight spacing", fixture: "stable product labels", modifierClass: "tl-stack--tight", elementTag: "DIV" },
    ],
  },
  {
    name: "Cluster",
    path: "/dev/storybook/components/display/cluster",
    routeKey: "components/display/cluster",
    productionSourcePath: "lib/threadline/operator_surface/ui/display.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Display.cluster/1",
    purpose: "Cluster component variations",
    fixture: "ThreadlinePhoenixWeb.Storybook.Fixtures",
    fixtureDetails: "component_assigns(\"primitives\") labels and long_string/non_ascii samples",
    limitation: "The previews show static layout behavior; they do not read host records.",
    variations: [
      { id: "start", componentId: "cluster-story-single-start", role: "generic", name: "", text: "Audit Transaction ticket.reopened", textParts: ["Audit Transaction", "ticket.reopened"], state: "start alignment", fixture: "stable product labels", modifierClass: "tl-cluster--start", elementTag: "DIV" },
      { id: "between", componentId: "cluster-story-single-between", role: "generic", name: "", text: "Audit Transaction ticket.reopened", textParts: ["Audit Transaction", "ticket.reopened"], state: "between alignment", fixture: "stable product labels", modifierClass: "tl-cluster--between", elementTag: "DIV" },
      { id: "end", componentId: "cluster-story-single-end", role: "generic", name: "", text: "Audit Transaction ticket.reopened", textParts: ["Audit Transaction", "ticket.reopened"], state: "end alignment", fixture: "stable product labels", modifierClass: "tl-cluster--end", elementTag: "DIV" },
      { id: "wrapping_long_content", componentId: "cluster-story-single-wrapping-long-content", role: "generic", name: "", text: "Ticket #4521 Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer. · Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45.", textParts: ["Ticket #4521", "Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer. · Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45."], state: "long wrapping content", fixture: "Fixtures.sample(\"long_string\") + Fixtures.sample(\"non_ascii\")", modifierClass: "tl-cluster--between", elementTag: "DIV" },
    ],
  },
  {
    name: "Page Header",
    path: "/dev/storybook/components/page/page_header",
    routeKey: "components/page/page_header",
    productionSourcePath: "lib/threadline/operator_surface/ui/page.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Page.page_header/1",
    purpose: "Page Header component variations",
    fixture: "shared long_string sample",
    fixtureDetails: "stable Audit Transaction title and sample(\"long_string\")",
    limitation: "The static heading and action do not establish mounted navigation or authorization.",
    variations: [
      { id: "title_only", componentId: "page-header-story-single-title-only", role: "generic", name: "", text: "Audit Transaction #4521", state: "page title only", fixture: "stable Audit Transaction title", elementTag: "H1" },
      { id: "with_actions", componentId: "page-header-story-single-with-actions", role: "generic", name: "", text: "Audit Transaction #4521", state: "page title with an unbound primary action", fixture: "stable Audit Transaction title", elementTag: "H1", nestedButton: "Open Audit Transaction" },
      { id: "long_title", componentId: "page-header-story-single-long-title", role: "generic", name: "", text: "Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer.", state: "long page title", fixture: "Fixtures.sample(\"long_string\")", elementTag: "H1" },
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
    fixtureDetails: "disabled and long_string samples plus the fixed ticket.reopened filter label",
    limitation: "The static toolbar does not submit filters or query host records.",
    variations: [
      { id: "ordinary", componentId: "toolbar-story-single-ordinary", role: "search", name: "", textIncludes: ["Audit Action", "Apply filters"], state: "ordinary filter and apply controls", fixture: "fixed ticket.reopened label", modifierClass: "tl-toolbar", elementTag: "DIV", fieldLabel: "Audit Action", fieldValue: "ticket.reopened", nestedButton: "Apply filters" },
      { id: "disabled", componentId: "toolbar-story-single-disabled", role: "search", name: "", textIncludes: ["Audit Action", "Apply filters"], state: "toolbar with disabled child controls", fixture: "Fixtures.sample(\"disabled\")", modifierClass: "tl-toolbar", elementTag: "DIV", ariaDisabled: true, fieldLabel: "Audit Action", fieldValue: "ticket.reopened", disabledChildren: [{ role: "textbox", name: "Audit Action" }, { role: "button", name: "Apply filters" }] },
      { id: "long_content", componentId: "toolbar-story-single-long-content", role: "search", name: "", textIncludes: ["Audit Action", "Apply filters"], state: "long field guidance wraps without losing its fixture text", fixture: "Fixtures.sample(\"long_string\")", modifierClass: "tl-toolbar", elementTag: "DIV", fieldLabel: "Audit Action", fieldValue: "ticket.reopened", contextText: "Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer." },
    ],
  },
  {
    name: "Detail Header",
    path: "/dev/storybook/components/page/detail_header",
    routeKey: "components/page/detail_header",
    productionSourcePath: "lib/threadline/operator_surface/ui/page.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Page.detail_header/1",
    purpose: "Detail Header component variations",
    fixture: "shared long_id sample",
    fixtureDetails: "the fixed Audit Transaction title, actor/action metadata, and long_id sample",
    limitation: "they do not navigate or deliver clipboard content from a mounted record.",
    variations: [
      { id: "ordinary", componentId: "detail-header-story-single-ordinary", role: "generic", name: "", text: "Audit Transaction #4521", state: "required detail title only", fixture: "fixed Audit Transaction title", modifierClass: "tl-detail-header", elementTag: "HEADER" },
      { id: "metadata", componentId: "detail-header-story-single-metadata", role: "generic", name: "", textIncludes: ["Actor", "support.operator@example.invalid", "Audit Action", "ticket.reopened"], state: "actor and Audit Action metadata", fixture: "fixed product-shaped metadata", modifierClass: "tl-detail-header", elementTag: "HEADER" },
      { id: "with_actions", componentId: "detail-header-story-single-with-actions", role: "generic", name: "", text: "Audit Transaction #4521 Compare changes", state: "detail title with an unbound action", fixture: "fixed Audit Transaction title", modifierClass: "tl-detail-header", elementTag: "HEADER", nestedButton: "Compare changes" },
      { id: "long_reference", componentId: "detail-header-story-single-long-reference", role: "generic", name: "", textIncludes: ["Audit Transaction #4521", "Copy"], state: "complete long Audit Transaction reference in metadata", fixture: "Fixtures.sample(\"long_id\")", modifierClass: "tl-detail-header", elementTag: "HEADER", referenceValue: "chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline-", copyLabel: "Copy Audit Transaction reference" },
    ],
  },
  {
    name: "Label",
    path: "/dev/storybook/components/forms/label",
    routeKey: "components/forms/label",
    productionSourcePath: "lib/threadline/operator_surface/ui/form.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Form.label/1",
    purpose: "Label component variations",
    fixture: "Fixtures.sample(\"long_string\") and Fixtures.sample(\"non_ascii\")",
    fixtureDetails: "the existing Audit Action field label plus long_string and non_ascii samples",
    limitation: "The controls do not submit to the host app.",
    variations: [
      { id: "ordinary", componentId: "label-story-single-ordinary", role: "generic", name: "", text: "Audit Action", state: "ordinary form label", fixture: "component_assigns(\"forms\").field.label", modifierClass: "tl-label", elementTag: "LABEL", labelTarget: "storybook-label-target-ordinary" },
      { id: "long_text", componentId: "label-story-single-long-text", role: "generic", name: "", textIncludes: ["Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer."], state: "long form label wraps without losing context", fixture: "Fixtures.sample(\"long_string\")", modifierClass: "tl-label", elementTag: "LABEL", labelTarget: "storybook-label-target-long" },
      { id: "non_ascii", componentId: "label-story-single-non-ascii", role: "generic", name: "", textIncludes: ["Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45."], state: "non-ASCII form label", fixture: "Fixtures.sample(\"non_ascii\")", modifierClass: "tl-label", elementTag: "LABEL", labelTarget: "storybook-label-target-non-ascii" },
    ],
  },
  {
    name: "Help",
    path: "/dev/storybook/components/forms/help",
    routeKey: "components/forms/help",
    productionSourcePath: "lib/threadline/operator_surface/ui/form.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Form.help/1",
    purpose: "Help component variations",
    fixture: "Fixtures.sample(\"long_string\") and Fixtures.sample(\"non_ascii\")",
    fixtureDetails: "the existing Audit Action help plus long_string and non_ascii samples",
    limitation: "This static example does not validate or submit host form data.",
    variations: [
      { id: "ordinary", componentId: "help-story-single-ordinary", role: "generic", name: "", text: "Use the exact Audit Action name when filtering.", state: "ordinary field guidance", fixture: "component_assigns(\"forms\").help", modifierClass: "tl-help", elementTag: "P", describedControl: "storybook-help-target-ordinary" },
      { id: "long_text", componentId: "help-story-single-long-text", role: "generic", name: "", textIncludes: ["Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer."], state: "long field guidance wraps without losing context", fixture: "Fixtures.sample(\"long_string\")", modifierClass: "tl-help", elementTag: "P", describedControl: "storybook-help-target-long" },
      { id: "non_ascii", componentId: "help-story-single-non-ascii", role: "generic", name: "", textIncludes: ["Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45."], state: "non-ASCII field guidance", fixture: "Fixtures.sample(\"non_ascii\")", modifierClass: "tl-help", elementTag: "P", describedControl: "storybook-help-target-non-ascii" },
    ],
  },
  {
    name: "Error",
    path: "/dev/storybook/components/forms/error",
    routeKey: "components/forms/error",
    productionSourcePath: "lib/threadline/operator_surface/ui/form.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Form.error/1",
    purpose: "Error component variations",
    fixture: "Fixtures.component_assigns(\"forms\").error",
    fixtureDetails: "the ordinary retention policy error and long audit context sample",
    limitation: "The static messages do not represent a host validation request.",
    variations: [
      { id: "ordinary", componentId: "error-story-single-ordinary", role: "generic", name: "", text: "Choose a valid retention policy before confirming.", state: "ordinary validation error", fixture: "Fixtures.component_assigns(\"forms\").error", modifierClass: "tl-error", elementTag: "P" },
      { id: "long_error", componentId: "error-story-single-long-error", role: "generic", name: "", textIncludes: ["Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer."], state: "long error content wraps at narrow widths", fixture: "Fixtures.sample(\"long_string\")", modifierClass: "tl-error", elementTag: "P" },
    ],
  },
  {
    name: "Input",
    path: "/dev/storybook/components/forms/input",
    routeKey: "components/forms/input",
    productionSourcePath: "lib/threadline/operator_surface/ui/form.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Form.input/1",
    purpose: "Input component variations",
    fixture: "Fixtures.component_assigns(\"forms\")",
    fixtureDetails: "current form values, checkbox, severity choices, reason, and disabled fixture with a long value boundary",
    limitation: "These static controls do not submit host form data.",
    variations: [
      { id: "text", componentId: "input-story-single-text", role: "textbox", name: "Audit Action", state: "ordinary text input", fixture: "Fixtures.component_assigns(\"forms\").field", modifierClass: "tl-control", elementTag: "INPUT", formControl: { role: "textbox", label: "Audit Action", type: "text", value: "ticket.reopened" } },
      { id: "checkbox", componentId: "input-story-single-checkbox", role: "checkbox", name: "Include redacted values", state: "unchecked checkbox", fixture: "Fixtures.component_assigns(\"forms\").checkbox", modifierClass: "tl-checkbox", elementTag: "INPUT", formControl: { role: "checkbox", label: "Include redacted values", type: "checkbox", value: "true", checked: false } },
      { id: "select", componentId: "input-story-single-select", role: "combobox", name: "Severity", state: "Warning selected from the supported severity options", fixture: "Fixtures.component_assigns(\"forms\").select", modifierClass: "tl-control", elementTag: "SELECT", formControl: { role: "combobox", label: "Severity", value: "warning" } },
      { id: "textarea", componentId: "input-story-single-textarea", role: "textbox", name: "Reason", state: "textarea with the existing Unicode reason", fixture: "Fixtures.component_assigns(\"forms\").textarea", modifierClass: "tl-control", elementTag: "TEXTAREA", formControl: { role: "textbox", label: "Reason", value: "Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45." } },
      { id: "disabled", componentId: "input-story-single-disabled", role: "textbox", name: "Audit Action", state: "disabled text input during source reconnection", fixture: "Fixtures.sample(\"disabled\")", modifierClass: "tl-control", elementTag: "INPUT", formControl: { role: "textbox", label: "Audit Action", type: "text", value: "ticket.reopened", disabled: true } },
      { id: "long_value", componentId: "input-story-single-long-value", role: "textbox", name: "Audit Action", state: "complete long audit context in a text input", fixture: "Fixtures.sample(\"long_string\")", modifierClass: "tl-control", elementTag: "INPUT", formControl: { role: "textbox", label: "Audit Action", type: "text", value: "Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer." } },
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
    fixtureDetails: "the existing Audit Action field, its help and error messages, and the disabled reconnecting state",
    limitation: "These static fields do not submit or validate host form data.",
    variations: [
      { id: "ordinary", componentId: "field-story-single-ordinary", role: "textbox", name: "Audit Action", state: "enabled text field without a message", fixture: "Fixtures.component_assigns(\"forms\").field", modifierClass: "tl-control", elementTag: "INPUT", formControl: { role: "textbox", label: "Audit Action", type: "text", value: "ticket.reopened", describedBy: null } },
      { id: "with_help", componentId: "field-story-single-with-help", role: "textbox", name: "Audit Action", state: "help text associated with the control", fixture: "Fixtures.component_assigns(\"forms\").help", modifierClass: "tl-control", elementTag: "INPUT", formControl: { role: "textbox", label: "Audit Action", type: "text", value: "ticket.reopened", describedBy: "field-story-single-with-help-help", helpText: "Use the exact Audit Action name when filtering." } },
      { id: "invalid", componentId: "field-story-single-invalid", role: "textbox", name: "Retention policy", state: "invalid retention policy with its associated message", fixture: "Fixtures.component_assigns(\"forms\").error", modifierClass: "tl-control", elementTag: "INPUT", formControl: { role: "textbox", label: "Retention policy", type: "text", value: "policy.unknown", describedBy: "field-story-single-invalid-error", errorText: "Choose a valid retention policy before confirming." } },
      { id: "disabled", componentId: "field-story-single-disabled", role: "textbox", name: "Audit Action", state: "disabled field while the source is reconnecting", fixture: "Fixtures.sample(\"disabled\")", modifierClass: "tl-control", elementTag: "INPUT", formControl: { role: "textbox", label: "Audit Action", type: "text", value: "ticket.reopened", disabled: true, describedBy: null } },
      { id: "empty_value", componentId: "field-story-single-empty-value", role: "textbox", name: "Audit Action", state: "enabled empty value without an error", fixture: "supported empty text value", modifierClass: "tl-control", elementTag: "INPUT", formControl: { role: "textbox", label: "Audit Action", type: "text", value: "", describedBy: null } },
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
      { id: "long_error", componentId: "error-summary-story-single-long-error", role: "alert", name: "", state: "long retention error linked to its field", fixture: "Fixtures.sample(\"long_string\")", modifierClass: "tl-error-summary", elementTag: "DIV", errorSummary: { title: "Review the retention policy value", errors: [{ target: "error-summary-story-single-long-error-retention-policy", message: "Retention policy review: Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer." }] } },
    ],
  },
  {
    name: "Field Group",
    path: "/dev/storybook/components/forms/field_group",
    routeKey: "components/forms/field_group",
    productionSourcePath: "lib/threadline/operator_surface/ui/form.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Form.field_group/1",
    purpose: "Field Group component variations",
    fixture: "Fixtures.component_assigns(\"forms\").checkbox",
    fixtureDetails: "the Include redacted values control with an ordinary or long legend",
    limitation: "The examples are static and do not submit form data.",
    variations: [
      { id: "ordinary", componentId: "field-group-story-single-ordinary", role: "generic", name: "", state: "checkbox inside the Export options fieldset", fixture: "Export options and Include redacted values", modifierClass: "tl-filter-group", elementTag: "FIELDSET", groupSemantics: { legend: "Export options", checkbox: "Include redacted values" } },
      { id: "long_legend", componentId: "field-group-story-single-long-legend", role: "generic", name: "", textIncludes: ["Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer."], state: "long legend with a related checkbox", fixture: "Fixtures.sample(\"long_string\")", modifierClass: "tl-filter-group", elementTag: "FIELDSET", groupSemantics: { legend: "Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer.", checkbox: "Include redacted values" } },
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
      { id: "long_labels", componentId: "radio-story-single-long-labels", role: "group", name: "Audit context", textIncludes: ["Audit: Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer.", "Subject: Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45."], state: "long and non-ASCII radio labels", fixture: "Fixtures.sample(\"long_string\") and Fixtures.sample(\"non_ascii\")", modifierClass: "tl-radio-group", elementTag: "DIV", radioName: "audit_context_long_labels", radioOptions: [{ label: "Audit: Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer.", value: "long-audit-context", id: "audit_context_long_labels-long-audit-context", checked: false }, { label: "Subject: Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45.", value: "unicode-subject", id: "audit_context_long_labels-unicode-subject", checked: true }] },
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
      { id: "populated", componentId: "combobox-story-single-populated", role: "combobox", name: "Actor", state: "support operator value with two closed-list options", fixture: "component_assigns(\"forms\").combobox and existing actor options", modifierClass: "tl-control", elementTag: "INPUT", formControl: { role: "combobox", label: "Actor", value: "support.operator@example.invalid" }, comboboxOptions: { listboxId: "combobox-story-single-populated-listbox", name: "actor", options: [{ label: "Support operator", value: "support.operator@example.invalid" }, { label: "System actor", value: "system:retention" }] } },
      { id: "empty_value", componentId: "combobox-story-single-empty-value", role: "combobox", name: "Actor", state: "empty text value with the same closed list", fixture: "supported empty string plus existing actor options", modifierClass: "tl-control", elementTag: "INPUT", formControl: { role: "combobox", label: "Actor", value: "" }, comboboxOptions: { listboxId: "combobox-story-single-empty-value-listbox", name: "actor", options: [{ label: "Support operator", value: "support.operator@example.invalid" }, { label: "System actor", value: "system:retention" }] } },
      { id: "long_options", componentId: "combobox-story-single-long-options", role: "combobox", name: "Actor", state: "closed list with long and non-ASCII option labels", fixture: "Fixtures.sample(\"long_string\") and Fixtures.sample(\"non_ascii\")", modifierClass: "tl-control", elementTag: "INPUT", formControl: { role: "combobox", label: "Actor", value: "" }, comboboxOptions: { listboxId: "combobox-story-single-long-options-listbox", name: "actor", options: [{ label: "Audit: Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer.", value: "audit-long-context" }, { label: "Subject: Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45.", value: "unicode-subject" }] } },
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
      { id: "zero", componentId: "data-table-story-single-zero", role: "table", name: "Audit Change records: zero", state: "zero rows", fixture: "empty list, no fabricated row", modifierClass: "tl-table--responsive", elementTag: "TABLE", dataTable: { headers: dataTableHeaders, rows: [] } },
      { id: "one", componentId: "data-table-story-single-one", role: "table", name: "Audit Change records: one", state: "one existing system-actor row", fixture: "existing row-2", modifierClass: "tl-table--responsive", elementTag: "TABLE", dataTable: { headers: dataTableHeaders, rows: [dataTableRows[1]] } },
      { id: "many", componentId: "data-table-story-single-many", role: "table", name: "Audit Change records: many", state: "all three existing rows", fixture: "ticket, reply, and export rows", modifierClass: "tl-table--responsive", elementTag: "TABLE", dataTable: { headers: dataTableHeaders, rows: dataTableRows } },
      { id: "repeated_labels", componentId: "data-table-story-single-repeated-labels", role: "table", name: "Audit Change records: repeated labels", state: "25 synthetic rows with the same operation label and distinct IDs", fixture: "Threadline.OperatorSurface.StressFixtures.by_id(\"state.many\")", modifierClass: "tl-table--responsive", elementTag: "TABLE", dataTable: { headers: dataTableHeaders, rows: [] }, repeatedLabels: { count: 25, operation: "insert", firstIdentity: "chg_00000000-0000-4000-8000-000000000001", lastIdentity: "chg_00000000-0000-4000-8000-000000000025" } },
      { id: "long_values", componentId: "data-table-story-single-long-values", role: "table", name: "Audit Change records: long values", state: "long reference and non-ASCII actor", fixture: "existing row-1 with long_id and non_ascii", modifierClass: "tl-table--responsive", elementTag: "TABLE", dataTable: { headers: dataTableHeaders, rows: [dataTableRows[0]] } },
      { id: "mixed_severity", componentId: "data-table-story-single-mixed-severity", role: "table", name: "Audit Change records: mixed severity", state: "warning, danger, and success stripes", fixture: "existing row severity values", modifierClass: "tl-table--responsive", elementTag: "TABLE", dataTable: { headers: dataTableHeaders, rows: dataTableRows } },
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
      { id: "populated", componentId: "data-panel-story-single-populated-region-ok", role: "generic", name: "", state: "populated region and pager", fixture: "fixed key/value data and pagination_boundary", modifierClass: "tl-data-panel__region", elementTag: "DIV", textIncludes: ["ticket.reopened", "support.operator@example.invalid"], dataPanel: { state: "ok", hasData: true, hasPager: true } },
      { id: "loading", componentId: "data-panel-story-single-loading-region-loading", role: "generic", name: "", state: "loading with status and busy semantics", fixture: "loading state with a supplied but hidden data slot", modifierClass: "tl-data-panel__region", elementTag: "DIV", textIncludes: ["Loading audit changes…"], dataPanel: { state: "loading", hasData: false, hasPager: false, busy: true } },
      { id: "empty", componentId: "data-panel-story-single-empty-region-empty", role: "generic", name: "", state: "first-run empty state", fixture: "empty state with a supplied but hidden data slot", modifierClass: "tl-data-panel__region", elementTag: "DIV", textIncludes: ["No audit changes yet", "Audit changes appear after captured database transactions."], dataPanel: { state: "empty", hasData: false, hasPager: false } },
      { id: "error", componentId: "data-panel-story-single-error-region-error", role: "generic", name: "", state: "failed load alert", fixture: "error state with a supplied but hidden data slot", modifierClass: "tl-data-panel__region", elementTag: "DIV", textIncludes: ["Could not load audit data", "Retry, then check logs."], dataPanel: { state: "error", hasData: false, hasPager: false, alert: true } },
      { id: "stale", componentId: "data-panel-story-single-stale-region-ok", role: "generic", name: "", state: "stale timestamp with last-known data still visible", fixture: "stale.as_of plus fixed data and pagination boundary", modifierClass: "tl-data-panel__region", elementTag: "DIV", textIncludes: ["ticket.reopened", "support.operator@example.invalid"], dataPanel: { state: "ok", hasData: true, hasPager: true, stale: "Could not refresh - showing last known audit data from 2026-06-27 01:12:00Z. Retry." } },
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
      { id: "long_object_label", componentId: "stale-banner-story-single-long-object-label", role: "status", name: "", state: "warning with the complete long object label", fixture: "Fixtures.sample(\"long_string\")", modifierClass: "tl-alert--warning", elementTag: "DIV", textIncludes: ["Could not refresh - showing last known Audit Transaction retained 147 Audit Changes", "second reviewer.", "2026-06-27 01:12:00Z"] },
    ],
  },
  {
    name: "Coverage Verdict",
    path: "/dev/storybook/components/data/coverage_verdict",
    routeKey: "components/data/coverage_verdict",
    productionSourcePath: "lib/threadline/operator_surface/live/coverage_live/components.ex",
    productionFunction: "Threadline.OperatorSurface.Live.CoverageLive.Components.coverage_verdict/1",
    purpose: "Coverage Verdict component variation",
    fixture: "fixture.coverage-readiness-ordinary",
    fixtureDetails: "the fixed public schema snapshot with 3 covered, 0 needing capture, and 1 expected gap",
    limitation: "The preview does not inspect the host database or perform authorization, schema selection, refresh, or remediation.",
    variations: [
      { id: "tracked_ready", componentSelector: ".tl-coverage-verdict", role: "region", name: "Selected schema readiness", state: "tracked-ready verdict with exact table counts", fixture: "Fixtures.operations_coverage_readiness()", modifierClass: "tl-coverage-verdict--tracked-ready", elementTag: "SECTION", textIncludes: ["Ready for tracked tables", "3 covered", "0", "1 expected gap"], coverageHeading: "Ready for tracked tables in public: 3 covered, 1 expected gaps excluded.", coverageCounts: [{ label: "Covered", value: "3" }, { label: "Needs capture", value: "0" }, { label: "Expected gaps", value: "1" }] },
    ],
  },
  {
    name: "Empty State",
    path: "/dev/storybook/components/data/empty_state",
    routeKey: "components/data/empty_state",
    productionSourcePath: "lib/threadline/operator_surface/ui/data.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Data.empty_state/1",
    purpose: "Empty State component variations",
    fixture: "Fixtures.sample(\"empty\")",
    fixtureDetails: "the ordinary first-run title and a separate no-matching-filter message",
    limitation: "Neither preview queries the host database.",
    variations: [
      { id: "empty_history", componentId: "empty-state-story-single-empty-history", role: "status", name: "", state: "first-run empty history", fixture: "Fixtures.sample(\"empty\")", modifierClass: "tl-empty", elementTag: "DIV", textIncludes: ["No audit changes yet", "Audit Changes appear after captured database transactions."] },
      { id: "filtered_results", componentId: "empty-state-story-single-filtered-results", role: "status", name: "", state: "filters match no rows", fixture: "fixed filtered-results message", modifierClass: "tl-empty", elementTag: "DIV", textIncludes: ["No changes match these filters", "Clear a filter or widen the time range."] },
    ],
  },
  {
    name: "Error State",
    path: "/dev/storybook/components/data/error_state",
    routeKey: "components/data/error_state",
    productionSourcePath: "lib/threadline/operator_surface/ui/data.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Data.error_state/1",
    purpose: "Error State component variations",
    fixture: "Fixtures.sample(\"error\") and Fixtures.sample(\"long_string\")",
    fixtureDetails: "the operator log next step and full long audit summary boundary",
    limitation: "The preview does not run a request, retry a source, or move mounted focus.",
    variations: [
      { id: "generic_error", componentId: "error-state-story-single-generic-error", role: "alert", name: "", state: "ordinary load failure alert", fixture: "Fixtures.sample(\"error\")", modifierClass: "tl-empty--error", elementTag: "DIV", textIncludes: ["Could not load audit data", "Retry, then check operator logs."] },
      { id: "long_error", componentId: "error-state-story-single-long-error", role: "alert", name: "", state: "long audit summary in the error alert", fixture: "Fixtures.sample(\"long_string\")", modifierClass: "tl-empty--error", elementTag: "DIV", textIncludes: ["Could not load audit data", "Retry, then check operator logs.", "Audit Transaction retained 147 Audit Changes", "second reviewer."] },
    ],
  },
  {
    name: "Loading State",
    path: "/dev/storybook/components/data/loading_state",
    routeKey: "components/data/loading_state",
    productionSourcePath: "lib/threadline/operator_surface/ui/data.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Data.loading_state/1",
    purpose: "Loading State component variations",
    fixture: "ordinary production default and Fixtures.sample(\"long_string\")",
    fixtureDetails: "the default loading copy and a long caller-supplied context label",
    limitation: "These static previews do not start or measure a request.",
    variations: [
      { id: "ordinary", componentId: "loading-state-story-single-ordinary", role: "status", name: "", state: "ordinary loading status", fixture: "production default loading copy", modifierClass: "tl-empty--loading", elementTag: "DIV", textIncludes: ["Loading audit changes…"], busy: true },
      { id: "long_label", componentId: "loading-state-story-single-long-label", role: "status", name: "", state: "long caller-supplied loading context", fixture: "Fixtures.sample(\"long_string\")", modifierClass: "tl-empty--loading", elementTag: "DIV", textIncludes: ["Loading audit changes for", "Audit Transaction retained 147 Audit Changes", "second reviewer."], busy: true },
    ],
  },
  {
    name: "Loading",
    path: "/dev/storybook/states/loading",
    routeKey: "states/loading",
    productionSourcePath: "lib/threadline/operator_surface/ui/data.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Data.data_state/1",
    purpose: "Loading semantic state",
    fixture: "production renderer's fixed copy",
    fixtureDetails: "the loading dispatch retains role=status and aria-busy=true",
    limitation: "This static preview does not start or measure an asynchronous request.",
    variations: [
      { id: "loading", componentId: "loading-story-single-loading", role: "status", name: "", state: "loading dispatch", fixture: "production reason :loading", modifierClass: "tl-empty--loading", elementTag: "DIV", textIncludes: ["Loading audit changes…"], busy: true },
    ],
  },
  {
    name: "Fallback Error",
    path: "/dev/storybook/states/fallback",
    routeKey: "states/fallback",
    productionSourcePath: "lib/threadline/operator_surface/ui/data.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Data.data_state/1",
    purpose: "Fallback error state",
    fixture: "production renderer's fixed error copy",
    fixtureDetails: "unknown reason dispatch uses the distinct alert and retry/log guidance",
    limitation: "This static preview does not simulate a failed host request or retry.",
    variations: [
      { id: "unknown_reason", componentId: "fallback-story-single-unknown-reason", role: "alert", name: "", state: "generic fallback clause", fixture: "production fallback for reason :unknown", modifierClass: "tl-empty--error", elementTag: "DIV", textIncludes: ["Could not load audit data", "Retry, then check logs."] },
    ],
  },
  {
    name: "No Data",
    path: "/dev/storybook/states/no_data",
    routeKey: "states/no_data",
    productionSourcePath: "lib/threadline/operator_surface/ui/data.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Data.data_state/1",
    purpose: "No Data semantic state",
    fixture: "fixed no-data copy",
    fixtureDetails: "the production renderer owns the filtered-results message and status role",
    limitation: "The preview does not execute filters or query host rows.",
    variations: [
      { id: "filtered_results", componentId: "no-data-story-single-filtered-results", role: "status", name: "", state: "no rows match filters", fixture: "production reason :no_data", modifierClass: "tl-empty--no_data", elementTag: "DIV", textIncludes: ["No changes match these filters", "Clear a filter or widen the time range."], decorativeIcon: true },
    ],
  },
  {
    name: "Permission",
    path: "/dev/storybook/states/permission",
    routeKey: "states/permission",
    productionSourcePath: "lib/threadline/operator_surface/ui/data.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Data.data_state/1",
    purpose: "Permission semantic state",
    fixture: "Fixtures.sample(\"permission_denied\").capability",
    fixtureDetails: "the standard audit:read capability and a longer value derived from it",
    limitation: "This static example does not simulate an authorization decision.",
    variations: [
      { id: "audit_read_required", componentId: "permission-story-single-audit-read-required", role: "alert", name: "", state: "audit:read capability required", fixture: "Fixtures.sample(\"permission_denied\")", modifierClass: "tl-empty--permission", elementTag: "DIV", textIncludes: ["You do not have access to this audit data", "The audit data exists; your account needs", "audit:read"], focusableHeading: true, capabilityText: "audit:read", decorativeIcon: true },
      { id: "long_capability", componentId: "permission-story-single-long-capability", role: "alert", name: "", state: "long capability remains visible", fixture: "permission fixture capability extended with bounded segments", modifierClass: "tl-empty--permission", elementTag: "DIV", textIncludes: ["You do not have access to this audit data", "The audit data exists; your account needs"], focusableHeading: true, capabilityText: "audit:read:organization:ticket-history:evidence-export", decorativeIcon: true },
    ],
  },
  {
    name: "Unavailable",
    path: "/dev/storybook/states/unavailable",
    routeKey: "states/unavailable",
    productionSourcePath: "lib/threadline/operator_surface/ui/data.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Data.data_state/1",
    purpose: "Unavailable semantic state",
    fixture: "Fixtures.component_assigns(\"states\").source_down",
    fixtureDetails: "the ordinary operator-log label and a long audit-context boundary",
    limitation: "The preview does not check source availability or auth.",
    variations: [
      { id: "source_down", componentId: "unavailable-story-single-source-down", role: "alert", name: "", state: "source-down alert with operator next step", fixture: "existing source-down state fixture", modifierClass: "tl-empty--unavailable", elementTag: "DIV", textIncludes: ["Audit data is temporarily unavailable", "This is not a permissions issue.", "Retry, then check operator logs."], decorativeIcon: true },
      { id: "long_logs_label", componentId: "unavailable-story-single-long-logs-label", role: "alert", name: "", state: "long source-down logs label", fixture: "Fixtures.sample(\"long_string\")", modifierClass: "tl-empty--unavailable", elementTag: "DIV", textIncludes: ["Audit data is temporarily unavailable", "This is not a permissions issue.", "Audit Transaction retained 147 Audit Changes", "operator logs"], decorativeIcon: true },
    ],
  },
  {
    name: "Redacted",
    path: "/dev/storybook/states/redacted",
    routeKey: "states/redacted",
    productionSourcePath: "lib/threadline/operator_surface/ui/data.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Data.data_state/1",
    purpose: "Redacted semantic state",
    fixture: "fixed redaction copy",
    fixtureDetails: "the production distinction between withheld, unauthorized and empty data",
    limitation: "This static example does not read a value or make a redaction-policy decision.",
    variations: [
      { id: "redacted", componentId: "redacted-story-single-redacted", role: "status", name: "", state: "existing value withheld by policy", fixture: "production reason :redacted", modifierClass: "tl-empty--unavailable", elementTag: "DIV", textIncludes: ["Value redacted by policy", "This value exists but is withheld.", "This is not a permissions issue.", "Check the redaction policy before relying on this view."], decorativeIcon: true },
    ],
  },
  {
    name: "Pruned",
    path: "/dev/storybook/states/pruned",
    routeKey: "states/pruned",
    productionSourcePath: "lib/threadline/operator_surface/ui/data.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Data.data_state/1",
    purpose: "Pruned semantic state",
    fixture: "Fixtures.component_assigns(\"states\").pruned.as_of",
    fixtureDetails: "permanent retention deletion with and without the existing as-of date",
    limitation: "The preview does not read retention policy or establish a deletion decision.",
    variations: [
      { id: "pruned", componentId: "pruned-story-single-pruned", role: "status", name: "", state: "retention removed the audit data", fixture: "production reason :pruned", modifierClass: "tl-empty--unavailable", elementTag: "DIV", textIncludes: ["Audit data pruned under retention", "This audit data was permanently deleted under retention.", "This is not a permissions issue."], decorativeIcon: true },
      { id: "as_of_boundary", componentId: "pruned-story-single-as-of-boundary", role: "status", name: "", state: "retention removal with fixture as-of timestamp", fixture: "2026-06-01", modifierClass: "tl-empty--unavailable", elementTag: "DIV", textIncludes: ["Audit data pruned under retention on 2026-06-01", "This audit data was permanently deleted under retention."], decorativeIcon: true },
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
      { id: "default", componentId: "tabs-story-single-default", role: "tablist", name: "Audit navigation", textIncludes: ["Audit Action", "Audit Change", "Actor"], state: "Audit Action selected", fixture: "Fixtures.sample(\"long_string\")", modifierClass: "tl-tabs", elementTag: "DIV", tabSemantics: [{ label: "Audit Action", id: "storybook-tab-action", controls: "storybook-panel-action", selected: true, panelText: "Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer." }, { label: "Audit Change", id: "storybook-tab-change", controls: "storybook-panel-change", selected: false, panelText: "The recorded row changes belong to this Audit Transaction." }, { label: "Actor", id: "storybook-tab-actor", controls: "storybook-panel-actor", selected: false, panelText: "The support operator initiated this action." }] },
      { id: "alternate_selected", componentId: "tabs-story-single-alternate-selected", role: "tablist", name: "Audit navigation", textIncludes: ["Audit Action", "Audit Change", "Actor"], state: "Audit Change selected", fixture: "fixed audit change panel context", modifierClass: "tl-tabs", elementTag: "DIV", tabSemantics: [{ label: "Audit Action", id: "storybook-tab-action-alternate", controls: "storybook-panel-action-alternate", selected: false, panelText: "Audit Action details." }, { label: "Audit Change", id: "storybook-tab-change-alternate", controls: "storybook-panel-change-alternate", selected: true, panelText: "The selected panel shows recorded row changes." }, { label: "Actor", id: "storybook-tab-actor-alternate", controls: "storybook-panel-actor-alternate", selected: false, panelText: "The support operator initiated this action." }] },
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
    fixture: "The default labels are Dark, Light, and System.",
    fixtureDetails: "current theme choices plus authored alternate selection and long-label states",
    limitation: "aria-pressed exposes the rendered selection; the controls have no click handler and do not change application settings.",
    variations: [
      { id: "default", componentId: "segmented-control-story-single-default", role: "group", name: "Theme support", textIncludes: ["Dark", "Light", "System"], state: "Dark selected", fixture: "current Dark/Light/System labels", modifierClass: "tl-segmented-control", elementTag: "DIV", segmentStates: [{ label: "Dark", pressed: true }, { label: "Light", pressed: false }, { label: "System", pressed: false }] },
      { id: "alternate_selected", componentId: "segmented-control-story-single-alternate-selected", role: "group", name: "Theme support", textIncludes: ["Dark", "Light", "System"], state: "Light selected", fixture: "current Dark/Light/System labels", modifierClass: "tl-segmented-control", elementTag: "DIV", segmentStates: [{ label: "Dark", pressed: false }, { label: "Light", pressed: true }, { label: "System", pressed: false }] },
      { id: "long_labels", componentId: "segmented-control-story-single-long-labels", role: "group", name: "Theme support", textIncludes: ["Use a dark theme", "Use a light theme", "Follow the system setting"], state: "system setting selected with long labels", fixture: "authored long theme labels", modifierClass: "tl-segmented-control", elementTag: "DIV", segmentStates: [{ label: "Use a dark theme", pressed: false }, { label: "Use a light theme", pressed: false }, { label: "Follow the system setting", pressed: true }] },
    ],
  },
  {
    name: "Toast",
    path: "/dev/storybook/components/overlays/toast",
    routeKey: "components/overlays/toast",
    productionSourcePath: "lib/threadline/operator_surface/ui/overlay.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Overlay.toast/1",
    purpose: "Toast component variations",
    fixture: "Fixtures.sample(\"stale\") and Fixtures.sample(\"long_string\")",
    fixtureDetails: "the exact stale timestamp, warning text, and complete long audit summary",
    limitation: "The Close control dismisses only the local preview; it does not establish a host notification or lifecycle.",
    variations: [
      { id: "info", componentId: "toast-story-single-info", role: "alert", name: "", state: "informational toast", fixture: "fixed action-ready copy", modifierClass: "tl-toast--info", elementTag: "DIV", textIncludes: ["Audit action ready", "The audit transaction is ready to review."] },
      { id: "warning", componentId: "toast-story-single-warning", role: "alert", name: "", state: "stale Timeline warning", fixture: "Fixtures.sample(\"stale\").as_of", modifierClass: "tl-toast--warning", elementTag: "DIV", textIncludes: ["Timeline stale", "Could not refresh - showing last known Timeline entries from 2026-06-27 01:12:00Z. Retry."] },
      { id: "error", componentId: "toast-story-single-error", role: "alert", name: "", state: "export error toast", fixture: "fixed retry and operator-log guidance", modifierClass: "tl-toast--error", elementTag: "DIV", textIncludes: ["Export failed", "The Evidence export could not be prepared.", "Retry, then check operator logs."] },
      { id: "long_message", componentId: "toast-story-single-long-message", role: "alert", name: "", state: "long audit summary toast", fixture: "Fixtures.sample(\"long_string\")", modifierClass: "tl-toast--info", elementTag: "DIV", textIncludes: ["Audit context", "Audit Transaction retained 147 Audit Changes", "second reviewer."] },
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
      { id: "disconnected", componentId: "reconnect-banner-story-single-disconnected", role: "status", name: "", state: "connection lost", fixture: "phx-error lifecycle selector", modifierClass: "tl-reconnect-banner", elementTag: "DIV", textIncludes: ["Connection lost.", "Read-only information may be stale; actions are paused"], lifecycleClass: "phx-error", visibleMessage: ".tl-reconnect-banner__lost", hiddenMessage: ".tl-reconnect-banner__reconnecting" },
      { id: "reconnecting", componentId: "reconnect-banner-story-single-reconnecting", role: "status", name: "", state: "reconnecting", fixture: "phx-loading lifecycle selector", modifierClass: "tl-reconnect-banner", elementTag: "DIV", textIncludes: ["Reconnecting.", "Actions will remain unavailable until current status is refreshed."], lifecycleClass: "phx-loading", visibleMessage: ".tl-reconnect-banner__reconnecting", hiddenMessage: ".tl-reconnect-banner__lost" },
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
    limitation: "renderer always emits its tooltip node",
    variations: [
      { id: "closed", componentId: "tooltip-story-single-closed", role: "tooltip", name: "", textIncludes: ["Refresh is disabled while the source is reconnecting."], state: "short help content rendered with its trigger association", fixture: "reconnecting-source copy", elementTag: "DIV", overlayInteraction: { kind: "tooltip", triggerName: "Why disabled?", describedBy: "tooltip-story-single-closed" } },
      { id: "open_preview", componentId: "tooltip-story-single-open-preview", role: "tooltip", name: "", textIncludes: ["The source is reconnecting", "refresh is unavailable"], state: "static content inspection; renderer exposes no open state", fixture: "reconnecting-source copy", elementTag: "DIV", overlayInteraction: { kind: "tooltip", triggerName: "Inspect refresh status", describedBy: "tooltip-story-single-open-preview" } },
      { id: "long_content", componentId: "tooltip-story-single-long-content", role: "tooltip", name: "", textIncludes: ["Audit Transaction retained 147 Audit Changes", "東京-42", "Revision reçue à 09:45"], state: "long and non-ASCII content rendered with the trigger association", fixture: "Fixtures.sample(\"long_string\") and Fixtures.sample(\"non_ascii\")", elementTag: "DIV", overlayInteraction: { kind: "tooltip", triggerName: "Audit context", describedBy: "tooltip-story-single-long-content" } },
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
      { id: "open_preview", componentId: "popover-story-single-open-preview", componentSelector: "#popover-story-single-open-preview", role: "dialog", name: "Open policy preview", state: "policy details opened by the production trigger", fixture: "retention.default", elementTag: "DIV", textIncludes: ["Review the retention window"], overlayInteraction: { kind: "popover", triggerName: "Open policy preview", expanded: true, open: true } },
      { id: "long_content", componentId: "popover-story-single-long-content", componentSelector: "#popover-story-single-long-content", role: "dialog", name: "Inspect long policy context", state: "long and non-ASCII content in the opened policy dialog", fixture: "Fixtures.sample(\"long_string\") and Fixtures.sample(\"non_ascii\")", elementTag: "DIV", textIncludes: ["Audit Transaction retained 147 Audit Changes", "東京-42", "Revision reçue à 09:45"], overlayInteraction: { kind: "popover", triggerName: "Inspect long policy context", expanded: true, open: true } },
    ],
  },
  {
    name: "Dropdown",
    path: "/dev/storybook/components/overlays/dropdown",
    routeKey: "components/overlays/dropdown",
    productionSourcePath: "lib/threadline/operator_surface/ui/overlay.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Overlay.dropdown/1",
    purpose: "Dropdown component variations",
    fixture: "shared long_string sample",
    fixtureDetails: "each menu has disabled items without href destinations",
    limitation: "CSV and NDJSON entries are disabled samples without destinations.",
    variations: [
      { id: "closed", componentId: "dropdown-story-single-closed-menu", componentSelector: "#dropdown-story-single-closed-menu", role: "menu", name: "Export actions", state: "export menu starts closed", fixture: "disabled CSV and NDJSON export samples", elementTag: "DIV", overlayInteraction: { kind: "dropdown", triggerName: "Export actions", expanded: false, open: false }, menuItems: ["Download CSV", "Download NDJSON"] },
      { id: "open_preview", componentId: "dropdown-story-single-open-preview-menu", componentSelector: "#dropdown-story-single-open-preview-menu", role: "menu", name: "Open export menu", state: "open menu with both export samples disabled", fixture: "disabled CSV and NDJSON export samples", elementTag: "DIV", overlayInteraction: { kind: "dropdown", triggerName: "Open export menu", expanded: true, open: true }, menuItems: ["Download CSV", "Download NDJSON"] },
      { id: "long_content", componentId: "dropdown-story-single-long-content-menu", componentSelector: "#dropdown-story-single-long-content-menu", role: "menu", name: "Inspect export context", state: "open disabled menu item with complete long audit context", fixture: "Fixtures.sample(\"long_string\")", elementTag: "DIV", textIncludes: ["Audit Transaction retained 147 Audit Changes", "second reviewer."], overlayInteraction: { kind: "dropdown", triggerName: "Inspect export context", expanded: true, open: true }, menuItems: ["Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer."] },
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
      { id: "collapsed", componentId: "accordion-story-single-collapsed-content", componentSelector: "#accordion-story-single-collapsed-content", role: "region", name: "Show Audit Action details", state: "detail region starts collapsed", fixture: "fixed Audit Action context", elementTag: "DIV", overlayInteraction: { kind: "accordion", triggerName: "Show Audit Action details", expanded: false, open: false } },
      { id: "expanded", componentId: "accordion-story-single-expanded-content", componentSelector: "#accordion-story-single-expanded-content", role: "region", name: "Show Audit Action details", state: "detail region is expanded", fixture: "fixed Audit Action context", elementTag: "DIV", textIncludes: ["support.operator@example.invalid", "ticket.reopened", "ticket:4521"], overlayInteraction: { kind: "accordion", triggerName: "Show Audit Action details", expanded: true, open: true } },
      { id: "long_title", componentId: "accordion-story-single-long-title-content", componentSelector: "#accordion-story-single-long-title-content", role: "region", name: "Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer.", state: "expanded region with a long trigger title", fixture: "Fixtures.sample(\"long_string\")", elementTag: "DIV", textIncludes: ["complete long Audit Action context"], overlayInteraction: { kind: "accordion", triggerName: "Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer.", expanded: true, open: true } },
    ],
  },
  {
    name: "Modal",
    path: "/dev/storybook/components/overlays/modal",
    routeKey: "components/overlays/modal",
    productionSourcePath: "lib/threadline/operator_surface/ui/overlay.ex",
    productionFunction: "Threadline.OperatorSurface.UI.Overlay.modal/1",
    purpose: "Destructive retention confirmation",
    fixture: "long_id audit reference from the Threadline sample fixtures",
    fixtureDetails: "a unique confirmation form and exact long audit context in each variation",
    limitation: "The mounted retention route owns authorization and deletion.",
    variations: [
      { id: "default", componentSelector: ".tl-modal-container", role: "dialog", name: "Prune retention window permanently?", state: "default destructive confirmation opened by its local preview trigger", fixture: "Fixtures.sample(\"long_id\")", elementTag: "DIV", textIncludes: ["Permanently remove audit records older than the configured retention window.", "Prune records permanently"], formControl: { role: "textbox", label: "Confirmation text", value: "default" }, overlayInteraction: { kind: "modal", triggerName: "Review prune confirmation", open: true } },
      { id: "long_content", componentSelector: ".tl-modal-container", role: "dialog", name: "Review long audit context before pruning", state: "open confirmation with complete long audit context", fixture: "Fixtures.sample(\"long_string\") and Fixtures.sample(\"long_id\")", elementTag: "DIV", textIncludes: ["Audit Transaction retained 147 Audit Changes", "second reviewer."], formControl: { role: "textbox", label: "Confirmation text", value: "default" }, overlayInteraction: { kind: "modal", triggerName: "Review long prune confirmation", open: true } },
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
    fixtureDetails: "default filter and long shared audit-context help text",
    limitation: "Mounted route filtering remains with the host activity screen.",
    variations: [
      { id: "default", componentSelector: ".tl-drawer-container", role: "dialog", name: "Audit filter drawer", state: "default filter drawer opened by its local preview trigger", fixture: "ticket.reopened", elementTag: "DIV", textIncludes: ["Filter the activity list to matching audit actions."], formControl: { role: "textbox", label: "Audit Action", value: "ticket.reopened", helpText: "Filter the activity list to matching audit actions.", helpId: "drawer-action-help" }, overlayInteraction: { kind: "drawer", triggerName: "Open audit filters", open: true } },
      { id: "long_content", componentSelector: ".tl-drawer-container", role: "dialog", name: "Audit filter drawer", state: "open drawer with complete long filter guidance", fixture: "Fixtures.sample(\"long_string\")", elementTag: "DIV", textIncludes: ["Audit Transaction retained 147 Audit Changes", "second reviewer."], formControl: { role: "textbox", label: "Audit Action", value: "ticket.reopened", helpText: "Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer.", helpId: "drawer-action-long-help" }, overlayInteraction: { kind: "drawer", triggerName: "Open long audit filters", open: true } },
    ],
  },
] as const;
const overlayNativeDocumentation = {
  "/dev/storybook/components/overlays/modal": {
    purpose: "Destructive retention confirmation",
    provenance: "This example uses the long_id audit reference from the Threadline sample fixtures.",
    limitation: "The mounted retention route owns authorization and deletion.",
    variation: "Open the modal to inspect the production confirmation and local controls.",
    note: "The destructive button is intentionally unbound. Escape, Cancel, and backdrop click are local preview controls; they do not establish mounted keyboard focus or retention behavior.",
  },
  "/dev/storybook/components/overlays/drawer": {
    purpose: "Audit action filter drawer",
    provenance: "This example uses the representative audit action value ticket.reopened.",
    limitation: "Mounted route filtering remains with the host activity screen.",
    variation: "Open the drawer to inspect the production filter field and local close controls.",
    note: "Apply filters and Cancel only close this preview; they do not filter host data or establish mounted focus behavior.",
  },
} as const;
const pageStoryDocumentation = {
  "/dev/storybook/foundations/index": {
    purpose: "Foundation rules",
    provenance: "ThreadlinePhoenixWeb.Storybook.Fixtures",
    limitation: "These static examples document visual contracts. The page does not read active host settings.",
  },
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
  "/dev/storybook/states/data_state": {
    purpose: "State renderer guide",
    provenance: "static production-renderer examples",
    limitation: "they do not exercise mounted authorization, database reads, refresh, or host state.",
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
  "/dev/storybook/screens/transactions/acme_4521_excerpt": {
    purpose: "Acme #4521 transaction excerpt",
    provenance: "fixture-manifest-ticket",
    limitation: "Static composition establishes no route, authorization, query, database, clipboard, focus or mutation behavior, and no human comprehension.",
  },
  [storybookRouteForSourceRef("catalog-acme-4521-investigation-flow")]: {
    purpose: "Acme #4521 Support Investigation",
    provenance: "scenario.acme-4521-investigation",
    limitation: "This static story performs no navigation, authorization, database read, refresh, download, focus management, or mutation.",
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
  { id: "data-panel-story-single-stale", selector: "#data-panel-story-single-stale", text: "Could not refresh" },
];
async function expectNoHorizontalOverflow(page: Page) {
  const overflow = await page.evaluate(() => {
    const root = document.documentElement;
    return root.scrollWidth - root.clientWidth;
  });

  expect(overflow).toBeLessThanOrEqual(1);
}

async function expectThreadlinePreview(page: Page, marker: string) {
  const preview = page.locator('[data-threadline-storybook-preview="true"]').first();

  await expect(preview).toBeVisible();
  await expect(preview).toHaveAttribute("data-tl-theme", /^(dark|light|system)$/);
  await expect(preview).toContainText(marker);
  await expectNoHorizontalOverflow(page);
}

async function expectNativeStorybookDocumentation(page: Page, marker: string) {
  const readMore = page.locator("#psb-read-more");
  if (await readMore.isVisible()) await readMore.click();

  const documentation = page.locator("#psb-doc-next");
  await expect(documentation).toBeVisible();
  const purpose = page.getByText(marker, { exact: false }).first();
  await expect(purpose).toBeVisible();
  expect(
    await purpose.evaluate((element) => element.closest(".threadline-ui") === null),
    "native Storybook documentation stays outside the Threadline preview",
  ).toBe(true);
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

  // PhoenixStorybook can hide an individual product preview in its compact shell.
  // Component-owned cases verify the rendered variation; this smoke checks that
  // the story remains present and the Storybook document fits the viewport.
  await expect(page.getByRole("heading").first()).toBeVisible();
  expect(await page.locator('[data-threadline-storybook-preview="true"]').count()).toBeGreaterThan(0);
  await expectNoHorizontalOverflow(page);
}

async function inspectOverlayNativeDocumentation(page: Page, storyPath: keyof typeof overlayNativeDocumentation, requireBoundary: boolean) {
  const copy = overlayNativeDocumentation[storyPath];
  const purpose = page.getByText(copy.purpose, { exact: true });
  const docBody = page.locator("#psb-doc-next .psb-doc").first();
  const variationBlock = page.locator(".psb-variation-block").first();
  const variation = variationBlock.locator(".psb-variation-anchor-link");
  const note = variationBlock.locator(".psb-doc");
  const outsideThreadlineTheme = async (locator: Locator) =>
    (await locator.count()) === 1 && locator.evaluate((element) => element.closest(".threadline-ui") === null);

  if (requireBoundary) {
    const readMore = page.locator("#psb-read-more");
    await expect(readMore, "native component docs keep their expandable body in Storybook chrome").toBeVisible();
    await readMore.click();
    await expect(page.locator("#psb-doc-next")).toBeVisible();
    await expect(purpose).toHaveCount(1);
    await expect(purpose).toBeVisible();
    await expect(docBody).toContainText(copy.provenance);
    await expect(docBody).toContainText(copy.limitation);
    await expect(variation).toContainText(copy.variation);
    await expect(note).toContainText(copy.note);

    for (const { label, locator } of [
      { label: "component purpose", locator: purpose },
      { label: "component provenance and limitations", locator: docBody },
      { label: "variation description", locator: variation },
      { label: "variation note", locator: note },
    ]) {
      expect(await outsideThreadlineTheme(locator), `${label} must remain outside .threadline-ui`).toBe(true);
    }
  }

  return {
    purpose: {
      text: (await purpose.count()) === 1 ? await purpose.innerText() : null,
      count: await purpose.count(),
      outsideThreadlineTheme: await outsideThreadlineTheme(purpose),
    },
    docBody: {
      text: (await docBody.count()) === 1 ? await docBody.innerText() : null,
      count: await docBody.count(),
      outsideThreadlineTheme: await outsideThreadlineTheme(docBody),
    },
    variation: {
      text: (await variation.count()) === 1 ? await variation.innerText() : null,
      count: await variation.count(),
      outsideThreadlineTheme: await outsideThreadlineTheme(variation),
    },
    note: {
      text: (await note.count()) === 1 ? await note.innerText() : null,
      count: await note.count(),
      outsideThreadlineTheme: await outsideThreadlineTheme(note),
    },
  };
}

async function inspectPageStoryDocumentation(page: Page, storyPath: keyof typeof pageStoryDocumentation) {
  const copy = pageStoryDocumentation[storyPath];
  const openPreviewModal = page.locator(".threadline-ui .tl-modal-container.tl-overlay-visible");
  if (await openPreviewModal.count()) {
    await page.keyboard.press("Escape");
    await expect(openPreviewModal, "close the static preview overlay before reading Storybook chrome").toBeHidden();
  }

  const readMore = page.locator("#psb-read-more");
  if (await readMore.isVisible()) await readMore.click();

  const docBody = page.locator("#psb-doc-next").first();
  const purpose = page.getByText(copy.purpose, { exact: true });
  const outsideThreadlineTheme = async (locator: Locator) =>
    (await locator.count()) === 1 && locator.evaluate((element) => element.closest(".threadline-ui") === null);

  await expect(docBody).toContainText(copy.provenance);
  await expect(docBody).toContainText(copy.limitation);
  await expect(purpose).toBeVisible();
  expect(await outsideThreadlineTheme(purpose), "story purpose must remain in Storybook documentation").toBe(true);
  expect(await outsideThreadlineTheme(docBody), "Storybook documentation must remain outside .threadline-ui").toBe(true);
  await expect(page.locator(".threadline-ui").getByText(copy.purpose, { exact: true })).toHaveCount(0);

  return {
    purpose: { text: await purpose.innerText(), outsideThreadlineTheme: await outsideThreadlineTheme(purpose) },
    docBody: {
      text: await docBody.innerText(),
      provenance: copy.provenance,
      limitation: copy.limitation,
      outsideThreadlineTheme: await outsideThreadlineTheme(docBody),
    },
  };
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
  "/dev/storybook/foundations/index",
]);
const phase258NewSourcePaths = [
  "lib/threadline/operator_surface/live/coverage_live/components.ex",
  storybookSourceRef("operations-coverage-readiness").path,
  storybookSourceRef("catalog-path-examples-threadline-phoenix-storybook-groups-toolbar-story-exs").path,
  storybookSourceRef("catalog-path-examples-threadline-phoenix-storybook-groups-detail-header-story-exs").path,
  storybookSourceRef("catalog-path-examples-threadline-phoenix-storybook-groups-data-panel-story-exs").path,
  storybookSourceRef("catalog-path-examples-threadline-phoenix-storybook-groups-modal-destructive-story-exs").path,
  storybookSourceRef("catalog-path-examples-threadline-phoenix-storybook-groups-offline-story-exs").path,
  storybookSourceRef("catalog-path-examples-threadline-phoenix-storybook-groups-permission-denied-story-exs").path,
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
  storybookSourceRef("catalog-path-examples-threadline-phoenix-storybook-foundations-index-story-exs").path,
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
  "lib/threadline/operator_surface/style/08_overlays_motion.css",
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
  "04_controls.css",
  "05_feedback.css",
  "06_layout_primitives.css",
  "07_find_detail.css",
  "08_overlays_motion.css",
  "09_responsive.css",
];
const reportedStorySourceIds = [
  "catalog-path-examples-threadline-phoenix-storybook-components-guides-data-display-story-exs",
  "catalog-data-panel",
  "catalog-path-examples-threadline-phoenix-storybook-components-guides-forms-story-exs",
  "catalog-path-examples-threadline-phoenix-storybook-foundations-index-story-exs",
  "catalog-path-examples-threadline-phoenix-storybook-states-data-state-story-exs",
  "catalog-path-examples-threadline-phoenix-storybook-components-guides-actions-display-page-story-exs",
  "catalog-path-examples-threadline-phoenix-storybook-groups-toolbar-story-exs",
  "catalog-path-examples-threadline-phoenix-storybook-groups-detail-header-story-exs",
  "catalog-path-examples-threadline-phoenix-storybook-groups-data-panel-story-exs",
  "catalog-path-examples-threadline-phoenix-storybook-groups-modal-destructive-story-exs",
  "catalog-path-examples-threadline-phoenix-storybook-groups-offline-story-exs",
  "catalog-path-examples-threadline-phoenix-storybook-groups-permission-denied-story-exs",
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
  "catalog-path-examples-threadline-phoenix-storybook-foundations-index-story-exs",
  "catalog-path-examples-threadline-phoenix-storybook-components-guides-actions-display-page-story-exs",
  "catalog-path-examples-threadline-phoenix-storybook-components-guides-forms-story-exs",
  "catalog-path-examples-threadline-phoenix-storybook-components-guides-data-display-story-exs",
  "catalog-data-panel",
  "catalog-path-examples-threadline-phoenix-storybook-states-data-state-story-exs",
  "storybook-overlay-directory",
  "catalog-path-examples-threadline-phoenix-storybook-groups-toolbar-story-exs",
  "catalog-path-examples-threadline-phoenix-storybook-groups-detail-header-story-exs",
  "catalog-path-examples-threadline-phoenix-storybook-groups-data-panel-story-exs",
  "catalog-path-examples-threadline-phoenix-storybook-groups-modal-destructive-story-exs",
  "catalog-path-examples-threadline-phoenix-storybook-groups-offline-story-exs",
  "catalog-path-examples-threadline-phoenix-storybook-groups-permission-denied-story-exs",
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
  if (await readMore.isVisible()) await readMore.click();

  const purpose = page.getByText(story.purpose, { exact: true });
  const docBody = page.locator("#psb-doc-next .psb-doc").first();
  const anchors = page.locator(".psb-variation-anchor-link");
  const outsideThreadlineTheme = (locator: Locator) =>
    locator.evaluate((element) => element.closest(".threadline-ui") === null);

  await expect(purpose).toBeVisible();
  await expect(docBody).toContainText(story.fixture);
  await expect(docBody).toContainText(story.limitation);
  const documentationCode = docBody.locator("code");
  if (await documentationCode.count()) {
    await expect(documentationCode.first(), "long identifiers stay readable in Storybook documentation").toHaveCSS(
      "overflow-wrap",
      "anywhere",
    );
  }
  await expect(anchors).toHaveCount(story.variations.length);
  expect(await outsideThreadlineTheme(purpose), "component purpose stays in PhoenixStorybook documentation").toBe(true);
  expect(await outsideThreadlineTheme(docBody), "component provenance and limits stay outside .threadline-ui").toBe(true);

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
    const note = block.locator(".psb-doc");
    await expect(note, `variation ${variation.id} has a native note`).toBeVisible();
    expect((await note.innerText()).trim()).not.toBe("");
    expect(await outsideThreadlineTheme(anchor), `variation ${variation.id} description stays in Storybook chrome`).toBe(true);
    expect(await outsideThreadlineTheme(note), `variation ${variation.id} note stays outside .threadline-ui`).toBe(true);
    variationAnchors.push({ id: variation.id, description, href, targetId, note: (await note.innerText()).trim() });
  }

  return {
    purpose: await purpose.innerText(),
    fixtureProvenance: story.fixture,
    operationalLimit: story.limitation,
    nativeDocumentationOutsideProductPreview: true,
    variations: variationAnchors,
  };
}

async function inspectPhase260Viewport(page: Page, story: (typeof phase260FocusedStories)[number], width: number) {
  await page.setViewportSize({ width, height: 900 });

  const componentProofs = [];
  for (const [variationIndex, variation] of story.variations.entries()) {
    const anchor = page.locator(".psb-variation-anchor-link").nth(variationIndex);
    const variationBlock = anchor.locator(
      "xpath=ancestor::*[contains(concat(' ', normalize-space(@class), ' '), ' psb-variation-block ')][1]",
    );

    if ("overlayInteraction" in variation) {
      const interaction = variation.overlayInteraction;
      const trigger = variationBlock.getByRole("button", { name: interaction.triggerName, exact: true });
      await expect(trigger, `${variation.id} has its own production trigger`).toBeVisible();

      if (interaction.kind === "tooltip") {
        const relationship = trigger.locator(
          "xpath=ancestor::*[contains(concat(' ', normalize-space(@class), ' '), ' tl-tooltip-trigger ')][1]",
        );
        await expect(relationship).toHaveAttribute("aria-describedby", interaction.describedBy);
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
          await trigger.click();
          await expect(trigger).toHaveAttribute("aria-expanded", "true");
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
      semantic = page.getByRole(variation.role, { name: variation.name, exact: true });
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
    if (emptyResponsiveTable || !overlayVisible) await expect(component).toBeAttached();
    else await expect(semantic).toBeVisible();
    if ("componentId" in variation) await expect(component).toHaveAttribute("id", variation.componentId);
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
      await expect(component).toBeVisible();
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
          await expect(menuItems.nth(index)).toHaveAttribute("aria-disabled", "true");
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
    if ("codeText" in variation) await expect(component.locator("code")).toHaveText(variation.codeText);
    if ("referenceValue" in variation) {
      const reference = component.locator(".tl-secondary-ref");
      await expect(reference).toHaveAttribute("title", variation.referenceValue);
      await expect(reference).toHaveAttribute("data-tl-copy", variation.referenceValue);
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
      const control = variationBlock.getByRole(variation.formControl.role, {
        name: variation.formControl.label,
        exact: true,
      });
      if ("type" in variation.formControl) {
        await expect(control).toHaveAttribute("type", variation.formControl.type);
      }
      await expect(control).toHaveValue(variation.formControl.value);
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
    }
    if ("dataTable" in variation) {
      await expect(component).toHaveAttribute("aria-label", variation.name);
      await expect(component.locator("tbody")).toHaveAttribute("id", `${variation.componentId}-body`);
      const headers = component.locator("thead th");
      await expect(headers).toHaveText(variation.dataTable.headers);
      const rows = component.locator("tbody > tr");
      if ("repeatedLabels" in variation) {
        await expect(rows, "the canonical dense fixture keeps its 25 rows").toHaveCount(variation.repeatedLabels.count);
        const identities = await rows.locator("td:nth-child(1)").allTextContents();
        const operations = await rows.locator("td:nth-child(3)").allTextContents();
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
    if ("groupSemantics" in variation) {
      const group = variationBlock.getByRole("group", {
        name: variation.groupSemantics.legend,
        exact: true,
      });
      await expect(group).toHaveAttribute("id", variation.componentId);
      await expect(group.locator("legend")).toHaveText(variation.groupSemantics.legend);
      await expect(
        group.getByRole("checkbox", { name: variation.groupSemantics.checkbox, exact: true }),
      ).toBeVisible();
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
      const close = component.getByRole("button", { name: "Close", exact: true });
      await expect(close, `${variation.id} keeps the production local close control`).toBeVisible();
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
          transform: preview ? getComputedStyle(preview).transform : "none",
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
      expect(containment.transform, "the fixed toast is contained by its own preview wrapper").not.toBe("none");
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
    }
    if ("lifecycleClass" in variation) {
      const lifecycleRoot = component.locator("xpath=ancestor::*[@data-phx-main][1]");
      await expect(lifecycleRoot).toHaveClass(new RegExp(`(?:^|\\s)${variation.lifecycleClass}(?:\\s|$)`));
      await expect(component.locator(variation.visibleMessage)).toBeVisible();
      await expect(component.locator(variation.hiddenMessage)).toBeHidden();
    }
    if (["alert", "search", "tablist", "group", "status"].includes(variation.role)) {
      await expect(component).toHaveAttribute("role", variation.role);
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
      await expect(buttons).toHaveCount(variation.segmentStates.length);
      for (const expected of variation.segmentStates) {
        const button = component.getByRole("button", { name: expected.label, exact: true });
        await expect(button).toHaveAttribute("type", "button");
        await expect(button).toHaveAttribute("aria-pressed", String(expected.pressed));
        await expect(button).not.toHaveAttribute("phx-click");
      }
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
      expect(variation.href, `${variation.id} stays a local fragment`).toMatch(/^#/);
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
  expect(viewport.productThemes.every((theme) => theme === "dark"), "the authored product theme stays independent from Storybook shell mode").toBe(true);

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
      Array.from(root.querySelectorAll<HTMLElement>(selector)).map((element) => {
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
    expect(verdict.counts.map(({ label }) => label)).toEqual(["Covered", "Needs capture", "Expected gaps"]);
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
  const preview = page.locator(".threadline-ui[data-tl-theme]").filter({ hasText: story.marker });
  const storyContent = preview.locator(".tl-coverage-readiness-story");
  const region = storyContent.getByRole("region", { name: "Selected schema readiness", exact: true });
  const status = region.locator(".tl-coverage-verdict__status");
  const heading = region.locator(".tl-coverage-verdict__title");
  const countRows = region.locator(".tl-coverage-verdict__count");
  const nextStep = region.locator(".tl-coverage-verdict__next-step");
  const expectedHeading = "Ready for tracked tables in public: 3 covered, 1 expected gaps excluded.";
  const expectedCounts = [
    { label: "Covered", value: "3" },
    { label: "Needs capture", value: "0" },
    { label: "Expected gaps", value: "1" },
  ];
  const expectedNextStep = "Expected gaps are excluded from readiness. Run mix threadline.verify_coverage, then refresh.";

  await expectThreadlinePreview(page, story.marker);
  await expect(preview).toHaveCount(1);
  await expect(preview).toHaveAttribute("data-tl-theme", "dark");
  await expect(storyContent).toHaveCount(1);
  await expect(storyContent).not.toHaveAttribute("aria-label");
  await expect(region).toHaveCount(1);
  await expect(status).toHaveText("Ready for tracked tables");
  await expect(heading).toHaveText(expectedHeading);
  await expect(nextStep).toHaveText(expectedNextStep);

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
  const expectedHeading = "Ready for tracked tables in public: 3 covered, 1 expected gaps excluded.";
  const expectedCounts = [
    { label: "Covered", value: "3" },
    { label: "Needs capture", value: "0" },
    { label: "Expected gaps", value: "1" },
  ];
  const expectedNextStep = "Expected gaps are excluded from readiness. Run mix threadline.verify_coverage, then refresh.";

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
      ["Covered", "Needs capture", "Expected gaps", "3", "0", "1", disclaimerText].includes(target.text),
    );
    const clipping = verdictTargets.flatMap((target) => target.clippingAncestors.map((ancestor) => ({
      target: target.text,
      targetClass: target.className,
      ancestor,
    })));
    const actualText = (await region.innerText()).replace(/\s+/g, " ").trim();

    expect(actualText).toContain(expectedHeading);
    expect(actualText).toContain("Covered 3");
    expect(actualText).toContain("Needs capture 0");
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
    await dropdown.locator("xpath=ancestor::button[1]").click();
    await dropdown.getByText(mode === "light" ? "Light" : "Dark", { exact: true }).click();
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
  const expectedHeading = "Ready for tracked tables in public: 3 covered, 1 expected gaps excluded.";
  const expectedNextStep = "Expected gaps are excluded from readiness. Run mix threadline.verify_coverage, then refresh.";
  const expectedCounts = [
    { label: "Covered", value: "3" },
    { label: "Needs capture", value: "0" },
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
    const readMore = page.locator("#psb-read-more");
    if (await readMore.isVisible()) await readMore.click();
    const body = page.locator("#psb-doc-next");
    await expect(body).toBeVisible();
    expandedDocumentation = (await body.innerText()).replace(/\s+/g, " ").trim();
    for (const marker of [
      "tracked-ready",
      "three covered tables",
      "schema_migrations",
      "database migration history",
      "schema selection",
      "authorization",
      "database reads",
      "refresh",
      "remediation",
    ]) {
      expect(expandedDocumentation, `expanded native documentation must include ${marker}`).toContain(marker);
    }
    const bodyOutsideTheme = await body.evaluate((element) => element.closest(".threadline-ui") === null);
    expect(bodyOutsideTheme).toBe(true);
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
  let bodySampleScreenshot: string | null = null;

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

      if (story.category === "foundation") {
        const bodyCard = page.locator(".tl-card").filter({ has: page.getByTestId("foundation-body-sample") }).first();
        expect.soft(await bodyCard.count(), "Foundation must retain the real body-text sample").toBe(1);
        bodySampleScreenshot = await retainEvidence(
          testInfo,
          `foundation-body-role-${captureState}.png`,
          await bodyCard.screenshot({ animations: "disabled" }),
          "image/png",
          evidenceTarget,
        );
      }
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
      foundationBodySample: bodySampleScreenshot,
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

function colorHex(value: string) {
  const trimmed = value.trim().toLowerCase();
  if (/^#[0-9a-f]{6}$/.test(trimmed)) return trimmed;
  const rgb = trimmed.match(/^rgba?\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)/);
  if (!rgb) return trimmed;
  return `#${rgb.slice(1, 4).map((channel) => Number(channel).toString(16).padStart(2, "0")).join("")}`;
}

function browserWeightMatches(descriptor: string, requested: number) {
  const weights = descriptor.match(/\d+(?:\.\d+)?/g)?.map(Number) ?? [];
  if (weights.length >= 2) return requested >= weights[0] && requested <= weights[1];
  return weights[0] === requested;
}

async function collectFoundationProof(page: Page, route: string, resources: Record<string, unknown>[]) {
  const localCss = orderedStyleSegments
    .map((file) => readFileSync(resolve(repositoryRoot, `lib/threadline/operator_surface/style/${file}`), "utf8"))
    .join("");
  const renderedPreviews = await page.locator(".threadline-ui[data-tl-theme]").evaluateAll((roots) =>
    roots.map((root) => ({
      theme: root.getAttribute("data-tl-theme"),
      styles: Array.from(root.querySelectorAll(":scope > style")).map((style) => style.textContent ?? ""),
    })),
  );
  const cssCopies = renderedPreviews.flatMap((preview) =>
    preview.styles
      .filter((css) => css.includes("--tl-color-bg"))
      .map((css) => ({ theme: preview.theme, sha256: sha256(css), exactLocalMatch: css === localCss })),
  );
  const fontCss = renderedPreviews
    .flatMap((preview) => preview.styles)
    .find((css) => css.includes("@font-face")) ?? "";
  const faceBlocks = [...fontCss.matchAll(/@font-face\s*\{([^}]*)\}/gs)].map(([, block]) => {
    const family = block.match(/font-family:\s*"([^"]+)"/)?.[1] ?? "";
    const weight = block.match(/font-weight:\s*([^;]+);/)?.[1]?.trim() ?? "";
    const encoded = block.match(/url\("data:font\/woff2;base64,([^"]+)"\)/)?.[1] ?? "";
    const asset = approvedFontAssets.find((font) => font.family === family && font.weight === weight);
    const servedBytes = encoded ? Buffer.from(encoded, "base64") : Buffer.alloc(0);
    const localBytes = asset
      ? readFileSync(resolve(repositoryRoot, `brand/assets/fonts/web/${asset.file}`))
      : Buffer.alloc(0);

    return {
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
  });
  const brand = JSON.parse(readFileSync(resolve(repositoryRoot, "brand/brand.json"), "utf8"));
  const namedColor = (colors: Array<{ name: string; hex: string }>, name: string) =>
    colors.find((color) => color.name === name)?.hex ?? null;
  const deletedOperation = brand.color.operations.find((operation: { name: string }) => operation.name === "Delete");
  const expectedThemeColors = {
    dark: {
      "--tl-color-bg": namedColor(brand.color.dark, "Threadline Black"),
      "--tl-color-surface": namedColor(brand.color.dark, "Graphite"),
      "--tl-color-text": namedColor(brand.color.dark, "Fog"),
      "--tl-color-accent": namedColor(brand.color.dark, "Thread Blue"),
      "--tl-color-danger": deletedOperation?.textDark ?? null,
    },
    light: {
      "--tl-color-bg": namedColor(brand.color.light, "Paper"),
      "--tl-color-surface": namedColor(brand.color.light, "Card White"),
      "--tl-color-text": namedColor(brand.color.light, "Ink"),
      "--tl-color-accent": namedColor(brand.color.light, "Thread Blue Deep"),
      "--tl-color-danger": deletedOperation?.textLight ?? null,
    },
  };
  const rendered = await page.evaluate(async () => {
    const dark = document.querySelector<HTMLElement>('.threadline-ui[data-tl-theme="dark"]');
    const light = document.querySelector<HTMLElement>('.threadline-ui[data-tl-theme="light"]');
    const leafText = (root: HTMLElement | null, text: string) =>
      root
        ? Array.from(root.querySelectorAll<HTMLElement>("*"))
            .find((element) => !element.children.length && element.textContent?.trim() === text) ?? null
        : null;
    const heading = dark?.querySelector<HTMLElement>(".tl-page__title") ?? null;
    const body = dark?.querySelector<HTMLElement>("[data-testid='foundation-body-sample']") ?? null;
    const label = leafText(dark, "Recorded");
    const identifier = dark?.querySelector<HTMLElement>("code") ?? null;
    const requested = [
      { family: "Threadline Familjen Grotesk", weight: 600, size: 28, element: heading },
      { family: "Threadline Geist", weight: 400, size: 16, element: body },
      { family: "Threadline Geist", weight: 600, size: 12, element: label },
      { family: "Threadline IBM Plex Mono", weight: 400, size: 13, element: identifier },
    ];
    const fontRequests = [];

    for (const request of requested) {
      const sample = request.element?.textContent?.trim() || "Threadline";
      const loaded = await document.fonts.load(
        `${request.weight} ${request.size}px "${request.family}"`,
        sample,
      );
      fontRequests.push({
        family: request.family,
        weight: request.weight,
        loaded: loaded.map((face) => ({
          family: face.family,
          weight: face.weight,
          status: face.status,
        })),
      });
    }

    await document.fonts.ready;
    const role = (element: HTMLElement | null) => {
      if (!element) return null;
      const style = getComputedStyle(element);
      return {
        text: element.textContent?.trim() ?? "",
        className: typeof element.className === "string" ? element.className : "",
        fontFamily: style.fontFamily,
        fontSize: style.fontSize,
        fontWeight: style.fontWeight,
        lineHeight: style.lineHeight,
        fontVariantNumeric: style.fontVariantNumeric,
      };
    };
    const resolveColor = (root: HTMLElement | null, token: string) => {
      if (!root) return null;
      const style = getComputedStyle(root);
      let value = style.getPropertyValue(token).trim();

      for (let depth = 0; depth < 4; depth += 1) {
        const variable = value.match(/^var\(\s*(--[a-zA-Z0-9_-]+)\s*\)$/);
        if (!variable) break;
        value = style.getPropertyValue(variable[1]).trim();
      }

      const rgb = value.match(/^rgba?\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)/);
      if (!rgb) return value.toLowerCase();
      return `#${rgb.slice(1, 4).map((channel) => Number(channel).toString(16).padStart(2, "0")).join("")}`;
    };
    const themeColors = (root: HTMLElement | null) =>
      Object.fromEntries(
        ["--tl-color-bg", "--tl-color-surface", "--tl-color-text", "--tl-color-accent", "--tl-color-danger"].map(
          (token) => [token, resolveColor(root, token)],
        ),
      );
    const viewport = {
      width: window.innerWidth,
      height: window.innerHeight,
      deviceScaleFactor: window.devicePixelRatio,
      visualViewportScale: window.visualViewport?.scale ?? null,
      cssZoom: getComputedStyle(document.documentElement).zoom,
      browserChromeZoom: "not observable in the managed headless browser; not inferred from device scale",
    };

    return {
      viewport,
      threadlineThemes: Array.from(document.querySelectorAll(".threadline-ui[data-tl-theme]")).map((root) =>
        root.getAttribute("data-tl-theme"),
      ),
      systemScheme: window.matchMedia("(prefers-color-scheme: dark)").matches ? "dark" : "light",
      storybook: {
        colorModeEnabled: document.querySelector("[data-psb-color-mode]")?.getAttribute("data-psb-color-mode") ?? null,
        selectedColorMode: document.querySelector("#psb-colormode-dropdown")?.getAttribute("data-psb-selected-mode") ?? null,
      },
      themeColors: {
        dark: themeColors(dark),
        light: themeColors(light),
      },
      roles: {
        heading: role(heading),
        body: role(body),
        label: role(label),
        identifier: role(identifier),
        tabularRefs: Array.from(document.querySelectorAll<HTMLElement>(".threadline-ui[data-tl-theme=dark] .tl-secondary-ref")).map(role),
      },
      fontRequests,
      loadedFaces: Array.from(document.fonts).map((face) => ({
        family: face.family,
        weight: face.weight,
        status: face.status,
      })),
      content: Array.from(document.querySelectorAll<HTMLElement>(".threadline-ui[data-tl-theme] .tl-storybook-preview")).map(
        (preview) => ({
          theme: preview.closest<HTMLElement>(".threadline-ui")?.getAttribute("data-tl-theme") ?? null,
          text: (preview.innerText || "").trim().slice(0, 3000),
        }),
      ),
    };
  });
  const layout = await measureVisibleStoryContent(page);
  const expectedLocalStylesheet = sha256(localCss);
  const fontCssSha256 = fontCss ? sha256(fontCss) : null;

  return {
    route,
    renderedPreviews: renderedPreviews.map((preview) => ({
      theme: preview.theme,
      inlineStyleCount: preview.styles.length,
    })),
    css: {
      declaredCascadeOrder: orderedStyleSegments,
      localSha256: expectedLocalStylesheet,
      servedCopies: cssCopies,
      exactMatch: cssCopies.length > 0 && cssCopies.every((copy) => copy.exactLocalMatch),
      matchingCopies: cssCopies.filter((copy) => copy.exactLocalMatch).length,
    },
    fonts: {
      localCssSha256: fontCssSha256,
      faceCount: faceBlocks.length,
      faces: faceBlocks,
    },
    expectedThemeColors,
    rendered,
    externalResources: resources,
    layout,
    limitations: [
      "Managed headless browser chrome zoom is not observable; only CSS zoom and visualViewport scale are recorded.",
      "Embedded font byte equality does not establish glyph coverage outside the approved Latin subset.",
    ],
  };
}

function assertFoundationProof(proof: Awaited<ReturnType<typeof collectFoundationProof>>) {
  expect.soft(proof.css.exactMatch, "served Threadline CSS must match the declared local cascade").toBe(true);
  expect.soft(proof.fonts.faceCount, "the served stylesheet must carry all four approved font faces").toBe(4);

  for (const face of proof.fonts.faces) {
    expect.soft(face.bytesMatch, `${face.family} ${face.weight} bytes must match the approved WOFF2`).toBe(true);
    expect.soft(face.style).toBe("normal");
    expect.soft(face.display).toBe("swap");
    expect.soft(face.formatWoff2).toBe(true);
  }

  for (const [theme, expectedColors] of Object.entries(proof.expectedThemeColors)) {
    const actual = proof.rendered.themeColors[theme as "dark" | "light"];
    expect.soft(actual, `${theme} Threadline theme must be present`).not.toBeNull();

    for (const [token, expected] of Object.entries(expectedColors)) {
      expect.soft(actual?.[token], `${theme} ${token} must match brand/brand.json`).toBe(colorHex(expected ?? ""));
    }
  }

  const expectedRoles = {
    heading: {
      family: "Threadline Familjen Grotesk",
      size: "28px",
      weight: "600",
      lineHeight: "33.6px",
    },
    body: { family: "Threadline Geist", size: "16px", weight: "400", lineHeight: "24.8px" },
    label: { family: "Threadline Geist", size: "12px", weight: "600", lineHeight: "14.4px" },
    identifier: {
      family: "Threadline IBM Plex Mono",
      size: "13px",
      weight: "400",
      lineHeight: "19.5px",
    },
  };

  for (const [name, expected] of Object.entries(expectedRoles)) {
    const actual = proof.rendered.roles[name as keyof typeof expectedRoles];
    expect.soft(actual, `${name} sample must exist in the real Foundation story`).not.toBeNull();
    expect.soft(actual?.fontFamily.toLowerCase(), `${name} must use the approved family`).toContain(expected.family.toLowerCase());
    expect.soft(actual?.fontSize, `${name} must use the approved size`).toBe(expected.size);
    expect.soft(actual?.fontWeight, `${name} must use the approved weight`).toBe(expected.weight);
    expect.soft(actual?.lineHeight, `${name} must use the approved line height`).toBe(expected.lineHeight);
  }

  for (const request of proof.rendered.fontRequests) {
    const matches = request.loaded.filter(
      (face) =>
        face.family.replaceAll('"', "").toLowerCase() === request.family.toLowerCase() &&
        browserWeightMatches(face.weight, request.weight),
    );
    expect.soft(matches.length, `${request.family} ${request.weight} must resolve to a FontFace`).toBeGreaterThan(0);
    expect.soft(matches.every((face) => face.status === "loaded"), `${request.family} ${request.weight} must be loaded`).toBe(true);
  }

  for (const reference of proof.rendered.roles.tabularRefs) {
    expect.soft(reference.fontVariantNumeric, "identifier references must retain tabular numerals").toContain("tabular-nums");
  }
}

async function collectReportedStoryScenario(
  page: Page,
  story: { category: string; path: string; marker: string },
  testInfo: TestInfo,
  evidenceTarget: EvidenceTarget,
) {
  let scenario: Record<string, unknown>;

  switch (story.path) {
    case "/dev/storybook/states/data_state": {
      const guide = page.locator("main");
      const ownerLinks = await guide.locator('a[href^="/dev/storybook/"]').evaluateAll((links) =>
        links.map((link) => (link as HTMLAnchorElement).getAttribute("href")),
      );
      await expect(guide).toContainText("Browse each production state separately.");
      await expect(page.locator(".threadline-ui")).toHaveCount(0);
      expect(ownerLinks).toEqual([
        "/dev/storybook/states/loading",
        "/dev/storybook/states/no_data",
        "/dev/storybook/states/permission",
        "/dev/storybook/states/unavailable",
        "/dev/storybook/states/redacted",
        "/dev/storybook/states/pruned",
        "/dev/storybook/states/fallback",
        "/dev/storybook/components/data/empty_state",
        "/dev/storybook/components/data/error_state",
        "/dev/storybook/components/data/stale_banner",
        "/dev/storybook/components/display/kv",
        "/dev/storybook/components/page/pager",
        "/dev/storybook/components/data/data_table",
      ]);
      scenario = {
        ownerLinks,
        productPreviewCount: 0,
        nativeDocumentation: await inspectPageStoryDocumentation(page, story.path as keyof typeof pageStoryDocumentation),
      };
      break;
    }
    case "/dev/storybook/components/guides/data_display": {
      const nativeDocumentation = await inspectPageStoryDocumentation(page, story.path as keyof typeof pageStoryDocumentation);
      const docBody = page.locator("#psb-doc-next").first();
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
      const docBody = page.locator("#psb-doc-next").first();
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
      const docBody = page.locator("#psb-doc-next").first();
      const ownerLinks = docBody.locator('a[href^="/dev/storybook/components/forms/"]');
      await expect(page.locator(".threadline-ui"), "native form guide has no Threadline product preview").toHaveCount(0);
      await expect(ownerLinks, "form guide links directly to each focused form component").toHaveCount(10);
      const hrefs = await ownerLinks.evaluateAll((links) => links.map((link) => (link as HTMLAnchorElement).getAttribute("href")));
      expect(new Set(hrefs).size, "form guide links must resolve to unique owners").toBe(hrefs.length);
      for (const href of hrefs) expect(href).toMatch(/^\/dev\/storybook\/components\/forms\//);
      scenario = {
        focusedFormLinks: hrefs,
        nativeDocumentation: await inspectPageStoryDocumentation(page, story.path as keyof typeof pageStoryDocumentation),
      };
      break;
    }
    case "/dev/storybook/components/guides/actions_display_page": {
      const preview = page.locator(".threadline-ui[data-tl-theme]");
      await expect(preview, "component guide prose stays in Storybook chrome").toHaveCount(0);
      const docBody = page.locator("#psb-doc-next").first();
      const ownerLinks = docBody.locator('a[href^="/dev/storybook/components/"]');
      await expect(ownerLinks, "guide links directly to the focused component stories").toHaveCount(21);
      const hrefs = await ownerLinks.evaluateAll((links) => links.map((link) => (link as HTMLAnchorElement).getAttribute("href")));
      expect(new Set(hrefs).size, "component guide links must resolve to unique story owners").toBe(hrefs.length);
      for (const href of hrefs) expect(href).toMatch(/^\/dev\/storybook\/components\/(actions|display|page)\//);
      scenario = {
        focusedComponentLinks: hrefs,
        nativeDocumentation: await inspectPageStoryDocumentation(page, story.path as keyof typeof pageStoryDocumentation),
      };
      break;
    }
    case "/dev/storybook/foundations/index": {
      const darkPreview = page.locator(".threadline-ui[data-tl-theme='dark']").first();
      scenario = {
        foundationText: await darkPreview.innerText(),
        typographySample: await darkPreview
          .locator(".tl-card")
          .filter({ has: page.getByTestId("foundation-body-sample") })
          .first()
          .innerText(),
        nativeDocumentation: await inspectPageStoryDocumentation(page, story.path as keyof typeof pageStoryDocumentation),
      };
      break;
    }
    case "/dev/storybook/screens/transactions/acme_4521_excerpt": {
      const preview = page.locator('[data-threadline-storybook-preview="true"]').first();
      await expect(preview.locator(".tl-page__title")).toHaveText("Acme #4521 Support investigation");
      await expect(preview.locator(".tl-page__lede")).toHaveCount(0);
      await expect(preview.getByRole("heading", { name: "Audit Transaction", exact: true })).toBeVisible();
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
      await expect(preview).toContainText("Estimated AuditChange candidates");
      await expect(preview).toContainText("Completed");
      scenario = {
        productContent: await preview.innerText(),
        nativeDocumentation: await inspectPageStoryDocumentation(page, story.path as keyof typeof pageStoryDocumentation),
      };
      break;
    }
    case storybookRouteForSourceRef("catalog-acme-4521-investigation-flow"): {
      const docBody = page.locator("#psb-doc-next").first();
      const nativeDocumentation = await inspectPageStoryDocumentation(page, story.path as keyof typeof pageStoryDocumentation);
      const ownerLinks = await docBody.locator('a[href^="/dev/storybook/"]').evaluateAll((links) =>
        links.map((link) => (link as HTMLAnchorElement).getAttribute("href")),
      );
      const transactionRoute = storybookRouteForSourceRef("catalog-transaction-screen-acme-4521-excerpt");
      expect(ownerLinks, "the flow links to its represented Transaction screen").toEqual([transactionRoute]);
      const transactionLink = docBody.getByRole("link", { name: /Acme #4521 transaction\s+excerpt/ });
      await expect(transactionLink).toHaveAttribute("href", transactionRoute);
      await transactionLink.focus();
      await expect(transactionLink, "the flow's screen link must be keyboard reachable").toBeFocused();
      await expect(page.locator(".threadline-ui"), "flow documentation stays outside the product preview").toHaveCount(0);
      scenario = { ownerLinks, nativeDocumentation, productPreviewCount: 0 };
      break;
    }
    case "/dev/storybook/components/overlays/modal": {
      const preview = page.locator(".threadline-ui[data-tl-theme]").first();
      const modalContainer = page.locator(".tl-modal-container");
      const dialog = page.getByRole("dialog");
      const trigger = preview.getByRole("button", { name: "Review prune confirmation", exact: true });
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
      await expect(dialog.locator("#storybook-prune-confirm")).toHaveValue("default");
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

async function exercisePhase261CatalogRoute(
  page: Page,
  testInfo: TestInfo,
  story: (typeof phase261CatalogStories)[number],
  expectedContent?: string,
) {
  const target = evidenceTargetForStory(testInfo, story.path);
  const caseKey = testInfo.title.replace(/[^a-zA-Z0-9-]/g, "-").toLowerCase();
  const storySource = readFileSync(resolve(repositoryRoot, story.sourcePath), "utf8");
  const hasThreadlinePreview = storySource.includes("threadline_preview");
  const finishResourceCapture = beginResourceCapture(page);
  await page.setViewportSize({ width: 1280, height: 900 });
  const legacyGuideRoutes = new Set([
    "/dev/storybook/forms/field",
    "/dev/storybook/data_display/data_table",
  ]);
  const currentBeforeGuideCapture =
    process.env.THREADLINE_PHASE261_CAPTURE_STATE === "before" && legacyGuideRoutes.has(story.path);

  // The old guide routes have no visible native sidebar owner before their move.
  // Capture those pages by URL; the after-state still requires keyboard discovery.
  await page.goto(currentBeforeGuideCapture ? story.path : storybookIndexPath);
  if (!currentBeforeGuideCapture) {
    await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
    const routeLink = page.locator(`a[href="${story.path}"]`).first();
    const sidebar = page.locator("#psb-sidebar nav");
    const ensureFolderOpen = async (label: string, context: string) => {
      const folder = sidebar.getByText(label, { exact: true });
      await expect(folder, `${context} must be discoverable in the native Storybook sidebar`).toBeVisible();
      const folderAction = () => folder.evaluate((element) => element.parentElement?.getAttribute("phx-click"));
      if ((await folderAction()) === "open-folder") {
        await folder.click();
        await expect.poll(folderAction, { timeout: 15_000 }).toBe("close-folder");
      }
    };
    if (story.path.startsWith("/dev/storybook/components/guides/") && !(await routeLink.isVisible())) {
      await ensureFolderOpen("Guides", "Components/Guides");
    }
    if (story.path.startsWith("/dev/storybook/groups/") && !(await routeLink.isVisible())) {
      await ensureFolderOpen("Groups", "Groups");
    }
    if (story.path.startsWith("/dev/storybook/screens/") && !(await routeLink.isVisible())) {
      await ensureFolderOpen("Screens", "Screens");
      for (const section of story.routeKey.split("/").slice(1, -1)) {
        if (await routeLink.isVisible()) break;
        const sectionLabel = section
          .split(/[_-]/)
          .map((word) => `${word.charAt(0).toUpperCase()}${word.slice(1)}`)
          .join(" ");
        await ensureFolderOpen(sectionLabel, `Screens/${sectionLabel}`);
      }
    }
    await expect(routeLink, `${story.path} must be a native Storybook link`).toBeVisible();
    await routeLink.focus();
    await expect(routeLink, "native Storybook links must be keyboard reachable").toBeFocused();
    await page.keyboard.press("Enter");
    await expect.poll(() => new URL(page.url()).pathname, { timeout: 15_000 }).toBe(story.path);
  }
  await expect.poll(() => new URL(page.url()).pathname, { timeout: 15_000 }).toBe(story.path);
  await expect(page.locator("#psb-live-container")).toBeVisible();
  if (currentBeforeGuideCapture) {
    await inspectPageStoryDocumentation(page, story.path as keyof typeof pageStoryDocumentation);
  } else if (hasThreadlinePreview) {
    await expect(page.locator(".threadline-ui[data-tl-theme]:visible").first()).toBeVisible();
    if (story.routeKey.startsWith("groups/")) {
      const preview = page.locator(".threadline-ui[data-tl-theme]:visible").first();
      switch (story.routeKey) {
        case "groups/toolbar": {
          const toolbars = preview.getByRole("search");
          await expect(toolbars).toHaveCount(2);
          await expect(toolbars.nth(0)).toBeVisible();
          await expect(toolbars.nth(0)).toHaveAttribute("aria-disabled", "false");
          await expect(toolbars.nth(1)).toHaveAttribute("aria-disabled", "true");
          const applyButtons = preview.getByRole("button", { name: "Apply filters", exact: true });
          await expect(applyButtons).toHaveCount(2);
          await expect(applyButtons.nth(0)).toBeEnabled();
          await expect(applyButtons.nth(1)).toBeDisabled();
          break;
        }
        case "groups/detail_header": {
          await expect(preview.getByRole("heading", { name: "Transaction detail group", exact: true })).toBeVisible();
          await expect(preview.getByRole("heading", { name: "Ticket reply changed", exact: true })).toBeVisible();
          const references = preview.locator(".tl-secondary-ref");
          await expect(references).toHaveCount(2);
          await expect(references.first()).toHaveAttribute("title", /correlation\/threadline/);
          break;
        }
        case "groups/data_panel": {
          const regions = preview.locator(".tl-data-panel__region");
          await expect(regions).toHaveCount(2);
          await expect(regions.nth(0)).toHaveAttribute("data-state", "ok");
          await expect(regions.nth(0).getByRole("table")).toBeVisible();
          await expect(regions.nth(1)).toHaveAttribute("data-state", "empty");
          await expect(regions.nth(1)).toContainText("No audit changes yet");
          break;
        }
        case "groups/modal_destructive": {
          const dialog = preview.getByRole("dialog");
          await expect(dialog).toBeVisible();
          await expect(dialog.getByRole("heading", { name: "Prune retention window permanently?", exact: true })).toBeVisible();
          const destructiveButton = dialog.getByRole("button", { name: "Prune records permanently", exact: true });
          await expect(destructiveButton).toBeVisible();
          expect(await destructiveButton.evaluate((element) =>
            element.hasAttribute("phx-click") || element.hasAttribute("data-confirm"),
          )).toBe(false);
          break;
        }
        case "groups/offline": {
          const reconnectStatus = preview.locator(".tl-reconnect-banner");
          await expect(reconnectStatus).toHaveCount(1);
          await expect(reconnectStatus).toHaveAttribute("role", "status");
          await expect(reconnectStatus).toBeHidden();
          await expect(preview.getByRole("alert")).toContainText("Timeline data is stale while the source reconnects.");
          await expect(preview.getByRole("button", { name: "Retry while reconnecting", exact: true })).toBeDisabled();
          break;
        }
        case "groups/permission_denied": {
          const alert = preview.getByRole("alert");
          await expect(alert).toContainText("You do not have access to this audit data");
          await expect(alert).toContainText("audit:read");
          break;
        }
      }
      if (story.routeKey.startsWith("screens/exports/")) {
        const exportJobs = preview.locator('[data-testid="export-job"]');
        switch (story.routeKey) {
          case "screens/exports/ordinary":
            await expect(exportJobs).toHaveCount(1);
            await expect(preview.locator("#operation-exports-ordinary")).toContainText(
              "Showing the most recent 1 export job",
            );
            await expect(exportJobs.first()).toContainText("Completed");
            break;
          case "screens/exports/empty":
          case "screens/exports/zero":
            await expect(exportJobs).toHaveCount(0);
            await expect(preview.getByRole("heading", { name: "No export jobs", exact: true })).toBeVisible();
            break;
          case "screens/exports/loading":
            await expect(preview.getByRole("status")).toContainText("Loading");
            break;
          case "screens/exports/error":
            await expect(preview.getByRole("alert")).toContainText("Export history could not be loaded");
            break;
          case "screens/exports/denied":
            await expect(preview.getByRole("alert")).toContainText("You do not have access to this audit data");
            break;
          case "screens/exports/partial":
            await expect(exportJobs).toHaveCount(1);
            await expect(exportJobs.first()).toContainText("Not started");
            break;
          case "screens/exports/many":
            await expect(exportJobs).toHaveCount(5);
            await expect(preview.locator("#operation-exports-many")).toContainText(
              "Showing the most recent 5 export jobs",
            );
            break;
          case "screens/exports/long_text": {
            const longId = `chg_00000000-0000-4000-8000-182182182182/correlation/${"threadline-".repeat(8)}`;
            const longCorrelation =
              "Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer.";
            await expect(exportJobs).toHaveCount(1);
            await expect(exportJobs.first()).toHaveAttribute(
              "id",
              `operation-exports-long-text-job-${longId}`,
            );
            const copiedValues = await exportJobs.first().locator("code[data-tl-copy]").evaluateAll((elements) =>
              elements.map((element) => element.getAttribute("data-tl-copy")),
            );
            expect(copiedValues).toContain(longCorrelation);
            break;
          }
        }
      }
      if (story.routeKey.startsWith("screens/retention/")) {
        const retentionPreview = page.locator(".threadline-ui[data-tl-theme]:visible").first();
        switch (story.routeKey) {
          case "screens/retention/ordinary":
            await expect(retentionPreview).toContainText("Estimated AuditChange candidates");
            await expect(retentionPreview).toContainText("Completed");
            break;
          case "screens/retention/empty":
            await expect(retentionPreview.getByRole("heading", { name: "No retention runs", exact: true })).toBeVisible();
            break;
          case "screens/retention/loading":
            await expect(retentionPreview.getByRole("status")).toContainText("Previewing retention estimates");
            break;
          case "screens/retention/error":
            await expect(retentionPreview.getByRole("alert")).toContainText("Retention history could not be loaded");
            break;
          case "screens/retention/denied":
            await expect(retentionPreview).toContainText("You do not have access to this audit data");
            break;
          case "screens/retention/partial":
            await expect(retentionPreview).toContainText("Not started");
            await expect(retentionPreview).toContainText("No completed run yet");
            break;
          case "screens/retention/zero":
            await expect(retentionPreview.getByRole("heading", { name: "No retention runs", exact: true })).toBeVisible();
            await expect(retentionPreview).toContainText("Estimated AuditChange candidates");
            break;
          case "screens/retention/many":
            await expect(retentionPreview).toContainText("18356");
            await expect(retentionPreview).toContainText("Failed");
            await expect(retentionPreview).toContainText("1 run has no deletion count");
            break;
          case "screens/retention/long_text": {
            const longId = `chg_00000000-0000-4000-8000-182182182182/correlation/${"threadline-".repeat(8)}`;
            await expect(retentionPreview).toContainText("9999999999");
            await expect(retentionPreview).toContainText(longId);
            break;
          }
        }
      }
    }
  } else {
    expect(storySource).toContain("Storybook documentation only.");
    await inspectPageStoryDocumentation(page, story.path as keyof typeof pageStoryDocumentation);
    await expect(page.locator("#psb-doc-next").first()).toBeVisible();
    await expect(page.locator(".threadline-ui[data-tl-theme]")).toHaveCount(0);
  }
  if (expectedContent) {
    await expect(page.locator(".threadline-ui[data-tl-theme]:visible").first()).toContainText(expectedContent);
  }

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
      if (story.routeKey === "groups/modal_destructive") {
        // The already-visible modal covers Storybook chrome. Set shell mode
        // on the native index, then reach the static story through its link.
        await page.setViewportSize({ width: 1280, height: 900 });
        await page.goto(storybookIndexPath);
        const routeLink = page.locator(`a[href="${story.path}"]`).first();
        if (!(await routeLink.isVisible())) {
          const groupFolder = page.locator("#psb-sidebar nav").getByText("Groups", { exact: true });
          await expect(groupFolder, "Groups must be discoverable in the native Storybook sidebar").toBeVisible();
          await groupFolder.click();
        }
        await setStorybookColorMode(page, shellMode);
        await expect(routeLink, `${story.path} must be a native Storybook link`).toBeVisible();
        await routeLink.focus();
        await expect(routeLink, "native Storybook links must be keyboard reachable").toBeFocused();
        await routeLink.press("Enter");
        await page.waitForURL((url) => url.pathname === story.path);
        await expect(page.locator(".threadline-ui[data-tl-theme]:visible").first().getByRole("dialog")).toBeVisible();
        await page.setViewportSize({ width, height: 900 });
      } else {
        await page.setViewportSize({ width, height: 900 });
        await setStorybookColorMode(page, shellMode);
      }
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

      const screenshot = await retainEvidence(
        testInfo,
        `phase261-${caseKey}-${width}-${shellMode}.png`,
        await page.screenshot({ animations: "disabled", fullPage: true }),
        "image/png",
        target,
      );
      screenshots.push({ viewport: width, shellMode, path: screenshot });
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
    "Open Audit Transaction",
  );
});

for (const story of phase261CatalogStories) {
  test(`Phase261 catalog ${story.routeKey}`, async ({ page }, testInfo) => {
    await exercisePhase261CatalogRoute(page, testInfo, story);
  });
}

for (const story of phase260FocusedStories) {
  test(`Phase260 focused component ${story.name} (${story.routeKey})`, async ({ page }, testInfo) => {
    const evidenceTarget = evidenceTargetForStory(testInfo, story.path);
    const route = `${story.path}`;
    await page.setViewportSize({ width: 1280, height: 900 });
    const finishResourceCapture = beginResourceCapture(page);
    await page.goto(route);
    const resources = await finishResourceCapture();
    const servingIdentity = collectServingIdentity(page, story.path, resources);
    assertServingIdentity(servingIdentity);
    await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);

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
        const observation = await inspectPhase260Viewport(page, story, width);
        const screenshot = await retainEvidence(
          testInfo,
          `${story.routeKey}-${width}-${shellMode}.png`,
          await page.screenshot({ animations: "disabled", fullPage: true }),
          "image/png",
          evidenceTarget,
        );
        screenshots.push({ viewport: width, shellMode, path: screenshot });
        observations.push({ shellMode, ...observation });
      }
    }

    if (story.routeKey === "components/overlays/toast") {
      const toast = page.locator("#toast-story-single-info");
      await toast.getByRole("button", { name: "Close", exact: true }).click();
      await expect(toast, "the production close control dismisses only its local preview toast").toBeHidden();
    }

    const receipt = {
      phase: 260,
      captureState: evidenceTarget.state,
      captureId: evidenceTarget.runId,
      route: story.path,
      productionFunction: story.productionFunction,
      fixtureProvenance: story.fixture,
      fixtureDetails: story.fixtureDetails,
      authoredProductTheme: "dark",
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

test("Phase260 focused foundation page (foundations/index)", async ({ page }, testInfo) => {
  const storyPath = "/dev/storybook/foundations/index";
  const evidenceTarget = evidenceTargetForStory(testInfo, storyPath);
  await page.setViewportSize({ width: 1280, height: 900 });
  const finishResourceCapture = beginResourceCapture(page);
  await page.goto(storyPath);
  const resources = await finishResourceCapture();
  const servingIdentity = collectServingIdentity(page, storyPath, resources);
  assertServingIdentity(servingIdentity);

  if (evidenceTarget.phase === "260") {
    expect(evidenceTarget.state).toBe("after");
    expect(servingIdentity.candidate.dirtyPaths, "Phase260 captures must identify a committed clean source revision").toEqual([]);
    expect(servingIdentity.candidate.sourceDigests["examples/threadline_phoenix/storybook/foundations/index.story.exs"]).toMatch(/^[a-f0-9]{64}$/);
    expect(servingIdentity.candidate.sourceDigests["examples/threadline_phoenix/storybook/components/display/code_block.story.exs"]).toMatch(/^[a-f0-9]{64}$/);
  }

  const identityArtifact = await retainEvidence(
    testInfo,
    "foundation-page-serving-identity.json",
    `${JSON.stringify(servingIdentity, null, 2)}\n`,
    "application/json",
    evidenceTarget,
  );
  const documentation = await inspectPageStoryDocumentation(page, storyPath);
  const docBody = page.locator("#psb-doc-next").first();
  for (const href of [
    "/dev/storybook/components/display/badge",
    "/dev/storybook/components/display/alert",
    "/dev/storybook/components/display/ref",
    "/dev/storybook/components/display/kv",
    "/dev/storybook/components/display/code_block",
  ]) {
    const link = docBody.locator(`a[href="${href}"]`);
    await expect(link, `foundation guidance links directly to ${href}`).toHaveCount(1);
    expect(await link.evaluate((element) => element.closest(".threadline-ui") === null)).toBe(true);
  }

  const foundationProof = await collectFoundationProof(page, storyPath, resources);
  assertFoundationProof(foundationProof);
  const foundationProofArtifact = await retainEvidence(
    testInfo,
    "foundation-page-render-and-brand.json",
    `${JSON.stringify(foundationProof, null, 2)}\n`,
    "application/json",
    evidenceTarget,
  );
  const screenshots = [];
  const observations = [];

  for (const width of [320, 375, 1280]) {
    for (const shellMode of ["light", "dark"] as const) {
      await page.setViewportSize({ width, height: 900 });
      await setStorybookColorMode(page, shellMode);
      const darkPreview = page.locator('.threadline-ui[data-tl-theme="dark"]');
      const lightPreview = page.locator('.threadline-ui[data-tl-theme="light"]');
      await expect(darkPreview).toHaveCount(1);
      await expect(lightPreview).toHaveCount(1);
      await expect(darkPreview.locator(".tl-page__title")).toHaveText("Follow what happened");
      await expect(darkPreview.getByTestId("foundation-body-sample")).toHaveText(
        "A support operator reopened ticket:4521 after reviewing the history.",
      );
      await expect(darkPreview.getByText("Recorded", { exact: true })).toBeVisible();
      await expect(darkPreview.locator(".tl-code code")).toHaveText(
        "Threadline.OperatorSurface.UI.Display.badge/1",
      );
      await expect(lightPreview.getByRole("alert")).toContainText(
        "Audit history is available for this workspace.",
      );
      await expectNoHorizontalOverflow(page);
      const screenshot = await retainEvidence(
        testInfo,
        `foundation-page-${width}-${shellMode}.png`,
        await page.screenshot({ animations: "disabled", fullPage: true }),
        "image/png",
        evidenceTarget,
      );
      screenshots.push({ viewport: width, shellMode, path: screenshot });
      observations.push({
        viewport: width,
        shellMode,
        productThemes: ["dark", "light"],
        noHorizontalOverflow: true,
      });
    }
  }

  const receipt = {
    phase: 260,
    captureState: evidenceTarget.state,
    captureId: evidenceTarget.runId,
    route: storyPath,
    productionSamples: [
      "Threadline.OperatorSurface.UI.Page.page_header/1",
      "Threadline.OperatorSurface.UI.Display.badge/1",
      "Threadline.OperatorSurface.UI.Display.alert/1",
      "Threadline.OperatorSurface.UI.Display.kv/1",
      "Threadline.OperatorSurface.UI.Display.code_block/1",
    ],
    fixtureProvenance: "ThreadlinePhoenixWeb.Storybook.Fixtures",
    nativeDocumentation: documentation,
    foundationProof: foundationProofArtifact,
    servingAppIdentity: servingIdentity,
    observations,
    screenshots,
    comparisonLimits: [
      "This is an after capture for the focused Foundations page; no matched before image is claimed.",
      "PhoenixStorybook shell mode is recorded separately from the two authored Threadline theme previews.",
      "Managed browser chrome zoom is not observable; device scale, visualViewport scale, and CSS zoom are recorded.",
      "The page documents product styling and fixture examples; it does not read active host settings.",
    ],
  };
  const receiptArtifact = await retainEvidence(
    testInfo,
    "foundation-page-responsive-samples.json",
    `${JSON.stringify(receipt, null, 2)}\n`,
    "application/json",
    evidenceTarget,
  );
  expect(receiptArtifact.startsWith(`${evidenceTarget.artifactPrefix}/${evidenceTarget.runId}-`)).toBe(true);
  await expect(docBody).toContainText("UI.Display.full_value/1");
  console.info(`[phase-260 focused foundations] identity=${identityArtifact} proof=${foundationProofArtifact} receipt=${receiptArtifact}`);
});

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
  const docBody = page.locator("#psb-doc-next").first();
  const ownerLinks = docBody.locator('a[href^="/dev/storybook/components/"]');
  await expect(ownerLinks).toHaveCount(21);
  const hrefs = await ownerLinks.evaluateAll((links) => links.map((link) => (link as HTMLAnchorElement).getAttribute("href")));
  expect(new Set(hrefs).size, "component guide links must be unique").toBe(21);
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

test("Phase260 focused component guide (states/data_state)", async ({ page }, testInfo) => {
  const storyPath = "/dev/storybook/states/data_state";
  const captureTarget = phase260EvidenceTarget();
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
      servingIdentity.candidate.sourceDigests["examples/threadline_phoenix/storybook/states/data_state.story.exs"],
    ).toMatch(/^[a-f0-9]{64}$/);
  }

  const identityArtifact = await retainEvidence(
    testInfo,
    "semantic-state-guide-serving-identity.json",
    `${JSON.stringify(servingIdentity, null, 2)}\n`,
    "application/json",
    evidenceTarget,
  );
  const documentation = await inspectPageStoryDocumentation(page, storyPath);
  const guide = page.locator("main");
  const ownerLinks = await guide.locator('a[href^="/dev/storybook/"]').evaluateAll((links) =>
    links.map((link) => (link as HTMLAnchorElement).getAttribute("href")),
  );
  expect(ownerLinks).toEqual([
    "/dev/storybook/states/loading",
    "/dev/storybook/states/no_data",
    "/dev/storybook/states/permission",
    "/dev/storybook/states/unavailable",
    "/dev/storybook/states/redacted",
    "/dev/storybook/states/pruned",
    "/dev/storybook/states/fallback",
    "/dev/storybook/components/data/empty_state",
    "/dev/storybook/components/data/error_state",
    "/dev/storybook/components/data/stale_banner",
    "/dev/storybook/components/display/kv",
    "/dev/storybook/components/page/pager",
    "/dev/storybook/components/data/data_table",
  ]);
  await expect(page.locator(".threadline-ui"), "the guide is Storybook documentation, not product UI").toHaveCount(0);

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
      expect(layout.horizontalOverflow, `the state guide stays contained at ${width}px`).toBe(0);
      const screenshotPath = await retainEvidence(
        testInfo,
        `semantic-state-guide-${width}-${shellMode}.png`,
        await page.screenshot({ animations: "disabled", fullPage: true }),
        "image/png",
        evidenceTarget,
      );
      viewports.push({ width, shellMode, ...layout, screenshotPath });
    }
  }

  const receiptArtifact = await retainEvidence(
    testInfo,
    "semantic-state-guide-responsive-links.json",
    `${JSON.stringify({ route: storyPath, documentation, ownerLinks, viewports }, null, 2)}\n`,
    "application/json",
    evidenceTarget,
  );
  console.info(`[phase-260 state guide] identity=${identityArtifact} receipt=${receiptArtifact}`);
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
  const docBody = page.locator("#psb-doc-next").first();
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
  const docBody = page.locator("#psb-doc-next").first();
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

        if (isDocumentationOnlyStory(story.path)) {
          await expectNativeStorybookDocumentation(page, story.marker);
        } else {
          const preview = page.locator('[data-threadline-storybook-preview="true"]').first();
          await preview.waitFor({ state: "visible" });
          await expect(preview).toHaveAttribute("data-tl-theme", /^(dark|light|system)$/);
          await expect(preview).toContainText(story.marker);
        }
        let contentArtifact: string;
        if (isDocumentationOnlyStory(story.path)) {
          const documentationEvidence = {
            route: story.path,
            purpose: story.marker,
            text: await page.locator("#psb-doc-next").innerText(),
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

        let foundationProofArtifact: string | null = null;
        if (story.path === "/dev/storybook/foundations/index") {
          const foundationProof = await collectFoundationProof(page, story.path, resources);
          foundationProofArtifact = await retainEvidence(
            testInfo,
            "foundation-render-and-brand.json",
            `${JSON.stringify(foundationProof, null, 2)}\n`,
            "application/json",
            evidenceTarget,
          );
          expect(
            foundationProofArtifact.startsWith(`${evidenceTarget.artifactPrefix}/${evidenceTarget.runId}-`),
            "Foundation proof uses the selected capture destination and ID",
          ).toBe(true);
          assertFoundationProof(foundationProof);
        }

        const layout = await collectReportedStoryLayout(page, story, testInfo, evidenceTarget);
        const scenario = await collectReportedStoryScenario(page, story, testInfo, evidenceTarget);
        console.info(
          `[phase-257 rendered] route=${story.path} identity=${identityArtifact} content=${contentArtifact} layout=${layout.receiptArtifact} scenario=${scenario.artifact} foundation=${foundationProofArtifact ?? "not-applicable"}`,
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
    const storyPath = "/dev/storybook/screens/transactions/acme_4521_excerpt";
    const preview = page.locator('[data-threadline-storybook-preview="true"]');
    const responsiveContentSelectors = [
      ".tl-page__title",
      ".tl-detail-header__title",
      ".tl-detail-header__meta .tl-kv__row",
      ".tl-change__op",
      ".tl-change__table",
      ".tl-kv__key",
      ".tl-diff__axis-label",
      ".tl-value",
      ".tl-secondary-ref",
    ];

    await page.setViewportSize({ width: 320, height: 900 });
    await page.goto(storyPath);
    await expect(preview).toBeVisible();
    await expect(preview.locator(".tl-page__title")).toHaveText("Acme #4521 Support investigation");
    await expect(preview.locator(".tl-page__lede")).toHaveCount(0);
    await expect(preview.getByRole("heading", { name: "Audit Transaction", exact: true })).toHaveText("Audit Transaction");
    const metadata = preview.locator(".tl-detail-header__meta .tl-kv__row");
    await expect(metadata).toHaveCount(4);
    for (const [label, value] of [
      ["Ticket", "Acme #4521"],
      ["Audit Action", "ticket_replied_and_closed"],
      ["Actor", "closer@acme.example.com"],
      ["Correlation", "walk-acme-4521-close"],
    ] as const) {
      const term = metadata.locator("dt").filter({ hasText: new RegExp(`^${label}$`) });
      await expect(term).toHaveCount(1);
      const row = term.locator("xpath=..");
      await expect(row).toHaveCount(1);
      await expect(row.locator("dt")).toHaveText(label);
      await expect(row.locator("dd")).toContainText(value);
    }
    const replyChange = preview.locator(".tl-change").filter({ hasText: "ticket_replies" });
    const ticketChange = preview.locator(".tl-change").filter({ hasText: "tickets" });
    await expect(preview.locator(".tl-change")).toHaveCount(2);
    await expect(replyChange.locator(".tl-change__op")).toHaveText("INSERT");
    await expect(ticketChange.locator(".tl-change__op")).toHaveText("UPDATE");
    for (const field of ["body", "internal_note_body"]) {
      const key = replyChange.locator(".tl-kv__row dt").filter({ hasText: new RegExp(`^${field}$`) });
      const row = key.locator("xpath=..");
      await expect(row).toHaveCount(1);
      await expect(row).toContainText("Before");
      await expect(row).toContainText("After");
    }
    await expect(replyChange).toContainText("Thanks — we're closing this out.");
    await expect(replyChange).toContainText("[REDACTED]");
    const statusKey = ticketChange.locator(".tl-kv__row dt").filter({ hasText: /^status$/ });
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
        const container = root.querySelector<HTMLElement>(
          ':scope > [data-threadline-preview-container="true"]',
        );
        const rootRect = root.getBoundingClientRect();
        const rootStyle = getComputedStyle(root);
        const borderLeft = Number.parseFloat(rootStyle.borderLeftWidth) || 0;
        const borderRight = Number.parseFloat(rootStyle.borderRightWidth) || 0;
        const paddingLeft = Number.parseFloat(rootStyle.paddingLeft) || 0;
        const paddingRight = Number.parseFloat(rootStyle.paddingRight) || 0;
        const contentLeft = rootRect.left + borderLeft + paddingLeft;
        const contentRight = rootRect.right - borderRight - paddingRight;
        const contentWidth = root.clientWidth - paddingLeft - paddingRight;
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
          route: "/dev/storybook/screens/transactions/acme_4521_excerpt",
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
