import assert from "node:assert/strict";
import { existsSync, readFileSync, readdirSync } from "node:fs";
import { relative, resolve } from "node:path";
import test from "node:test";
import { execFileSync } from "node:child_process";

const root = resolve(import.meta.dirname, "../../../..");
const fixturePath = resolve(root, "test/fixtures/operator_surface/route-inventory.json");
const coverageVerdictCssPath = resolve(root, "lib/threadline/operator_surface/style/08_overlays_motion.css");
const semanticInventoryPath = resolve(root, "examples/threadline_phoenix/e2e/support/operator-journey-inventory.json");
const semanticInventory = JSON.parse(readFileSync(semanticInventoryPath, "utf8"));
const storybookResource = semanticInventory.resourceDispositions.find((resource: { id?: string }) => resource.id === "resource.storybook");
if (!storybookResource) throw new Error("Missing canonical resource.storybook source relationships");
const storybookSourceRefs: Array<{ id: string; path: string; locator: string }> = storybookResource.sourceRefs;
const storybookSourceRef = (id: string) => {
  const reference = storybookSourceRefs.find((candidate) => candidate.id === id);
  if (!reference) throw new Error(`Missing canonical Storybook source reference ${id}`);
  return reference;
};
const storybookSourcePaths = [...new Set(storybookSourceRefs.map((reference) => reference.path))];
function authoredStoryPaths(directory: string): string[] {
  return readdirSync(directory, { withFileTypes: true }).flatMap((entry) => {
    const path = resolve(directory, entry.name);
    if (entry.isDirectory()) return authoredStoryPaths(path);
    return entry.isFile() && entry.name.endsWith(".story.exs") ? [relative(root, path).replaceAll("\\", "/")] : [];
  }).sort();
}
const requiredExportStoryPaths = [
  "examples/threadline_phoenix/storybook/sections/export_job_history.story.exs",
  "examples/threadline_phoenix/storybook/sections/exports/scoped_unavailable.story.exs",
  "examples/threadline_phoenix/storybook/user_flows/operator_export_status.story.exs",
] as const;
const requiredEvidenceStoryPaths = [
  "examples/threadline_phoenix/storybook/screens/evidence/ordinary.story.exs",
  "examples/threadline_phoenix/storybook/screens/evidence/no_match.story.exs",
  "examples/threadline_phoenix/storybook/screens/evidence/read_failure.story.exs",
  "examples/threadline_phoenix/storybook/screens/evidence/capability_disabled.story.exs",
  "examples/threadline_phoenix/storybook/screens/evidence/history.story.exs",
  "examples/threadline_phoenix/storybook/screens/evidence/invalid_selection.story.exs",
  "examples/threadline_phoenix/storybook/screens/evidence/long_reference.story.exs",
  "examples/threadline_phoenix/storybook/sections/saved_evidence.story.exs",
  "examples/threadline_phoenix/storybook/user_flows/audit_cleanup/evidence_first_review.story.exs",
  "examples/threadline_phoenix/storybook/user_flows/audit_cleanup/evidence_repeat_review.story.exs",
] as const;
type StoryCatalogInventory = {
  surfaces?: Array<{
    routeId?: string;
    jobId?: string;
    sourceRefs?: SemanticReference[];
    proofRefs?: SemanticReference[];
    uiCoverage?: Record<string, SemanticCoverage>;
  }>;
  resourceDispositions?: Array<{ id?: string; sourceRefs?: SemanticReference[]; proofRefs?: SemanticReference[] }>;
  scenarios?: Array<{
    id?: string;
    selection?: { routeIds?: string[] };
    fixtureRefs?: SemanticReference[];
    sourceRefs?: SemanticReference[];
  }>;
  storybook?: Array<{ id?: string; path?: string; locator?: string; limitation?: string }>;
};
function exportStoryCatalogErrors(
  authoredPaths: readonly string[],
  inventory: StoryCatalogInventory,
): string[] {
  const errors: string[] = [];
  const route = inventory.surfaces?.find((surface) => surface.routeId === "route.exports");
  const catalog = inventory.resourceDispositions?.find((resource) => resource.id === "resource.storybook");

  for (const path of requiredExportStoryPaths) {
    if (!authoredPaths.includes(path)) errors.push(`missing required Export story ${path}`);
    if (!route?.sourceRefs?.some((reference) => reference.path === path)) {
      errors.push(`route.exports is missing Export story reference ${path}`);
    }
    if (!catalog?.sourceRefs?.some((reference) => reference.path === path)) {
      errors.push(`resource.storybook is missing Export story reference ${path}`);
    }
  }

  return errors;
}
function evidenceStoryCatalogErrors(
  authoredPaths: readonly string[],
  inventory: StoryCatalogInventory,
): string[] {
  const errors: string[] = [];
  const route = inventory.surfaces?.find((surface) => surface.routeId === "route.evidence");
  const catalog = inventory.resourceDispositions?.find((resource) => resource.id === "resource.storybook");
  const scenario = inventory.scenarios?.find((candidate) => candidate.id === "scenario.offboarded-co-retention-boundary");

  for (const path of requiredEvidenceStoryPaths) {
    if (!authoredPaths.includes(path)) errors.push(`missing required Evidence story ${path}`);
    if (!route?.sourceRefs?.some((reference) => reference.path === path)) {
      errors.push(`route.evidence is missing Evidence story reference ${path}`);
    }
    if (!catalog?.sourceRefs?.some((reference) => reference.path === path)) {
      errors.push(`resource.storybook is missing Evidence story reference ${path}`);
    }
  }

  if (route?.jobId !== "job.operator-evidence-review") errors.push("route.evidence is not linked to the Evidence review job");
  if (!scenario?.selection?.routeIds?.includes("route.evidence")) {
    errors.push("Offboarded Co retention scenario is missing the Evidence review route");
  }
  if (!scenario?.fixtureRefs?.some((reference) =>
    reference.path === "examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/evidence_fixtures.ex" &&
    reference.locator === "def ordinary do")) {
    errors.push("Offboarded Co retention scenario is missing the Evidence Storybook fixture reference");
  }

  const loading = route?.uiCoverage?.loading;
  if (loading?.disposition !== "not_applicable" || !loading.reason?.includes("synchronously in handle_params/3")) {
    errors.push("Evidence loading coverage must explain that the route reads synchronously in handle_params/3");
  }

  if (!route?.proofRefs?.some((reference) => reference.path === "examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts")) {
    errors.push("route.evidence is missing its mounted route-state proof owner");
  }
  if (!route?.proofRefs?.some((reference) =>
    reference.id === "proof-evidence-keyboard-320" &&
    reference.path === "examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts" &&
    reference.locator === "test(\"Evidence review stays keyboard-operable at 320 CSS pixels in both themes\"")) {
    errors.push("route.evidence is missing its exact keyboard/theme/320px browser proof locator");
  }
  if (!catalog?.sourceRefs?.some((reference) =>
    reference.id === "catalog-evidence-source-contract-owner" &&
    reference.path === "examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts" &&
    reference.locator === "Evidence flows and screens have canonical source ownership")) {
    errors.push("resource.storybook is missing its Evidence source-contract proof owner");
  }

  return errors;
}
const coverageStorySourcePath = resolve(root, storybookSourceRef("operations-coverage-readiness").path);
const coverageLiveComponentsPath = resolve(root, "lib/threadline/operator_surface/live/coverage_live/components.ex");
const coverageVerdictCss = readFileSync(coverageVerdictCssPath, "utf8");
const coverageStorySource = readFileSync(coverageStorySourcePath, "utf8");
const coverageLiveComponents = readFileSync(coverageLiveComponentsPath, "utf8");
const router = readFileSync(resolve(root, "lib/threadline/operator_surface/router.ex"), "utf8");
const routerPaths = [...router.matchAll(/live\("([^"]+)"/g)].map((m) => m[1]).sort();
const activeRequirementsPath = ".planning/REQUIREMENTS.md";
const archivedV148RequirementsPath = ".planning/milestones/v1.48-REQUIREMENTS.md";
const adm06RequirementLocator = "**ADM-06**: Ordinary fictional help-desk scenarios have internally consistent organizations, actors, records, actions, transactions, chronology and return paths while retaining stable private fixture identities.";
function selectV148RequirementsSourcePath(): string {
  if (existsSync(resolve(root, archivedV148RequirementsPath))) return archivedV148RequirementsPath;
  if (existsSync(resolve(root, activeRequirementsPath))) return activeRequirementsPath;
  throw new Error(`Missing v1.48 requirements source; expected ${archivedV148RequirementsPath} or ${activeRequirementsPath}`);
}

const v148RequirementsSourcePath = selectV148RequirementsSourcePath();
const semanticSourcePaths = [
  "lib/threadline/operator_surface/router.ex",
  "examples/threadline_phoenix/lib/threadline_phoenix_web/router.ex",
  "lib/threadline/operator_surface/live/start_live.ex",
  "lib/threadline/operator_surface/live/timeline_live.ex",
  "lib/threadline/operator_surface/live/transaction_live.ex",
  "lib/threadline/operator_surface/live/row_history_live.ex",
  "lib/threadline/operator_surface/live/row_history_component.ex",
  "lib/threadline/operator_surface/live/actor_live.ex",
  "lib/threadline/operator_surface/live/coverage_live.ex",
  "lib/threadline/operator_surface/live/coverage_live/components.ex",
  "lib/threadline/operator_surface/live/evidence_live.ex",
  "lib/threadline/operator_surface/live/export_status_live.ex",
  "lib/threadline/operator_surface/unsupported.ex",
  "lib/threadline/operator_surface/components/unsupported_view.ex",
  "lib/threadline/operator_surface/live/policy_redaction_live.ex",
  "lib/threadline/operator_surface/live/retention_history_live.ex",
  "lib/threadline/operator_surface/live/retention_history_live/components.ex",
  "lib/threadline/operator_surface/live/export_status_live/components.ex",
  ...storybookSourcePaths,
  "lib/threadline/operator_surface/controllers/theme_controller.ex",
  "lib/threadline/operator_surface/controllers/export_controller.ex",
  "lib/threadline/operator_surface/fonts.ex",
  "lib/threadline/operator_surface/components/logo.ex",
  "lib/threadline/operator_surface/components/surface_header.ex",
  "examples/threadline_phoenix/e2e/tests/operator-timeline-investigation-flow.spec.ts",
  "examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts",
  "examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts",
  "examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts",
  "examples/threadline_phoenix/e2e/tests/operator-transaction-evidence.spec.ts",
  "examples/threadline_phoenix/e2e/tests/operator-coverage-readiness.spec.ts",
  "examples/threadline_phoenix/e2e/tests/operator-phase-135-uat.spec.ts",
  "examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts",
  "examples/threadline_phoenix/e2e/tests/operator-features.spec.ts",
  "examples/threadline_phoenix/e2e/tests/operator-page-capture.spec.ts",
  "examples/threadline_phoenix/e2e/tests/operator-shell-home.spec.ts",
  "lib/threadline/operator_surface/live/timeline_live/record_lookup.ex",
  "test/fixtures/operator_surface/route-inventory.json",
  "examples/threadline_phoenix/test/threadline_phoenix_web/operator_surface_test.exs",
  "test/threadline/operator_surface/controllers/export_controller_test.exs",
  "test/threadline/operator_surface/live/export_status_live_test.exs",
  "test/threadline/operator_surface/transaction_live_test.exs",
  "test/threadline/operator_surface/live/row_history_live_test.exs",
  "test/threadline/operator_surface/row_history_component_test.exs",
  "brand/BRAND.md",
  "brand/brand.json",
  "brand/assets/README.md",
  "examples/threadline_phoenix/mix.exs",
  "examples/threadline_phoenix/config/dev.exs",
  "examples/threadline_phoenix/lib/threadline_phoenix_web/controllers/page_controller.ex",
  "examples/threadline_phoenix/lib/threadline_phoenix_web/controllers/help_desk_dev_controller.ex",
  "examples/threadline_phoenix/lib/threadline_phoenix/help_desk.ex",
  "examples/threadline_phoenix/lib/threadline_phoenix/demo/manifest.ex",
  "examples/threadline_phoenix/lib/threadline_phoenix/demo/seed/anchors.ex",
  "examples/threadline_phoenix/test/threadline_phoenix/demo_contract_test.exs",
  "examples/threadline_phoenix/lib/threadline_phoenix/demo/seed/retention_tail.ex",
  "examples/threadline_phoenix/lib/threadline_phoenix/demo/seed/retention_runs.ex",
  "examples/threadline_phoenix/lib/threadline_phoenix/demo/seed/exports.ex",
  "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs",
  "examples/threadline_phoenix/test/threadline_phoenix_web/operator_surface_test.exs",
  "examples/threadline_phoenix/e2e/support/operator-journey-inventory.json",
  "lib/threadline/operator_surface/stress_fixtures.ex",
  "lib/threadline/operator_surface/presentation.ex",
  "lib/threadline/operator_surface/style/01_tokens.css",
  "lib/threadline/retention.ex",
  "test/threadline/brandbook_token_parity_test.exs",
  "test/threadline/operator_surface/presentation_test.exs",
  "test/threadline/operator_surface/surface_header_test.exs",
  v148RequirementsSourcePath,
  ".planning/research/v1.48-SUMMARY.md",
  "examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts",
];
const semanticSources: Record<string, string> = Object.fromEntries(
  semanticSourcePaths.map((path) => [path, readFileSync(resolve(root, path), "utf8")]),
);
const investigationRouteIds = [
  "route.home",
  "route.timeline",
  "route.transaction",
  "route.drawer",
  "route.row",
];
const scenarioStateCriteria = ["empty", "loading", "error", "populated", "partial", "overflow", "zero-one-many", "long-text"];
const criteriaForScenario = scenarioStateCriteria;

type SemanticReference = { id?: string; path?: string; locator?: string; kind?: string; owner?: string; limitation?: string };
function hasNonblankUniqueReferenceIds(references: readonly SemanticReference[]): boolean {
  const seen = new Set<string>();
  for (const { id } of references) {
    if (typeof id !== "string" || !id.trim() || seen.has(id)) return false;
    seen.add(id);
  }
  return true;
}

type SemanticCoverage = {
  disposition?: string;
  description?: string;
  reason?: string;
  sourceRefIds?: string[];
  proofRefIds?: string[];
};
type SemanticSurface = {
  id?: string;
  routeId?: string;
  routePattern?: string;
  http?: { method?: string; path?: string };
  surfaceType?: string;
  job?: string;
  jobId?: string;
  journeyOrder?: number;
  renderer?: { module?: string; path?: string; locator?: string; noPageRendererReason?: string };
  sourceRefs?: SemanticReference[];
  proofRefs?: SemanticReference[];
  access?: { authentication?: string; capability?: string; organizationScope?: string; supportDisposition?: string };
  actions?: string[];
  states?: string[];
  uiCoverage?: Record<string, SemanticCoverage>;
  journey?: {
    id?: string;
    routeIds?: string[];
    identity?: { ticket?: string; actor?: string; correlation?: string; record?: { table?: string; key?: string } };
    returnContext?: { transactionHistory?: string; directRowHistory?: string };
  };
};
type SemanticResource = {
  id?: string;
  kind?: string;
  disposition?: string;
  sourceRefs?: SemanticReference[];
  proofRefs?: SemanticReference[];
};
type ScenarioState = {
  status?: string;
  meaning?: string;
  reason?: string;
  sourceRefIds?: string[];
  proofRefIds?: string[];
};
type SemanticScenario = {
  id?: string;
  name?: string;
  class?: string;
  jobId?: string;
  selection?: { resetCommand?: string; correlation?: string; routeIds?: string[]; [key: string]: unknown };
  identity?: {
    organization?: { slug?: string };
    actor?: { email?: string };
    ticket?: { number?: number };
    correlation?: string;
    record?: { table?: string; key?: string };
    action?: string;
    [key: string]: unknown;
  };
  clocks?: { eventTime?: string; recordedTime?: string; [key: string]: unknown };
  duplicateLabelExamples?: Array<{ label?: string; identity?: string }>;
  ordinaryBaseline?: {
    scenarioId?: string;
    sourceRefId?: string;
    proofRefId?: string;
    selectionRole?: string;
    limitation?: string;
  };
  fixtureRefs?: SemanticReference[];
  sourceRefs?: SemanticReference[];
  proofRefs?: SemanticReference[];
  stateCriteria?: Record<string, ScenarioState>;
};
type BrandRole = {
  roleId?: string;
  consumer?: string;
  job?: string;
  currentStatus?: string;
  laterOwner?: string;
  sourceRefs?: SemanticReference[];
  proofRefs?: SemanticReference[];
  assetPaths?: string[];
  consumerRefs?: string[];
  jobIds?: string[];
  proofGap?: string;
  u3Criteria?: Record<string, ScenarioState>;
};
type BrandContract = {
  id?: string;
  topic?: string;
  consumerJobs?: string[];
  laterOwners?: string[];
  sourceRefs?: SemanticReference[];
  proofRefs?: SemanticReference[];
};
type BrandAssetFamily = {
  id?: string;
  paths?: string[];
  sourceRefs?: SemanticReference[];
};
type CarryDisposition = {
  id?: string;
  status?: string;
  disposition?: string;
  laterOwners?: string[];
  sourceRefs?: SemanticReference[];
  proofRefs?: SemanticReference[];
  proofGap?: string;
};
type SemanticInventory = {
  surfaces?: SemanticSurface[];
  resourceDispositions?: SemanticResource[];
  scenarios?: SemanticScenario[];
  brandReferences?: { contracts?: BrandContract[]; assetFamilies?: BrandAssetFamily[]; roles?: BrandRole[] };
  carryDispositions?: CarryDisposition[];
};
const uiCriteria = ["empty", "loading", "error", "populated", "partial", "overflow", "zero-one-many", "long-text"];
const routeSpecificUiCriteria: Record<string, string[]> = {
  "route.exports": ["scoped-unavailable"],
};
const expectedSupportDisposition: Record<string, string> = {
  "route.home": "read_only_scoped",
  "route.timeline": "read_only_scoped",
  "route.transaction": "read_only_scoped",
  "route.drawer": "read_only_scoped",
  "route.row": "read_only_scoped",
  "route.actor": "read_only_scoped",
  "route.coverage": "unavailable",
  "route.evidence": "unavailable",
  "route.exports": "unavailable",
  "route.redaction": "unavailable",
  "route.retention": "unavailable",
  "seam.theme": "host_policy",
  "seam.exports.changes-csv": "admin_only",
  "seam.exports.changes-json": "admin_only",
  "seam.exports.changes-ndjson": "admin_only",
  "seam.exports.download-job_id": "admin_only",
};
type RouteCoverageRule = {
  disposition: "mapped" | "not_applicable";
  sourceRefIds: string[];
  proofRefIds?: string[];
  sourceOwners?: Array<{ id: string; path: string; locator: string }>;
  proofOwners?: Array<{ id: string; path: string; locator: string }>;
  descriptionIncludes?: string;
  reasonIncludes?: string;
};
const routeSpecificCoverage: Record<string, Record<string, RouteCoverageRule>> = {
  "route.transaction": {
    empty: { disposition: "mapped", sourceRefIds: ["source-txn-state-empty"], proofRefIds: ["proof-txn-state-empty"], descriptionIncludes: "no row-level changes captured" },
    loading: { disposition: "not_applicable", sourceRefIds: ["source-txn-mount"], sourceOwners: [{ id: "source-txn-mount", path: "lib/threadline/operator_surface/live/transaction_live.ex", locator: "def mount(%{\"id\" => id}, _session, socket) do" }], reasonIncludes: "read synchronously in mount/3" },
    error: { disposition: "mapped", sourceRefIds: ["source-txn-state-not-found", "source-txn-state-unavailable"], proofRefIds: ["proof-txn-state-not-found", "proof-txn-state-unavailable"], descriptionIncludes: "not-found and unavailable" },
    populated: { disposition: "mapped", sourceRefIds: ["source-txn-state-populated", "source-txn-state-identity"], proofRefIds: ["proof-txn-state-populated", "proof-txn-state-identity"], sourceOwners: [
      { id: "source-txn-state-populated", path: "test/threadline/operator_surface/transaction_live_test.exs", locator: "test \"labels the before and after sides of each field change\"" },
      { id: "source-txn-state-identity", path: "test/threadline/operator_surface/transaction_live_test.exs", locator: "test \"keeps transaction and linked action actors and recorded context distinct\"" },
    ], proofOwners: [
      { id: "proof-txn-state-populated", path: "test/threadline/operator_surface/transaction_live_test.exs", locator: "test \"labels the before and after sides of each field change\"" },
      { id: "proof-txn-state-identity", path: "test/threadline/operator_surface/transaction_live_test.exs", locator: "test \"keeps transaction and linked action actors and recorded context distinct\"" },
    ], descriptionIncludes: "actor/action header and captured field changes" },
    partial: { disposition: "not_applicable", sourceRefIds: ["source-txn-mount", "source-txn-not-found-branch", "source-txn-unavailable-branch", "source-txn-empty-branch", "source-txn-list-branch"], sourceOwners: [
      { id: "source-txn-mount", path: "lib/threadline/operator_surface/live/transaction_live.ex", locator: "def mount(%{\"id\" => id}, _session, socket) do" },
      { id: "source-txn-not-found-branch", path: "lib/threadline/operator_surface/live/transaction_live.ex", locator: "if @not_found do" },
      { id: "source-txn-unavailable-branch", path: "lib/threadline/operator_surface/live/transaction_live.ex", locator: "if @unavailable do" },
      { id: "source-txn-empty-branch", path: "lib/threadline/operator_surface/live/transaction_live.ex", locator: "if Enum.empty?(@bundle.changes) do" },
      { id: "source-txn-list-branch", path: "lib/threadline/operator_surface/live/transaction_live.ex", locator: "<.change_list\n                changes={@streams.changes}\n                all_changes={@bundle.changes}\n                count={length(@bundle.changes)}\n                base_path={@base_path}\n                timeline_context_query={@timeline_context_query}\n              />" },
    ], reasonIncludes: "no partial-result branch" },
    overflow: { disposition: "not_applicable", sourceRefIds: ["source-route-transaction-9", "source-route-transaction-12"], sourceOwners: [
      { id: "source-route-transaction-9", path: "lib/threadline/operator_surface/live/transaction_live.ex", locator: "handle_event(\"prev-page\", _, socket) do" },
      { id: "source-route-transaction-12", path: "lib/threadline/operator_surface/live/transaction_live.ex", locator: "handle_event(\"next-page\", _, socket) do" },
    ], reasonIncludes: "handlers return the socket unchanged" },
    "zero-one-many": { disposition: "not_applicable", sourceRefIds: ["source-txn-empty-branch", "source-txn-list-branch"], sourceOwners: [
      { id: "source-txn-empty-branch", path: "lib/threadline/operator_surface/live/transaction_live.ex", locator: "if Enum.empty?(@bundle.changes) do" },
      { id: "source-txn-list-branch", path: "lib/threadline/operator_surface/live/transaction_live.ex", locator: "<.change_list\n                changes={@streams.changes}\n                all_changes={@bundle.changes}\n                count={length(@bundle.changes)}\n                base_path={@base_path}\n                timeline_context_query={@timeline_context_query}\n              />" },
    ], reasonIncludes: "no one-versus-many count state" },
    "long-text": { disposition: "mapped", sourceRefIds: ["source-txn-state-long"], proofRefIds: ["proof-txn-state-long"], descriptionIncludes: "long diff values" },
  },
  "route.row": {
    empty: { disposition: "not_applicable", sourceRefIds: ["source-row-state-empty"], reasonIncludes: "no separate empty-history message" },
    loading: { disposition: "not_applicable", sourceRefIds: ["source-row-state-loading"], reasonIncludes: "loads history and snapshot synchronously" },
    error: { disposition: "mapped", sourceRefIds: ["source-row-state-error", "source-row-state-outage"], proofRefIds: ["proof-row-state-error", "proof-row-state-outage"], descriptionIncludes: "schema errors and read outages" },
    populated: { disposition: "mapped", sourceRefIds: ["source-row-state-populated", "source-row-sorted-snapshot", "source-row-state-sorted-snapshot"], proofRefIds: ["proof-row-state-populated", "proof-row-state-sorted-snapshot"], sourceOwners: [
      { id: "source-row-state-populated", path: "test/threadline/operator_surface/live/row_history_live_test.exs", locator: "test \"first-class row-history route renders its semantic shell without a transaction id\"" },
      { id: "source-row-sorted-snapshot", path: "lib/threadline/operator_surface/live/row_history_view.ex", locator: "defp snapshot_rows(snapshot) do" },
      { id: "source-row-state-sorted-snapshot", path: "test/threadline/operator_surface/row_history_component_test.exs", locator: "test \"renders sorted snapshot rows with shared semantic value tokens\"" },
    ], proofOwners: [
      { id: "proof-row-state-populated", path: "test/threadline/operator_surface/live/row_history_live_test.exs", locator: "test \"first-class row-history route renders its semantic shell without a transaction id\"" },
      { id: "proof-row-state-sorted-snapshot", path: "test/threadline/operator_surface/row_history_component_test.exs", locator: "test \"renders sorted snapshot rows with shared semantic value tokens\"" },
    ], descriptionIncludes: "component sorts them into key/value rows" },
    partial: { disposition: "mapped", sourceRefIds: ["source-row-state-before-horizon", "source-row-state-deleted"], proofRefIds: ["proof-row-state-before-horizon", "proof-row-state-deleted"], descriptionIncludes: "before-horizon and deleted snapshots" },
    overflow: { disposition: "mapped", sourceRefIds: ["source-row-state-overflow"], proofRefIds: ["proof-row-state-overflow"], descriptionIncludes: "all 250 change rows" },
    "zero-one-many": { disposition: "not_applicable", sourceRefIds: ["source-row-state-count"], reasonIncludes: "no count-specific 0/1/many state" },
    "long-text": { disposition: "not_applicable", sourceRefIds: ["source-row-state-long"], reasonIncludes: "no dedicated long-text proof" },
  },
  "route.drawer": {
    empty: { disposition: "not_applicable", sourceRefIds: ["source-drawer-state-empty"], reasonIncludes: "no separate empty-history message" },
    loading: { disposition: "not_applicable", sourceRefIds: ["source-drawer-state-loading"], reasonIncludes: "loads history and snapshot synchronously" },
    error: { disposition: "mapped", sourceRefIds: ["source-drawer-state-error", "source-drawer-state-parent-error"], proofRefIds: ["proof-drawer-state-error", "proof-drawer-state-parent-error"], descriptionIncludes: "child schema errors and parent failures" },
    populated: { disposition: "mapped", sourceRefIds: ["source-drawer-state-populated"], proofRefIds: ["proof-drawer-state-populated"], descriptionIncludes: "transaction-origin row history" },
    partial: { disposition: "mapped", sourceRefIds: ["source-drawer-state-before-horizon", "source-drawer-state-deleted"], proofRefIds: ["proof-drawer-state-before-horizon", "proof-drawer-state-deleted"], descriptionIncludes: "before-horizon and deleted snapshots" },
    overflow: { disposition: "mapped", sourceRefIds: ["source-drawer-state-overflow"], proofRefIds: ["proof-drawer-state-overflow"], descriptionIncludes: "all 250 change rows" },
    "zero-one-many": { disposition: "not_applicable", sourceRefIds: ["source-drawer-state-count"], reasonIncludes: "no count-specific 0/1/many state" },
    "long-text": { disposition: "not_applicable", sourceRefIds: ["source-drawer-state-long"], reasonIncludes: "no dedicated long-text proof" },
  },
};

function exactCssRule(source: string, selector: string): string | undefined {
  const escapedSelector = selector.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
  return source.match(new RegExp(`(?:^|\\n)\\s*${escapedSelector}\\s*\\{[^}]*\\}`))?.[0];
}

function coverageHeadingRoleErrors(verdictCss: string, verdictSource = coverageLiveComponents): string[] {
  const errors: string[] = [];
  if (!/<h2 class="tl-coverage-verdict__title">/.test(verdictSource)) {
    errors.push("Coverage verdict source must contain the shared title h2 class");
  }

  const verdictRule = exactCssRule(verdictCss, ".tl-coverage-verdict__title");
  const requiredDeclarations = [
    ["font-family", "font-family: var(--tl-font-heading);"],
    ["font-size", "font-size: var(--tl-font-size-title);"],
    ["font-weight", "font-weight: var(--tl-weight-strong);"],
    ["line-height", "line-height: var(--tl-line-heading);"],
    ["letter-spacing", "letter-spacing: -0.01em;"],
  ] as const;
  for (const [property, declaration] of requiredDeclarations) {
    if (!verdictRule?.includes(declaration)) {
      errors.push(`Coverage verdict title must set approved ${property}`);
    }
  }
  return errors;
}

function replaceCssRule(source: string, selector: string, declaration: string, replacement: string): string {
  const rule = exactCssRule(source, selector);
  assert.ok(rule, `Expected exact CSS rule for ${selector}`);
  assert.ok(rule.includes(declaration), `Expected ${selector} to contain ${declaration}`);
  return source.replace(rule, rule.replace(declaration, replacement));
}

function semanticInventoryErrors(
  inventory: SemanticInventory,
  fixture: { routes: Array<{ id: string; pattern: string }>; extraStates?: Array<{ id: string; routeId: string; state: string }>; items: Array<{ id: string; kind: string; label: string }> },
  sources: Record<string, string>,
) {
  const surfaces = inventory.surfaces;
  if (!Array.isArray(surfaces)) return ["semantic surfaces collection"];

  const errors: string[] = [];
  const adm06 = inventory.carryDispositions?.find((entry) => entry.id === "adm06.descriptorless-intent");
  const adm06Requirement = adm06?.sourceRefs?.find((reference) => reference.id === "carry-adm06-requirement");
  if (!adm06Requirement || adm06Requirement.locator !== adm06RequirementLocator ||
      ![activeRequirementsPath, archivedV148RequirementsPath].includes(adm06Requirement.path ?? "")) {
    errors.push("missing stable v1.48 ADM-06 requirement source reference");
  } else {
    // This is one known v1.48 document lifecycle: bind the inventory reference
    // to the actual source selected above, with its versioned archive preferred.
    adm06Requirement.path = v148RequirementsSourcePath;
  }
  const sourcesForInventory = sources;
  const structuralIds = [
    ...fixture.routes.map((route) => route.id),
    ...fixture.items.filter((item) => item.kind === "seam").map((item) => item.id),
  ];
  const expectedIds = new Set(structuralIds);
  if (expectedIds.size !== structuralIds.length) errors.push("duplicate structural declaration identity");
  const routePatterns = new Map(fixture.routes.map((route) => [route.id, route.pattern]));
  const seamLabels = new Map(fixture.items.filter((item) => item.kind === "seam").map((item) => [item.id, item.label]));
  const knownRouteIds = expectedIds;
  const routeIds = surfaces.map((surface) => surface.routeId ?? "");
  const mappedRouteIds = new Set(routeIds);
  const journeySurfaces = surfaces
    .filter((surface) => surface.jobId === "job.acme-4521-investigation")
    .sort((left, right) => (left.journeyOrder ?? -1) - (right.journeyOrder ?? -1));

  for (const routeId of investigationRouteIds) {
    if (!mappedRouteIds.has(routeId)) errors.push(`missing journey route ${routeId}`);
  }
  if (new Set(routeIds).size !== routeIds.length) errors.push("duplicate route identity");
  for (const routeId of expectedIds) {
    if (!mappedRouteIds.has(routeId)) errors.push(`missing structural identity ${routeId}`);
  }
  for (const routeId of mappedRouteIds) {
    if (!expectedIds.has(routeId)) errors.push(`unknown structural identity ${routeId}`);
  }

  for (const surface of surfaces) {
    if (!surface.id || surface.id !== surface.routeId || !knownRouteIds.has(surface.routeId ?? "")) {
      errors.push(`invalid structural route identity ${surface.routeId ?? "<missing>"}`);
    }
    if (!surface.job?.trim() || !surface.jobId?.trim()) errors.push(`missing job for ${surface.routeId ?? "<missing>"}`);
    if (!surface.surfaceType || !["liveview", "http"].includes(surface.surfaceType)) {
      errors.push(`missing surface type for ${surface.routeId ?? "<missing>"}`);
    }
    if (surface.surfaceType === "liveview" && surface.routePattern !== routePatterns.get(surface.routeId ?? "")) {
      errors.push(`route pattern mismatch for ${surface.routeId ?? "<missing>"}`);
    }
    if (surface.surfaceType === "http") {
      const label = seamLabels.get(surface.routeId ?? "");
      if (!surface.http?.method || !surface.http.path || `${surface.http.method} ${surface.http.path}` !== label) {
        errors.push(`HTTP declaration mismatch for ${surface.routeId ?? "<missing>"}`);
      }
    }
    if (!surface.actions?.length || !surface.states?.length) errors.push(`missing actions or states for ${surface.routeId ?? "<missing>"}`);
    if (surface.actions?.some((action) => !action.trim()) || surface.states?.some((state) => !state.trim())) {
      errors.push(`empty action or state for ${surface.routeId ?? "<missing>"}`);
    }

    const sourceRefs = surface.sourceRefs ?? [];
    const proofRefs = surface.proofRefs ?? [];
    const sourceIds = new Set(sourceRefs.map((ref) => ref.id ?? ""));
    const proofIds = new Set(proofRefs.map((ref) => ref.id ?? ""));
    if (!hasNonblankUniqueReferenceIds(sourceRefs)) {
      errors.push(`duplicate or missing source reference id for ${surface.routeId ?? "<missing>"}`);
    }
    if (!hasNonblankUniqueReferenceIds(proofRefs)) {
      errors.push(`duplicate or missing proof reference id for ${surface.routeId ?? "<missing>"}`);
    }
    if (!surface.renderer?.module || !surface.renderer.path || !surface.renderer.locator || !sourceRefs.length) {
      errors.push(`missing source ownership for ${surface.routeId ?? "<missing>"}`);
    }
    if (surface.surfaceType === "http" && !surface.renderer?.noPageRendererReason?.trim()) {
      errors.push(`missing no-page-renderer reason for ${surface.routeId ?? "<missing>"}`);
    }

    for (const ref of [surface.renderer ?? {}, ...sourceRefs]) {
      const source = ref.path ? sources[ref.path] : undefined;
      if (!source || !ref.locator || !source.includes(ref.locator)) {
        errors.push(`invalid source locator ${ref.path ?? "<missing>"}#${ref.locator ?? "<missing>"}`);
      }
    }

    if (!proofRefs.length) errors.push(`missing proof owner for ${surface.routeId ?? "<missing>"}`);
    for (const proof of proofRefs) {
      const source = proof.path ? sources[proof.path] : undefined;
      if (!source || !proof.locator || !source.includes(proof.locator)) {
        errors.push(`invalid proof locator ${proof.path ?? "<missing>"}#${proof.locator ?? "<missing>"}`);
      }
      if (!proof.kind?.toLowerCase().includes("owner") || !proof.owner?.trim() || !proof.limitation?.trim()) {
        errors.push(`incomplete proof ownership for ${surface.routeId ?? "<missing>"}`);
      }
    }

    for (const name of ["authentication", "capability", "organizationScope"] as const) {
      if (!surface.access?.[name]?.trim()) errors.push(`missing access.${name} for ${surface.routeId ?? "<missing>"}`);
    }
    if (surface.access?.supportDisposition !== expectedSupportDisposition[surface.routeId ?? ""]) {
      errors.push(`unexpected support disposition for ${surface.routeId ?? "<missing>"}`);
    }

    const coverage = surface.uiCoverage ?? {};
    if (uiCriteria.some((criterion) => !coverage[criterion])) {
      errors.push(`missing U1 state coverage for ${surface.routeId ?? "<missing>"}`);
    }
    const routeSpecificCriteria = routeSpecificUiCriteria[surface.routeId ?? ""] ?? [];
    if (routeSpecificCriteria.some((criterion) => !coverage[criterion])) {
      errors.push(`missing route-specific state coverage for ${surface.routeId ?? "<missing>"}`);
    }
    if (Object.keys(coverage).some((criterion) => !uiCriteria.includes(criterion) && !routeSpecificCriteria.includes(criterion))) {
      errors.push(`unknown U1 state coverage for ${surface.routeId ?? "<missing>"}`);
    }
    for (const [criterion, entry] of Object.entries(coverage)) {
      const refsExist = (ids: string[] | undefined, known: Set<string>) =>
        Array.isArray(ids) && ids.length > 0 && ids.every((id) => known.has(id));
      if (entry.disposition === "mapped") {
        if (!entry.description?.trim() || !refsExist(entry.sourceRefIds, sourceIds) || !refsExist(entry.proofRefIds, proofIds)) {
          errors.push(`unproven ${criterion} state coverage for ${surface.routeId ?? "<missing>"}`);
        }
      } else if (entry.disposition === "not_applicable") {
        if (!entry.reason?.trim() || !refsExist(entry.sourceRefIds, sourceIds)) {
          errors.push(`unexplained ${criterion} state coverage for ${surface.routeId ?? "<missing>"}`);
        }
      } else {
        errors.push(`invalid ${criterion} state coverage disposition for ${surface.routeId ?? "<missing>"}`);
      }
    }
    if (["route.transaction", "route.row", "route.drawer"].includes(surface.routeId ?? "")) {
      for (const [criterion, entry] of Object.entries(coverage)) {
        if (/home lookup/i.test(entry.description ?? "")) {
          errors.push(`Home-only U1 state description for ${surface.routeId} ${criterion}`);
        }
      }
      for (const [criterion, rule] of Object.entries(routeSpecificCoverage[surface.routeId ?? ""] ?? {})) {
        const entry = coverage[criterion];
        if (entry?.disposition !== rule.disposition) {
          errors.push(`incorrect route-specific U1 disposition for ${surface.routeId} ${criterion}`);
        }
        if (rule.sourceRefIds.some((id) => !entry?.sourceRefIds?.includes(id)) ||
            (rule.proofRefIds ?? []).some((id) => !entry?.proofRefIds?.includes(id))) {
          errors.push(`missing route-specific U1 source/proof owner for ${surface.routeId} ${criterion}`);
        }
        for (const expected of rule.sourceOwners ?? []) {
          const actual = surface.sourceRefs?.find((reference) => reference.id === expected.id);
          if (actual?.path !== expected.path || actual?.locator !== expected.locator) {
            errors.push(`incorrect route-specific U1 source locator for ${surface.routeId} ${criterion} ${expected.id}`);
          }
        }
        for (const expected of rule.proofOwners ?? []) {
          const actual = surface.proofRefs?.find((reference) => reference.id === expected.id);
          if (actual?.path !== expected.path || actual?.locator !== expected.locator) {
            errors.push(`incorrect route-specific U1 proof locator for ${surface.routeId} ${criterion} ${expected.id}`);
          }
        }
        if (rule.descriptionIncludes && !entry?.description?.toLowerCase().includes(rule.descriptionIncludes)) {
          errors.push(`incorrect route-specific U1 description for ${surface.routeId} ${criterion}`);
        }
        if (rule.reasonIncludes && !entry?.reason?.toLowerCase().includes(rule.reasonIncludes)) {
          errors.push(`incorrect route-specific U1 not-applicable reason for ${surface.routeId} ${criterion}`);
        }
      }
      if (surface.routeId === "route.transaction") {
        const claims = [
          ...(surface.actions ?? []),
          ...(surface.states ?? []),
          ...Object.values(coverage).flatMap((entry) => [entry.description ?? "", entry.reason ?? ""]),
        ];
        if (claims.some((claim) => /\b(?:paginate|pagination|page controls|load older or newer)\b/i.test(claim))) {
          errors.push("unsupported transaction change pagination claim");
        }
      }
    }
  }

  for (const extra of fixture.extraStates ?? []) {
    const surface = surfaces.find((candidate) => candidate.routeId === extra.routeId);
    if (!surface?.states?.some((state) => state.toLowerCase().includes(extra.state.toLowerCase()))) {
      errors.push(`missing structural state ${extra.id}`);
    }
  }

  const resourceDispositions = inventory.resourceDispositions ?? [];
  const requiredResources = ["resource.shared-assets", "resource.embedded-fonts", "resource.storybook", "resource.help-desk-writes", "resource.mailbox-preview"];
  const resourceIds = resourceDispositions.map((resource) => resource.id ?? "");
  if (new Set(resourceIds).size !== resourceIds.length) errors.push("duplicate resource disposition identity");
  if (resourceIds.some((id) => !requiredResources.includes(id))) errors.push("unknown resource disposition identity");
  for (const required of requiredResources) {
    if (!resourceIds.includes(required)) errors.push(`missing resource disposition ${required}`);
  }
  for (const resource of resourceDispositions) {
    if (!resource.id || !resource.disposition?.trim() || !resource.kind?.trim() || !resource.sourceRefs?.length) {
      errors.push(`incomplete resource disposition ${resource.id ?? "<missing>"}`);
    }
    if (!hasNonblankUniqueReferenceIds(resource.sourceRefs ?? []) || !hasNonblankUniqueReferenceIds(resource.proofRefs ?? [])) {
      errors.push(`duplicate, blank, or missing resource reference ids for ${resource.id ?? "<missing>"}`);
    }
    for (const ref of resource.sourceRefs ?? []) {
      const source = ref.path ? sources[ref.path] : undefined;
      if (!source || !ref.locator || !source.includes(ref.locator)) {
        errors.push(`invalid resource locator ${ref.path ?? "<missing>"}#${ref.locator ?? "<missing>"}`);
      }
    }
    for (const proof of resource.proofRefs ?? []) {
      const source = proof.path ? sources[proof.path] : undefined;
      if (!source || !proof.locator || !source.includes(proof.locator)) {
        errors.push(`invalid resource proof locator ${proof.path ?? "<missing>"}#${proof.locator ?? "<missing>"}`);
      }
    }
  }

  errors.push(...coverageStoryContractErrors(inventory, sources));

  if (journeySurfaces.length !== investigationRouteIds.length ||
      journeySurfaces.map((surface) => surface.routeId).some((routeId, index) => routeId !== investigationRouteIds[index])) {
    errors.push("Acme #4521 journey route order");
  }
  const homeJourney = journeySurfaces.find((surface) => surface.routeId === "route.home")?.journey;
  if (JSON.stringify(homeJourney?.routeIds) !== JSON.stringify(investigationRouteIds)) {
    errors.push("Acme #4521 journey links");
  }
  if (homeJourney?.id !== "job.acme-4521-investigation") errors.push("Acme #4521 journey identity");
  const identity = homeJourney?.identity;
  if (identity?.ticket !== "Acme #4521" || !identity.actor?.trim() ||
      identity.correlation !== "walk-acme-4521-close" || identity.record?.table !== "ticket_replies" ||
      !identity.record.key?.trim()) {
    errors.push("Acme #4521 actor, correlation, and record identity");
  }
  const returnContext = homeJourney?.returnContext;
  if (!returnContext?.transactionHistory?.trim() || !returnContext?.directRowHistory?.trim()) {
    errors.push("Acme #4521 return context");
  }

  const transaction = surfaces.find((surface) => surface.routeId === "route.transaction");
  const drawer = surfaces.find((surface) => surface.routeId === "route.drawer");
  if (transaction?.renderer?.module !== drawer?.renderer?.module || transaction?.id === drawer?.id) {
    errors.push("transaction and transaction-history route identities");
  }

  const scenarios = inventory.scenarios;
  if (!Array.isArray(scenarios)) return [...errors, "semantic scenarios collection"];
  const scenarioIds = scenarios.map((scenario) => scenario.id ?? "");
  if (new Set(scenarioIds).size !== scenarioIds.length) errors.push("duplicate scenario identity");
  const scenario = scenarios.find((candidate) => candidate.id === "scenario.acme-4521-investigation");
  if (!scenario) {
    errors.push("missing ordinary scenario scenario.acme-4521-investigation");
  } else {
    if (scenario.class !== "ordinary") errors.push("Acme #4521 must remain ordinary selection data");
    if (scenario.selection?.resetCommand !== "mix demo.reset" || scenario.selection?.correlation !== "walk-acme-4521-close") {
      errors.push("Acme #4521 clean reset and correlation selection");
    }
    if (JSON.stringify(scenario.selection?.routeIds) !== JSON.stringify(investigationRouteIds)) {
      errors.push("Acme #4521 selected route chain");
    }
    if (scenario.identity?.organization?.slug !== "acme" || scenario.identity?.actor?.email !== "closer@acme.example.com" ||
        scenario.identity?.ticket?.number !== 4521 || scenario.identity?.correlation !== "walk-acme-4521-close" ||
        scenario.identity?.record?.table !== "ticket_replies" || !scenario.identity?.record?.key?.includes("resolved from the seeded ticket_replies change at runtime") ||
        scenario.identity?.action !== "ticket_replied_and_closed") {
      errors.push("Acme #4521 stable organization, actor, ticket, correlation, record, and action identities");
    }
    if (!scenario.clocks?.eventTime?.includes("2026-05-26T14:30:00Z") || !scenario.clocks.recordedTime?.includes("AuditAction.inserted_at")) {
      errors.push("Acme #4521 event and physical recording clocks");
    }
    const scenarioSources = scenario.sourceRefs ?? [];
    const scenarioFixtures = scenario.fixtureRefs ?? [];
    const scenarioProofs = scenario.proofRefs ?? [];
    const sourceIds = new Set(scenarioSources.map((ref) => ref.id ?? ""));
    const proofIds = new Set(scenarioProofs.map((ref) => ref.id ?? ""));
    if (!scenarioSources.length || !scenarioFixtures.length || !scenarioProofs.length ||
        !hasNonblankUniqueReferenceIds(scenarioSources) || !hasNonblankUniqueReferenceIds(scenarioFixtures) ||
        !hasNonblankUniqueReferenceIds(scenarioProofs)) {
      errors.push("Acme #4521 source, fixture, and proof ownership is missing, blank, or duplicated");
    }
    for (const ref of [...scenarioSources, ...scenarioFixtures, ...scenarioProofs]) {
      const unsafePath = !ref.path || ref.path.startsWith("/") || ref.path.split(/[\\/]/).includes("..");
      const source = ref.path ? sources[ref.path] : undefined;
      if (unsafePath || !source || !ref.locator || !source.includes(ref.locator)) {
        errors.push(`invalid scenario reference ${ref.path ?? "<missing>"}#${ref.locator ?? "<missing>"}`);
      }
    }
    for (const proof of scenarioProofs) {
      if (!proof.kind?.toLowerCase().includes("owner") || !proof.owner?.trim() || !proof.limitation?.trim()) {
        errors.push("incomplete Acme #4521 proof owner or limitation");
      }
    }
    if (scenarioFixtures.some((ref) => ref.path?.includes("stress_fixtures") || ref.path?.includes("storybook/fixtures"))) {
      errors.push("ordinary #4521 scenario substituted a stress fixture");
    }
    if (!scenarioProofs.some((proof) => proof.path?.endsWith("operator-earned-flows.spec.ts") && proof.locator?.includes("Timeline record lookup reaches row history and returns to its query"))) {
      errors.push("Acme #4521 return-context proof owner");
    }
    const criteria = scenario.stateCriteria ?? {};
    if (scenarioStateCriteria.some((criterion) => !criteria[criterion]) || Object.keys(criteria).some((criterion) => !scenarioStateCriteria.includes(criterion))) {
      errors.push("Acme #4521 U2 state criteria coverage");
    }
    for (const [criterion, entry] of Object.entries(criteria)) {
      const refsExist = (ids: string[] | undefined, known: Set<string>) => Array.isArray(ids) && ids.length > 0 && ids.every((id) => known.has(id));
      if (entry.status === "mapped") {
        if (!entry.meaning?.trim() || !refsExist(entry.sourceRefIds, sourceIds) || !refsExist(entry.proofRefIds, proofIds)) {
          errors.push(`unproven Acme #4521 ${criterion} state`);
        }
      } else if (entry.status === "not_applicable") {
        if (!entry.reason?.trim() || !refsExist(entry.sourceRefIds, sourceIds) || !refsExist(entry.proofRefIds, proofIds)) {
          errors.push(`unexplained Acme #4521 ${criterion} state`);
        }
      } else {
        errors.push(`invalid Acme #4521 ${criterion} state disposition`);
      }
    }
  }

  const requiredScenarioClasses: Record<string, string> = {
    "scenario.acme-4521-investigation": "ordinary",
    "scenario.acme-4518-reply-close-delete": "ordinary",
    "scenario.globex-2001-ordinary-close": "ordinary",
    "scenario.offboarded-co-retention-boundary": "boundary",
    "scenario.state-empty": "stress",
    "scenario.state-export-failed": "stress",
    "scenario.state-permission-denied": "stress",
    "scenario.state-pagination-boundary": "stress",
    "scenario.state-long-content": "stress",
    "scenario.state-unicode": "stress",
    "scenario.state-duplicate-labels": "stress",
  };
  const requiredScenarioIds = Object.keys(requiredScenarioClasses);
  for (const requiredId of requiredScenarioIds) {
    if (!scenarioIds.includes(requiredId)) errors.push(`missing named scenario ${requiredId}`);
  }
  if (scenarioIds.some((id) => !requiredScenarioIds.includes(id))) errors.push("unknown named scenario");

  for (const candidate of scenarios) {
    const expectedClass = candidate.id ? requiredScenarioClasses[candidate.id] : undefined;
    if (!expectedClass) {
      errors.push(`unknown named scenario ${candidate.id ?? "<missing>"}`);
    } else if (candidate.class !== expectedClass) {
      errors.push(`incorrect class for ${candidate.id}: expected ${expectedClass}`);
    }
    const sources = candidate.sourceRefs ?? [];
    const fixtures = candidate.fixtureRefs ?? [];
    const proofs = candidate.proofRefs ?? [];
    const sourceIds = new Set(sources.map((ref) => ref.id ?? ""));
    const proofIds = new Set(proofs.map((ref) => ref.id ?? ""));
    if (!candidate.name?.trim() || !candidate.jobId?.trim() || !candidate.selection ||
        (!candidate.selection.resetCommand && !candidate.selection.catalog) ||
        !candidate.identity || !candidate.clocks || !sources.length || !fixtures.length || !proofs.length) {
      errors.push(`incomplete named scenario ${candidate.id ?? "<missing>"}`);
    }
    if (!hasNonblankUniqueReferenceIds(sources) || !hasNonblankUniqueReferenceIds(fixtures) || !hasNonblankUniqueReferenceIds(proofs)) {
      errors.push(`duplicate, blank, or missing scenario reference ids for ${candidate.id ?? "<missing>"}`);
    }
    for (const reference of [...sources, ...fixtures, ...proofs]) {
      const unsafePath = !reference.path || reference.path.startsWith("/") || reference.path.split(/[\\/]/).includes("..");
      const source = reference.path ? sourcesForInventory[reference.path] : undefined;
      if (unsafePath || !source || !reference.locator || !source.includes(reference.locator)) {
        errors.push(`invalid named scenario reference ${reference.path ?? "<missing>"}#${reference.locator ?? "<missing>"}`);
      }
    }
    for (const proof of proofs) {
      if (!proof.kind?.includes("owner") || !proof.owner?.trim() || !proof.limitation?.trim() ||
          proof.owner !== proof.path?.split("/").at(-1)) {
        errors.push(`wrong or incomplete scenario proof owner for ${candidate.id ?? "<missing>"}`);
      }
    }
    const stateCriteria = candidate.stateCriteria ?? {};
    if (criteriaForScenario.some((criterion) => !stateCriteria[criterion]) ||
        Object.keys(stateCriteria).some((criterion) => !criteriaForScenario.includes(criterion))) {
      errors.push(`missing U2 criteria for ${candidate.id ?? "<missing>"}`);
    }
    for (const [criterion, state] of Object.entries(stateCriteria)) {
      const hasKnownRefs = (ids: string[] | undefined, known: Set<string>) =>
        Array.isArray(ids) && ids.length > 0 && ids.every((id) => known.has(id));
      if (state.status === "mapped") {
        if (!state.meaning?.trim() || !hasKnownRefs(state.sourceRefIds, sourceIds) || !hasKnownRefs(state.proofRefIds, proofIds)) {
          errors.push(`unproven U2 ${criterion} for ${candidate.id ?? "<missing>"}`);
        }
      } else if (state.status === "not_applicable") {
        if (!state.reason?.trim() || !hasKnownRefs(state.sourceRefIds, sourceIds) || !hasKnownRefs(state.proofRefIds, proofIds)) {
          errors.push(`unexplained U2 ${criterion} for ${candidate.id ?? "<missing>"}`);
        }
      } else {
        errors.push(`invalid U2 ${criterion} disposition for ${candidate.id ?? "<missing>"}`);
      }
    }
    if (candidate.class === "stress") {
      const baselineLink = candidate.ordinaryBaseline;
      const ordinary = scenarios.find((scenario) => scenario.id === baselineLink?.scenarioId);
      const baselineSource = sources.find((reference) => reference.id === baselineLink?.sourceRefId);
      const baselineProof = proofs.find((reference) => reference.id === baselineLink?.proofRefId);
      const ordinarySource = ordinary?.sourceRefs?.some((reference) =>
        reference.path === baselineSource?.path && reference.locator === baselineSource?.locator,
      );
      const ordinaryProof = ordinary?.proofRefs?.some((reference) =>
        reference.path === baselineProof?.path && reference.locator === baselineProof?.locator,
      );
      if (!baselineLink || ordinary?.class !== "ordinary" || baselineLink.selectionRole !== "comparison-only" ||
          !baselineLink.limitation?.trim() || !baselineSource || !baselineProof || !ordinarySource || !ordinaryProof) {
        errors.push(`missing ordinary comparison baseline for ${candidate.id ?? "<missing>"}`);
      }
      const populated = stateCriteria.populated;
      if (populated?.status !== "mapped" || !populated.meaning?.toLowerCase().includes("comparison") ||
          !populated.sourceRefIds?.includes(baselineLink?.sourceRefId ?? "") ||
          !populated.proofRefIds?.includes(baselineLink?.proofRefId ?? "")) {
        errors.push(`stress populated state does not map ordinary comparison baseline for ${candidate.id ?? "<missing>"}`);
      }
    } else if (candidate.ordinaryBaseline) {
      errors.push(`ordinary scenario has a stress comparison baseline ${candidate.id ?? "<missing>"}`);
    }
    if (candidate.class === "ordinary" && sources.some((ref) => ref.path?.includes("stress_fixtures") || ref.path?.includes("storybook/fixtures"))) {
      errors.push(`ordinary scenario uses stress data ${candidate.id ?? "<missing>"}`);
    }
    if (candidate.id === "scenario.state-duplicate-labels") {
      const examples = candidate.duplicateLabelExamples ?? [];
      if (examples.length < 2 || new Set(examples.map((example) => example.label)).size !== 1 ||
          new Set(examples.map((example) => example.identity)).size !== examples.length) {
        errors.push("duplicate-label fixture identities are not distinct");
      }
    }
  }

  const brand = inventory.brandReferences;
  const requiredRoleIds = ["body", "descriptor", "caption", "application-copy", "hero", "link", "focus", "artwork"];
  const requiredAssetFamilies = [
    "assets.light-lockups-and-marks",
    "assets.dark-lockups-and-marks",
    "assets.favicon-variants",
    "assets.supplied-web-fonts-and-licenses",
  ];
  const requiredBrandContracts = [
    "brand-contract.identity-language",
    "brand-contract.operation-value-truth",
    "brand-contract.dark-light-system",
  ];
  if (!brand) return [...errors, "brand crosswalk"];
  const brandRoles = brand.roles ?? [];
  const roleIds = brandRoles.map((role) => role.roleId ?? "");
  if (new Set(roleIds).size !== roleIds.length) errors.push("duplicate brand role identity");
  for (const roleId of requiredRoleIds) {
    if (!roleIds.includes(roleId)) errors.push(`missing approved brand role ${roleId}`);
  }
  for (const role of brandRoles) {
    const sourceRefs = role.sourceRefs ?? [];
    const proofRefs = role.proofRefs ?? [];
    const sourceIds = new Set(sourceRefs.map((ref) => ref.id ?? ""));
    const proofIds = new Set(proofRefs.map((ref) => ref.id ?? ""));
    if (!hasNonblankUniqueReferenceIds(sourceRefs) || !hasNonblankUniqueReferenceIds(proofRefs)) {
      errors.push(`duplicate, blank, or missing brand role reference ids for ${role.roleId ?? "<missing>"}`);
    }
    if (!role.consumer?.trim() || !role.job?.trim() || !role.laterOwner?.trim() || !role.proofGap?.trim() ||
        !role.currentStatus?.toLowerCase().includes("reference-only") || !sourceRefs.length || !proofRefs.length ||
        !role.consumerRefs?.length || !role.jobIds?.length) {
      errors.push(`missing brand role consumer, proof, or later owner ${role.roleId ?? "<missing>"}`);
    }
    const sourcePaths = new Set(sourceRefs.map((ref) => ref.path ?? ""));
    const knownJobIds = new Set(surfaces.map((surface) => surface.jobId ?? ""));
    for (const consumerPath of role.consumerRefs ?? []) {
      if (!sourcePaths.has(consumerPath)) errors.push(`unlinked brand consumer ${consumerPath} for ${role.roleId ?? "<missing>"}`);
    }
    for (const jobId of role.jobIds ?? []) {
      if (!knownJobIds.has(jobId)) errors.push(`unknown brand consumer job ${jobId} for ${role.roleId ?? "<missing>"}`);
    }
    for (const reference of [...sourceRefs, ...proofRefs]) {
      const source = reference.path ? sourcesForInventory[reference.path] : undefined;
      if (!reference.path || reference.path.startsWith("/") || reference.path.split(/[\\/]/).includes("..") ||
          !source || !reference.locator || !source.includes(reference.locator)) {
        errors.push(`invalid brand role source ${reference.path ?? "<missing>"}#${reference.locator ?? "<missing>"}`);
      }
    }
    for (const proof of proofRefs) {
      if (!proof.kind?.includes("owner") || !proof.owner?.trim() || !proof.limitation?.trim() ||
          proof.owner !== proof.path?.split("/").at(-1)) errors.push(`wrong brand proof owner ${role.roleId ?? "<missing>"}`);
    }
    const u3 = role.u3Criteria ?? {};
    if (["empty", "loading", "error", "populated", "overflow", "long-text"].some((key) => !u3[key]) ||
        Object.keys(u3).some((key) => !["empty", "loading", "error", "populated", "overflow", "long-text"].includes(key))) {
      errors.push(`missing U3 criteria for ${role.roleId ?? "<missing>"}`);
    }
    for (const [criterion, state] of Object.entries(u3)) {
      const refsKnown = (ids: string[] | undefined, known: Set<string>) => Array.isArray(ids) && ids.length > 0 && ids.every((id) => known.has(id));
      if (state.status === "mapped") {
        if (!state.meaning?.trim() || !refsKnown(state.sourceRefIds, sourceIds) || !refsKnown(state.proofRefIds, proofIds)) errors.push(`unproven U3 ${criterion} for ${role.roleId}`);
      } else if (state.status === "not_applicable") {
        if (!state.reason?.trim() || !refsKnown(state.sourceRefIds, sourceIds) || !refsKnown(state.proofRefIds, proofIds)) errors.push(`unexplained U3 ${criterion} for ${role.roleId}`);
      } else errors.push(`invalid U3 ${criterion} for ${role.roleId}`);
    }
  }
  const families = brand.assetFamilies ?? [];
  const familyIds = families.map((family) => family.id ?? "");
  for (const requiredId of requiredAssetFamilies) if (!familyIds.includes(requiredId)) errors.push(`missing brand asset family ${requiredId}`);
  if (new Set(familyIds).size !== familyIds.length) errors.push("duplicate brand asset family identity");
  for (const family of families) {
    const refs = family.sourceRefs ?? [];
    if (!family.paths?.length || !refs.length) errors.push(`incomplete brand asset family ${family.id ?? "<missing>"}`);
    if (!hasNonblankUniqueReferenceIds(refs)) errors.push(`duplicate, blank, or missing asset source reference ids for ${family.id ?? "<missing>"}`);
    for (const reference of refs) {
      const source = reference.path ? sourcesForInventory[reference.path] : undefined;
      if (!source || !reference.locator || !source.includes(reference.locator)) errors.push(`invalid asset source ${reference.path ?? "<missing>"}#${reference.locator ?? "<missing>"}`);
    }
    for (const assetPath of family.paths ?? []) {
      const filename = assetPath.split("/").at(-1) ?? "";
      if (!assetPath.startsWith("brand/assets/") || assetPath.split("/").includes("..") ||
          !existsSync(resolve(root, assetPath)) ||
          !(sources["brand/assets/README.md"]?.includes(filename) || sources["brand/brand.json"]?.includes(filename))) {
        errors.push(`missing or unreferenced brand asset ${assetPath}`);
      }
    }
  }
  const knownAssetPaths = new Set(families.flatMap((family) => family.paths ?? []));
  for (const role of brandRoles) {
    for (const assetPath of role.assetPaths ?? []) {
      if (!knownAssetPaths.has(assetPath)) errors.push(`unlinked brand role asset ${assetPath} for ${role.roleId ?? "<missing>"}`);
    }
  }
  const contracts = brand.contracts ?? [];
  const contractIds = contracts.map((contract) => contract.id ?? "");
  for (const requiredId of requiredBrandContracts) if (!contractIds.includes(requiredId)) errors.push(`missing brand contract ${requiredId}`);
  for (const contract of contracts) {
    if (!contract.topic?.trim() || !contract.consumerJobs?.length || !contract.laterOwners?.length ||
        !contract.sourceRefs?.length || !contract.proofRefs?.length) errors.push(`incomplete brand contract ${contract.id ?? "<missing>"}`);
    if (!hasNonblankUniqueReferenceIds(contract.sourceRefs ?? []) || !hasNonblankUniqueReferenceIds(contract.proofRefs ?? [])) {
      errors.push(`duplicate, blank, or missing brand contract reference ids for ${contract.id ?? "<missing>"}`);
    }
    for (const reference of [...(contract.sourceRefs ?? []), ...(contract.proofRefs ?? [])]) {
      const source = reference.path ? sourcesForInventory[reference.path] : undefined;
      if (!source || !reference.locator || !source.includes(reference.locator)) errors.push(`invalid brand contract reference ${reference.path ?? "<missing>"}#${reference.locator ?? "<missing>"}`);
    }
    for (const proof of contract.proofRefs ?? []) {
      if (!proof.kind?.includes("owner") || !proof.owner?.trim() || !proof.limitation?.trim()) errors.push(`incomplete brand contract proof ${contract.id ?? "<missing>"}`);
    }
  }

  const carry = inventory.carryDispositions ?? [];
  const requiredCarryIds = [
    "seed008.drawer-title-overlap",
    "seed008.dense-typography",
    "seed008.redaction-empty-copy",
    "seed008.screenshot-provenance",
    "seed008.degraded-timeline",
    "adm06.descriptorless-intent",
    "proof-scope.local-only",
  ];
  const carryIds = carry.map((entry) => entry.id ?? "");
  if (new Set(carryIds).size !== carryIds.length) errors.push("duplicate carry disposition identity");
  for (const requiredId of requiredCarryIds) if (!carryIds.includes(requiredId)) errors.push(`missing carry disposition ${requiredId}`);
  for (const entry of carry) {
    if (!entry.id || !entry.status?.trim() || !entry.disposition?.trim() || !entry.laterOwners?.length ||
        !entry.sourceRefs?.length || !entry.proofGap?.trim()) errors.push(`incomplete carry disposition ${entry.id ?? "<missing>"}`);
    if (!hasNonblankUniqueReferenceIds(entry.sourceRefs ?? []) || !hasNonblankUniqueReferenceIds(entry.proofRefs ?? [])) {
      errors.push(`duplicate, blank, or missing carry reference ids for ${entry.id ?? "<missing>"}`);
    }
    for (const reference of [...(entry.sourceRefs ?? []), ...(entry.proofRefs ?? [])]) {
      const source = reference.path ? sourcesForInventory[reference.path] : undefined;
      if (!reference.path || reference.path.startsWith("/") || reference.path.split(/[\\/]/).includes("..") ||
          !source || !reference.locator || !source.includes(reference.locator)) {
        errors.push(`invalid carry reference ${reference.path ?? "<missing>"}#${reference.locator ?? "<missing>"}`);
      }
    }
    for (const proof of entry.proofRefs ?? []) {
      if (!proof.kind?.includes("owner") || !proof.owner?.trim() || !proof.limitation?.trim() ||
          proof.owner !== proof.path?.split("/").at(-1)) errors.push(`wrong carry proof owner ${entry.id}`);
    }
  }
  return errors;
}

function coverageStoryContractErrors(inventory: SemanticInventory, sources: Record<string, string>) {
  const errors: string[] = [];
  const storyPath = storybookSourceRef("operations-coverage-readiness").path;
  const fixturePath = storybookSourceRef("operations-pure-fixtures").path;
  const componentPath = "lib/threadline/operator_surface/live/coverage_live/components.ex";
  const browserPath = "examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts";
  const catalog = inventory.resourceDispositions?.find((resource) => resource.id === "resource.storybook");
  const route = inventory.surfaces?.find((surface) => surface.routeId === "route.coverage");

  const catalogLink = catalog?.sourceRefs?.find((reference) => reference.id === "operations-coverage-readiness");
  if (catalogLink?.path !== storyPath || catalogLink.locator !== "Components.coverage_verdict") {
    errors.push("missing or stale Coverage Storybook catalog link");
  }

  const expectedSources = [
    { id: "source-coverage-story-ordinary", path: storyPath, locator: "Components.coverage_verdict" },
    { id: "source-coverage-fixture-ordinary", path: fixturePath, locator: "def operations_coverage_readiness do" },
    { id: "source-coverage-verdict", path: componentPath, locator: "def coverage_verdict(assigns)" },
  ];
  for (const expected of expectedSources) {
    const actual = route?.sourceRefs?.find((reference) => reference.id === expected.id);
    if (actual?.path !== expected.path || actual.locator !== expected.locator || !sources[expected.path]?.includes(expected.locator)) {
      errors.push(`missing or stale Coverage source locator ${expected.id}`);
    }
  }

  const proof = route?.proofRefs?.find((reference) => reference.id === "proof-coverage-story-static");
  if (proof?.path !== browserPath ||
      proof.locator !== "const observation = await collectCoverageStoryEvidence(page, testInfo, story, evidenceTarget);" ||
      !proof.kind?.toLowerCase().includes("owner") ||
      proof.owner !== "operator-storybook.spec.ts" ||
      !sources[browserPath]?.includes(proof.locator ?? "")) {
    errors.push("missing or stale Coverage static story proof owner");
  }
  const limitation = proof?.limitation ?? "";
  const liveBehaviorClaim = /\b(?:proves?|establishes?|demonstrates?)\b.{0,80}\b(?:live|mounted)\b/i.test(limitation);
  const disclaimsLiveBehavior = /\b(?:does not|doesn't|cannot|never|not)\b.{0,50}\b(?:prove|establish|demonstrate)\b/i.test(limitation);
  if (!/static/i.test(limitation) || (liveBehaviorClaim && !disclaimsLiveBehavior)) {
    errors.push("Coverage static story proof overclaims live behavior");
  }

  const populated = route?.uiCoverage?.populated;
  if (!populated?.description?.includes("fixture.coverage-readiness-ordinary") ||
      !populated.description.includes("coverage-capable admin") ||
      !populated.description.includes("selected-schema readiness") ||
      !populated.description.includes("tracked-ready") ||
      !expectedSources.every(({ id }) => populated.sourceRefIds?.includes(id)) ||
      !populated.sourceRefIds?.includes("source-coverage-6") ||
      !populated.proofRefIds?.includes("proof-coverage-2") ||
      !populated.proofRefIds?.includes("proof-coverage-story-static")) {
    errors.push("Coverage populated state is not linked to its bounded static story");
  }

  return errors;
}

test("Coverage verdict retains the approved shared heading metrics", () => {
  const verdictSelector = ".tl-coverage-verdict__title";
  const requiredDeclarations = [
    ["font-family", "font-family: var(--tl-font-heading);", "font-family: var(--tl-font-family);"],
    ["font-size", "font-size: var(--tl-font-size-title);", "font-size: var(--tl-font-size-body);"],
    ["font-weight", "font-weight: var(--tl-weight-strong);", "font-weight: var(--tl-weight-regular);"],
    ["line-height", "line-height: var(--tl-line-heading);", "line-height: var(--tl-line-body);"],
    ["letter-spacing", "letter-spacing: -0.01em;", "letter-spacing: 0;"],
  ] as const;

  assert.deepEqual(coverageHeadingRoleErrors(coverageVerdictCss), []);

  const verdictWithoutTitle = coverageLiveComponents.replace(
    '<h2 class="tl-coverage-verdict__title">',
    '<h3 class="tl-coverage-verdict__title">',
  );
  assert.ok(coverageHeadingRoleErrors(coverageVerdictCss, verdictWithoutTitle)
    .includes("Coverage verdict source must contain the shared title h2 class"));

  for (const [property, declaration, substitute] of requiredDeclarations) {
    const expectedError = `Coverage verdict title must set approved ${property}`;
    const verdictWithRemovedMetric = replaceCssRule(coverageVerdictCss, verdictSelector, declaration, "");
    assert.ok(coverageHeadingRoleErrors(verdictWithRemovedMetric).includes(expectedError), `removing ${property} is rejected`);

    const verdictWithSubstitutedMetric = replaceCssRule(coverageVerdictCss, verdictSelector, declaration, substitute);
    assert.ok(coverageHeadingRoleErrors(verdictWithSubstitutedMetric).includes(expectedError), `substituting ${property} is rejected`);
  }
});

test("Coverage readiness is documented by one component story under Sections", () => {
  const docSource = coverageStorySource.match(/def source_doc do([\s\S]*?)\n  end/)?.[1] ?? "";
  const template = coverageStorySource.match(/def template do([\s\S]*?)\n  end/)?.[1] ?? "";

  assert.match(docSource, /route\.coverage/);
  assert.match(docSource, /job\.operator-coverage-readiness/);
  assert.match(docSource, /fixture\.coverage-readiness-ordinary/);
  assert.match(coverageStorySource, /def function, do: &Components\.coverage_verdict\/1/);
  assert.match(template, /<\.psb-variation\s*\/>/);
  assert.doesNotMatch(template, /<\.operator_screen\b|<h[1-6]\b|<p\b/i);
  assert.equal(existsSync(resolve(root, "examples/threadline_phoenix/storybook/screens/coverage/tracked_ready.story.exs")), false);
});

test("route inventory exactly matches the independently read eleven router paths", () => {
  const fixture = existsSync(fixturePath) ? JSON.parse(readFileSync(fixturePath, "utf8")) : { routes: [] };
  assert.equal(routerPaths.length, 11);
  assert.deepEqual(fixture.routes.map((r: { pattern: string }) => r.pattern).sort(), routerPaths);
  assert.equal(new Set(fixture.routes.map((r: { id: string }) => r.id)).size, 11);
  for (const route of fixture.routes) {
    assert.ok(route.seedResolution && route.role && route.scope);
  }
});

test("System runner preserves an explicit project selector without adding its default", () => {
  const output = execFileSync("bash", [resolve(root, "examples/threadline_phoenix/e2e/run-e2e.sh"), "--project=route-capture", "operator-route-states.spec.ts"], { cwd: root, encoding: "utf8", env: { ...process.env, THREADLINE_E2E_EVIDENCE: "0", THREADLINE_E2E_THEME: "system", THREADLINE_E2E_ARGUMENTS_ONLY: "1" } });
  assert.equal(output.trim(), "npm test -- --project=route-capture operator-route-states.spec.ts");
});

for (const shell of [...new Set(["bash", ...(existsSync("/bin/bash") ? ["/bin/bash"] : [])])]) {
  test(`${shell} forwards zero arguments and dark arguments without phantom empty values`, () => {
    const run = (args: string[]) => execFileSync(shell, [resolve(root, "examples/threadline_phoenix/e2e/run-e2e.sh"), ...args], {cwd:root, encoding:"utf8", env:{...process.env, THREADLINE_E2E_EVIDENCE:"0", THREADLINE_E2E_THEME:"dark", THREADLINE_E2E_ARGUMENTS_ONLY:"1"}}).trim();
    assert.equal(run([]), "npm test --");
    assert.equal(run(["operator-page-capture.spec.ts", "--grep", "home route"]), "npm test -- operator-page-capture.spec.ts --grep home\\ route");
  });
}

test("Storybook native hierarchy covers every authored story and splits operation scenes", () => {
  const storybookRoot = resolve(root, "examples/threadline_phoenix/storybook");
  const rootIndex = readFileSync(resolve(root, storybookSourceRef("storybook-root-index").path), "utf8");
  const rootFolders = [...rootIndex.matchAll(/entry\("([^"]+)"\)/g)].map((match) => match[1]);
  assert.deepEqual(rootFolders, ["user_flows", "screens", "sections", "groups", "components"]);

  const authoredPaths = authoredStoryPaths(storybookRoot);
  const catalogStories = storybookSourceRefs.filter((reference) =>
    reference.path.startsWith("examples/threadline_phoenix/storybook/") && reference.path.endsWith(".story.exs"),
  );
  const catalogPaths = catalogStories.map((reference) => reference.path).sort();
  assert.deepEqual([...new Set(catalogPaths)].sort(), authoredPaths, "the canonical catalog must cover all current stories and no retired story paths");
  assert.equal(authoredPaths.filter((path) => path.startsWith("examples/threadline_phoenix/storybook/groups/")).length, 5);
  assert.equal(existsSync(resolve(storybookRoot, "screens/home")), false);
  assert.equal(existsSync(resolve(storybookRoot, "operations/exports.story.exs")), false);
  assert.equal(existsSync(resolve(storybookRoot, "operations/retention.story.exs")), false);

  for (const [name, routeId, fixtureFunction, surfaceName] of [
    ["export", "route.exports", "operations_exports", "exports"],
    ["retention", "route.retention", "operations_retention", "retention"],
  ] as const) {
    const catalogPrefix = `catalog-${name}-screen-`;
    const surfacePrefix = `source-${surfaceName}-screen-`;
    const catalogScenes = catalogStories.filter((reference) => reference.id.startsWith(catalogPrefix));
    const surface = semanticInventory.surfaces.find((candidate: SemanticSurface) => candidate.routeId === routeId);
    assert.ok(surface, `missing mounted ${name} route inventory`);
    const surfaceScenes = (surface.sourceRefs ?? []).filter((reference: SemanticReference) => reference.id?.startsWith(surfacePrefix));
    const catalogByScene = new Map(catalogScenes.map((reference) => [reference.id.slice(catalogPrefix.length), reference]));
    const surfaceByScene = new Map(surfaceScenes.map((reference: SemanticReference) => [reference.id!.slice(surfacePrefix.length), reference]));
    assert.equal(catalogScenes.length, name === "export" ? 8 : 9, `${name} links each distinct named state`);
    assert.deepEqual([...catalogByScene.keys()].sort(), [...surfaceByScene.keys()].sort());
    for (const [scene, catalogReference] of catalogByScene) {
      const fixtureOrRenderer = name === "export" && scene === "error"
        ? "Components.history_error"
        : `Fixtures.${fixtureFunction}(:${scene.replaceAll("-", "_")})`;
      assert.equal(catalogReference.locator, fixtureOrRenderer);
      assert.deepEqual(
        { path: surfaceByScene.get(scene)?.path, locator: surfaceByScene.get(scene)?.locator },
        { path: catalogReference.path, locator: catalogReference.locator },
        `${name} mounted route inventory points to the corresponding focused story for ${scene}`,
      );
    }
  }
});

test("Export stories and task guide survive independent source and inventory omissions", () => {
  const storybookRoot = resolve(root, "examples/threadline_phoenix/storybook");
  const authored = authoredStoryPaths(storybookRoot);
  const inventory = JSON.parse(readFileSync(semanticInventoryPath, "utf8"));

  assert.deepEqual(exportStoryCatalogErrors(authored, inventory), []);

  for (const requiredPath of requiredExportStoryPaths) {
    assert.ok(
      exportStoryCatalogErrors(authored.filter((path) => path !== requiredPath), inventory)
        .includes(`missing required Export story ${requiredPath}`),
      `authored-story omission must fail for ${requiredPath} while the inventory remains intact`,
    );

    const missingInventoryReference = structuredClone(inventory);
    const exports = missingInventoryReference.surfaces.find((surface: SemanticSurface) => surface.routeId === "route.exports");
    const storybook = missingInventoryReference.resourceDispositions.find((resource: SemanticResource) => resource.id === "resource.storybook");
    exports.sourceRefs = exports.sourceRefs.filter((reference: SemanticReference) => reference.path !== requiredPath);
    storybook.sourceRefs = storybook.sourceRefs.filter((reference: SemanticReference) => reference.path !== requiredPath);
    assert.notDeepEqual(
      exportStoryCatalogErrors(authored, missingInventoryReference),
      [],
      `inventory-reference omission must fail for ${requiredPath}`,
    );

    assert.notDeepEqual(
      exportStoryCatalogErrors(authored.filter((path) => path !== requiredPath), missingInventoryReference),
      [],
      `joint source and inventory omission must fail for ${requiredPath}`,
    );
  }
});

test("Evidence flows and screens have canonical source ownership", () => {
  const storybookRoot = resolve(root, "examples/threadline_phoenix/storybook");
  const authored = authoredStoryPaths(storybookRoot);
  const inventory = JSON.parse(readFileSync(semanticInventoryPath, "utf8"));

  assert.deepEqual(evidenceStoryCatalogErrors(authored, inventory), []);

  const scenario = inventory.scenarios.find((candidate: SemanticScenario) => candidate.id === "scenario.offboarded-co-retention-boundary");
  const sourceContract = inventory.resourceDispositions
    .find((resource: SemanticResource) => resource.id === "resource.storybook")
    ?.sourceRefs?.find((reference: SemanticReference) => reference.id === "catalog-evidence-source-contract-owner");
  assert.ok(scenario);
  assert.ok(sourceContract);
  assert.equal(sourceContract.path, "examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts");
  assert.equal(sourceContract.locator, "Evidence flows and screens have canonical source ownership");
  assert.match(sourceContract.limitation ?? "", /source links only; no mounted navigation, authorization, data read, or focus proof/);

  const flowPaths = requiredEvidenceStoryPaths.filter((path) => path.includes("/user_flows/"));
  for (const flowPath of flowPaths) {
    const source = readFileSync(resolve(root, flowPath), "utf8");
    assert.match(source, /retention_run/);
    assert.match(source, /static presentation only/);
    assert.match(source, /does not navigate,\s*authorize, read\s*repository data, or manage focus/);
    assert.notDeepEqual(
      evidenceStoryCatalogErrors(authored.filter((path) => path !== flowPath), inventory),
      [],
      `authored-story omission must fail for ${flowPath} while inventory remains intact`,
    );
  }
});

test("Export scoped-unavailable state stays distinct and source-linked", () => {
  const route = semanticInventory.surfaces.find((surface: SemanticSurface) => surface.routeId === "route.exports");
  assert.ok(route);
  assert.ok(route.states.some((state: string) => state.includes("Scoped background history unavailable")));

  const coverage = route.uiCoverage["scoped-unavailable"];
  assert.match(coverage.description, /distinct from empty history and capability denial/);
  assert.deepEqual(coverage.sourceRefIds, [
    "source-exports-scoped-unavailable",
    "source-exports-scoped-screen",
    "source-exports-flow-guide",
  ]);
  assert.deepEqual(coverage.proofRefIds, [
    "proof-exports-scoped-general-mounted",
    "proof-exports-scoped-export-mounted",
    "proof-exports-scoped-story-render",
  ]);

  for (const proofId of coverage.proofRefIds) {
    assert.ok(route.proofRefs.some((proof: SemanticReference) => proof.id === proofId));
  }
});

test("Acme #4521 investigation links the entry redirect, Timeline, transaction, drawer, and direct row history", () => {
  const inventory = JSON.parse(readFileSync(semanticInventoryPath, "utf8"));
  const fixture = JSON.parse(readFileSync(fixturePath, "utf8"));
  assert.deepEqual(semanticInventoryErrors(inventory, fixture, semanticSources), []);

  const missingDrawer = structuredClone(inventory);
  missingDrawer.surfaces = missingDrawer.surfaces.filter((surface: SemanticSurface) => surface.routeId !== "route.drawer");
  assert.ok(semanticInventoryErrors(missingDrawer, fixture, semanticSources).includes("missing journey route route.drawer"));

  const absentSource = structuredClone(inventory);
  absentSource.surfaces[0].sourceRefs[0].locator = "live(\"/missing\", MissingLive, :show)";
  assert.ok(semanticInventoryErrors(absentSource, fixture, semanticSources).some((error) => error.startsWith("invalid source locator")));

  const absentProof = structuredClone(inventory);
  absentProof.surfaces[0].proofRefs[0].locator = "test(\"missing proof owner\")";
  assert.ok(semanticInventoryErrors(absentProof, fixture, semanticSources).some((error) => error.startsWith("invalid proof locator")));
});

test("Coverage static story links reject missing, stale, and live-overclaiming evidence", () => {
  const inventory = JSON.parse(readFileSync(semanticInventoryPath, "utf8"));
  const fixture = JSON.parse(readFileSync(fixturePath, "utf8"));
  assert.deepEqual(semanticInventoryErrors(inventory, fixture, semanticSources), []);

  const missingCatalogLink = structuredClone(inventory);
  const catalog = missingCatalogLink.resourceDispositions.find((entry: SemanticResource) => entry.id === "resource.storybook");
  catalog.sourceRefs = catalog.sourceRefs.filter((reference: SemanticReference) => reference.id !== "operations-coverage-readiness");
  assert.ok(semanticInventoryErrors(missingCatalogLink, fixture, semanticSources)
    .includes("missing or stale Coverage Storybook catalog link"));

  const staleRenderer = structuredClone(inventory);
  const coverage = staleRenderer.surfaces.find((surface: SemanticSurface) => surface.routeId === "route.coverage");
  coverage.sourceRefs.find((reference: SemanticReference) => reference.id === "source-coverage-verdict").locator = "def stale_verdict(assigns)";
  assert.ok(semanticInventoryErrors(staleRenderer, fixture, semanticSources)
    .includes("missing or stale Coverage source locator source-coverage-verdict"));

  const staleFixture = structuredClone(inventory);
  const coverageFixture = staleFixture.surfaces.find((surface: SemanticSurface) => surface.routeId === "route.coverage");
  coverageFixture.sourceRefs.find((reference: SemanticReference) => reference.id === "source-coverage-fixture-ordinary").locator = "def stale_coverage_fixture do";
  assert.ok(semanticInventoryErrors(staleFixture, fixture, semanticSources)
    .includes("missing or stale Coverage source locator source-coverage-fixture-ordinary"));

  const overclaimedProof = structuredClone(inventory);
  const coverageProof = overclaimedProof.surfaces.find((surface: SemanticSurface) => surface.routeId === "route.coverage");
  coverageProof.proofRefs.find((reference: SemanticReference) => reference.id === "proof-coverage-story-static").limitation =
    "This proves live mounted Coverage behavior and actual host readiness.";
  assert.ok(semanticInventoryErrors(overclaimedProof, fixture, semanticSources)
    .includes("Coverage static story proof overclaims live behavior"));
});

test("ordinary #4521 selection resolves the corrected seed through one maintainer recipe", () => {
  const inventory = JSON.parse(readFileSync(semanticInventoryPath, "utf8"));
  const scenario = inventory.scenarios?.find((candidate: { id?: string }) => candidate.id === "scenario.acme-4521-investigation");
  assert.ok(scenario, "expected the ordinary #4521 investigation scenario in the semantic inventory");
  assert.equal(scenario.class, "ordinary");
  assert.equal(scenario.identity.organization.slug, "acme");
  assert.equal(scenario.identity.actor.email, "closer@acme.example.com");
  assert.equal(scenario.identity.ticket.number, 4521);
  assert.equal(scenario.identity.correlation, "walk-acme-4521-close");
  assert.equal(scenario.identity.record.table, "ticket_replies");
  assert.match(scenario.identity.record.key, /resolved from the seeded ticket_replies change at runtime/i);
  assert.match(scenario.clocks.eventTime, /2026-05-26T14:30:00Z/);
  assert.match(scenario.clocks.recordedTime, /AuditAction\.inserted_at/);
  assert.equal(scenario.selection.resetCommand, "mix demo.reset");
  assert.ok(scenario.proofRefs.some((proof: { path?: string }) => proof.path?.endsWith("demo_contract_test.exs")));

  const recipe = readFileSync(resolve(root, "examples/threadline_phoenix/DEMO-MANIFEST.md"), "utf8");
  assert.match(recipe, /scenario\.acme-4521-investigation/);
  assert.match(recipe, /record_id resolved from the seeded ticket_replies change at runtime/i);
  assert.match(recipe, /do not use stress fixtures as ordinary scenario data/i);
});

test("ordinary scenario mapping rejects missing source, proof, return, and ordinary classification links", () => {
  const inventory = JSON.parse(readFileSync(semanticInventoryPath, "utf8"));
  const fixture = JSON.parse(readFileSync(fixturePath, "utf8"));

  const missingSource = structuredClone(inventory);
  missingSource.scenarios[0].sourceRefs = [];
  assert.ok(semanticInventoryErrors(missingSource, fixture, semanticSources).some((error) => error.includes("source, fixture, and proof ownership")));

  const missingProof = structuredClone(inventory);
  missingProof.scenarios[0].proofRefs = [];
  assert.ok(semanticInventoryErrors(missingProof, fixture, semanticSources).some((error) => error.includes("source, fixture, and proof ownership")));

  const missingReturn = structuredClone(inventory);
  missingReturn.scenarios[0].proofRefs = missingReturn.scenarios[0].proofRefs.filter((proof: SemanticReference) => proof.id !== "proof-4521-return");
  assert.ok(semanticInventoryErrors(missingReturn, fixture, semanticSources).includes("Acme #4521 return-context proof owner"));

  const missingAcmeFixtureId = structuredClone(inventory);
  delete missingAcmeFixtureId.scenarios.find((candidate: SemanticScenario) => candidate.id === "scenario.acme-4521-investigation").fixtureRefs[0].id;
  assert.ok(semanticInventoryErrors(missingAcmeFixtureId, fixture, semanticSources)
    .includes("Acme #4521 source, fixture, and proof ownership is missing, blank, or duplicated"));

  const stressSubstitution = structuredClone(inventory);
  stressSubstitution.scenarios[0].class = "stress";
  assert.ok(semanticInventoryErrors(stressSubstitution, fixture, semanticSources).includes("Acme #4521 must remain ordinary selection data"));
});

test("brand crosswalk maps every approved role, asset family, and later owner without copying tokens", () => {
  const inventory = JSON.parse(readFileSync(semanticInventoryPath, "utf8"));
  const fixture = JSON.parse(readFileSync(fixturePath, "utf8"));
  assert.deepEqual(semanticInventoryErrors(inventory, fixture, semanticSources), []);

  const missingRole = structuredClone(inventory);
  missingRole.brandReferences.roles = missingRole.brandReferences.roles.filter((role: BrandRole) => role.roleId !== "artwork");
  assert.ok(semanticInventoryErrors(missingRole, fixture, semanticSources).includes("missing approved brand role artwork"));

  const missingAsset = structuredClone(inventory);
  missingAsset.brandReferences.assetFamilies = missingAsset.brandReferences.assetFamilies.filter((family: { id?: string }) => family.id !== "assets.favicon-variants");
  assert.ok(semanticInventoryErrors(missingAsset, fixture, semanticSources).includes("missing brand asset family assets.favicon-variants"));

  const wrongOwner = structuredClone(inventory);
  wrongOwner.brandReferences.roles[0].proofRefs[0].owner = "unrelated-owner.exs";
  assert.ok(semanticInventoryErrors(wrongOwner, fixture, semanticSources).includes("wrong brand proof owner body"));

  const blankBrandSourceId = structuredClone(inventory);
  blankBrandSourceId.brandReferences.roles[0].sourceRefs[0].id = " \t";
  assert.ok(semanticInventoryErrors(blankBrandSourceId, fixture, semanticSources)
    .includes("duplicate, blank, or missing brand role reference ids for body"));

  const duplicateBrandSourceId = structuredClone(inventory);
  duplicateBrandSourceId.brandReferences.roles[0].sourceRefs[1].id = duplicateBrandSourceId.brandReferences.roles[0].sourceRefs[0].id;
  assert.ok(semanticInventoryErrors(duplicateBrandSourceId, fixture, semanticSources)
    .includes("duplicate, blank, or missing brand role reference ids for body"));

  const blankBrandProofId = structuredClone(inventory);
  blankBrandProofId.brandReferences.roles[0].proofRefs[0].id = " ";
  assert.ok(semanticInventoryErrors(blankBrandProofId, fixture, semanticSources)
    .includes("duplicate, blank, or missing brand role reference ids for body"));

  const duplicateBrandProofId = structuredClone(inventory);
  duplicateBrandProofId.brandReferences.roles[0].proofRefs.push(structuredClone(duplicateBrandProofId.brandReferences.roles[0].proofRefs[0]));
  assert.ok(semanticInventoryErrors(duplicateBrandProofId, fixture, semanticSources)
    .includes("duplicate, blank, or missing brand role reference ids for body"));

  const unsafeAsset = structuredClone(inventory);
  unsafeAsset.brandReferences.assetFamilies[0].paths[0] = "brand/assets/../../mix.exs";
  assert.ok(semanticInventoryErrors(unsafeAsset, fixture, semanticSources).some((error) => error.includes("missing or unreferenced brand asset")));

  const missingCarry = structuredClone(inventory);
  missingCarry.carryDispositions = missingCarry.carryDispositions.filter((entry: CarryDisposition) => entry.id !== "seed008.screenshot-provenance");
  assert.ok(semanticInventoryErrors(missingCarry, fixture, semanticSources).includes("missing carry disposition seed008.screenshot-provenance"));
});

test("semantic contract source map excludes mutable phase directories", () => {
  assert.equal(semanticSourcePaths.some((path) => {
    const [planningDirectory, sourceGroup] = path.split("/");
    return planningDirectory === ".planning" && sourceGroup === "phases";
  }), false);
  const expectedPath = existsSync(resolve(root, archivedV148RequirementsPath))
    ? archivedV148RequirementsPath
    : activeRequirementsPath;
  assert.equal(v148RequirementsSourcePath, expectedPath);
  assert.ok(semanticSourcePaths.includes(v148RequirementsSourcePath));
  assert.ok(semanticSources[v148RequirementsSourcePath]?.includes(adm06RequirementLocator));
});

test("carry dispositions retain unresolved ADM-06 flags and local evidence limits", () => {
  const inventory = JSON.parse(readFileSync(semanticInventoryPath, "utf8"));
  const fixture = JSON.parse(readFileSync(fixturePath, "utf8"));
  assert.deepEqual(semanticInventoryErrors(inventory, fixture, semanticSources), []);
  const adm06 = inventory.carryDispositions.find((entry: CarryDisposition) => entry.id === "adm06.descriptorless-intent");
  assert.ok(adm06);
  assert.equal(adm06.status, "unresolved-flagged-unverified");
  assert.equal(adm06.disposition, "Keep spec-less autonomous recall and descriptorless flagged-unverified intent unresolved; do not invent check descriptors or silently turn the prohibition green.");
  assert.deepEqual(adm06.laterOwners, ["Independent Plan 249-04 judgment", "Phase verification"]);
  assert.ok(adm06.sourceRefs.some((reference: SemanticReference) =>
    reference.id === "carry-adm06-requirement" && reference.path === v148RequirementsSourcePath && reference.locator === adm06RequirementLocator));
  assert.ok(adm06.proofRefs.some((reference: SemanticReference) =>
    reference.kind === "existing-inventory-contract-owner" && reference.owner === "operator-route-evidence.test.ts"));

  const scope = inventory.carryDispositions.find((entry: CarryDisposition) => entry.id === "proof-scope.local-only");
  assert.ok(scope);
  assert.equal(scope.status, "scope-limited");
  assert.deepEqual(scope.laterOwners, ["Phase verification", "Phase 253 release readiness"]);
  assert.match(scope.disposition, /canonical\/full-repeat\/browser\/hosted\/release completion remains unclaimed/);
});

test("named scenarios reject missing state links, duplicate-label identities, unsafe paths, and wrong proof owners", () => {
  const inventory = JSON.parse(readFileSync(semanticInventoryPath, "utf8"));
  const fixture = JSON.parse(readFileSync(fixturePath, "utf8"));

  const missingScenario = structuredClone(inventory);
  missingScenario.scenarios = missingScenario.scenarios.filter((candidate: SemanticScenario) => candidate.id !== "scenario.state-empty");
  assert.ok(semanticInventoryErrors(missingScenario, fixture, semanticSources).includes("missing named scenario scenario.state-empty"));

  const missingScenarioFixtureId = structuredClone(inventory);
  const emptyFixtureScenario = missingScenarioFixtureId.scenarios.find((candidate: SemanticScenario) => candidate.id === "scenario.state-empty");
  delete emptyFixtureScenario.fixtureRefs[0].id;
  assert.ok(semanticInventoryErrors(missingScenarioFixtureId, fixture, semanticSources)
    .includes("duplicate, blank, or missing scenario reference ids for scenario.state-empty"));

  const duplicateScenarioFixtureId = structuredClone(inventory);
  const duplicateFixtureScenario = duplicateScenarioFixtureId.scenarios.find((candidate: SemanticScenario) => candidate.id === "scenario.state-empty");
  duplicateFixtureScenario.fixtureRefs.push(structuredClone(duplicateFixtureScenario.fixtureRefs[0]));
  assert.ok(semanticInventoryErrors(duplicateScenarioFixtureId, fixture, semanticSources)
    .includes("duplicate, blank, or missing scenario reference ids for scenario.state-empty"));

  const changedStressClass = structuredClone(inventory);
  const emptyScenario = changedStressClass.scenarios.find((candidate: SemanticScenario) => candidate.id === "scenario.state-empty");
  emptyScenario.class = "boundary";
  delete emptyScenario.ordinaryBaseline;
  assert.ok(semanticInventoryErrors(changedStressClass, fixture, semanticSources)
    .includes("incorrect class for scenario.state-empty: expected stress"));

  const missingState = structuredClone(inventory);
  delete missingState.scenarios[0].stateCriteria.empty;
  assert.ok(semanticInventoryErrors(missingState, fixture, semanticSources).includes("missing U2 criteria for scenario.acme-4521-investigation"));

  const repeatedIdentity = structuredClone(inventory);
  repeatedIdentity.scenarios.find((candidate: SemanticScenario) => candidate.id === "scenario.state-duplicate-labels").duplicateLabelExamples[1].identity = "imported_reply(1)";
  assert.ok(semanticInventoryErrors(repeatedIdentity, fixture, semanticSources).includes("duplicate-label fixture identities are not distinct"));

  const unsafePath = structuredClone(inventory);
  unsafePath.scenarios.find((candidate: SemanticScenario) => candidate.id === "scenario.state-empty").sourceRefs[0].path = "../mix.exs";
  assert.ok(semanticInventoryErrors(unsafePath, fixture, semanticSources).some((error) => error.includes("invalid named scenario reference")));

  const wrongOwner = structuredClone(inventory);
  wrongOwner.scenarios.find((candidate: SemanticScenario) => candidate.id === "scenario.state-empty").proofRefs[0].owner = "unrelated-owner.exs";
  assert.ok(semanticInventoryErrors(wrongOwner, fixture, semanticSources).includes("wrong or incomplete scenario proof owner for scenario.state-empty"));

  const missingBaseline = structuredClone(inventory);
  const missingBaselineScenario = missingBaseline.scenarios.find((candidate: SemanticScenario) => candidate.id === "scenario.state-empty");
  delete missingBaselineScenario.ordinaryBaseline;
  missingBaselineScenario.sourceRefs = missingBaselineScenario.sourceRefs.filter((reference: SemanticReference) => reference.id !== "baseline-ordinary-4521");
  missingBaselineScenario.proofRefs = missingBaselineScenario.proofRefs.filter((reference: SemanticReference) => reference.id !== "baseline-proof-ordinary-4521");
  missingBaselineScenario.stateCriteria.populated = {
    status: "not_applicable",
    reason: "The populated view is covered by this stress fixture's linked source and proof.",
    sourceRefIds: ["src.state-empty.1"],
    proofRefIds: ["proof.state-empty.1"],
  };
  assert.ok(semanticInventoryErrors(missingBaseline, fixture, semanticSources).includes("missing ordinary comparison baseline for scenario.state-empty"));

  const contradictoryPopulated = structuredClone(inventory);
  const contradictoryScenario = contradictoryPopulated.scenarios.find((candidate: SemanticScenario) => candidate.id === "scenario.state-empty");
  contradictoryScenario.stateCriteria.populated = {
    status: "not_applicable",
    reason: "The populated view is covered by this stress fixture's linked source and proof.",
    sourceRefIds: ["src.state-empty.1"],
    proofRefIds: ["proof.state-empty.1"],
  };
  assert.ok(semanticInventoryErrors(contradictoryPopulated, fixture, semanticSources).includes("stress populated state does not map ordinary comparison baseline for scenario.state-empty"));
});

test("all independently declared operator routes and HTTP seams have semantic identities", () => {
  const inventory = JSON.parse(readFileSync(semanticInventoryPath, "utf8"));
  const fixture = JSON.parse(readFileSync(fixturePath, "utf8"));
  const liveIds = fixture.routes.map((route: { id: string }) => route.id);
  const declaredHttp = [
    ...[...router.matchAll(/\bpost\("(\/theme)"/g)].map((match) => `POST ${match[1]}`),
    ...[...router.matchAll(/\bget\("(\/(?:changes\.(?:csv|json|ndjson)|download\/:job_id))"/g)].map((match) => `GET ${match[1]}`),
  ].sort();
  const fixtureHttp = fixture.items
    .filter((item: { kind: string }) => item.kind === "seam")
    .map((item: { label: string }) => item.label)
    .sort();
  assert.deepEqual(fixtureHttp, declaredHttp);

  const expectedIds = [
    ...liveIds,
    ...fixture.items.filter((item: { kind: string }) => item.kind === "seam").map((item: { id: string }) => item.id),
  ].sort();
  assert.equal(expectedIds.length, 16);
  assert.deepEqual(inventory.surfaces.map((surface: { id: string }) => surface.id).sort(), expectedIds);
  assert.deepEqual(
    inventory.surfaces.filter((surface: SemanticSurface) => surface.surfaceType === "http")
      .map((surface: SemanticSurface) => `${surface.http?.method} ${surface.http?.path}`).sort(),
    declaredHttp,
  );
});

test("semantic identities and source ownership survive reordered declarations; malformed mappings fail", () => {
  const inventory = JSON.parse(readFileSync(semanticInventoryPath, "utf8"));
  const fixture = JSON.parse(readFileSync(fixturePath, "utf8"));
  const reorderedInventory = structuredClone(inventory);
  const reorderedFixture = structuredClone(fixture);
  reorderedInventory.surfaces.reverse();
  reorderedFixture.routes.reverse();
  reorderedFixture.items.reverse();
  assert.deepEqual(semanticInventoryErrors(reorderedInventory, reorderedFixture, semanticSources), []);

  const duplicate = structuredClone(inventory);
  duplicate.surfaces.push(structuredClone(duplicate.surfaces[0]));
  assert.ok(semanticInventoryErrors(duplicate, fixture, semanticSources).includes("duplicate route identity"));

  const missing = structuredClone(inventory);
  missing.surfaces = missing.surfaces.filter((surface: SemanticSurface) => surface.routeId !== "route.actor");
  assert.ok(semanticInventoryErrors(missing, fixture, semanticSources).includes("missing structural identity route.actor"));

  const invalidRenderer = structuredClone(inventory);
  invalidRenderer.surfaces[0].renderer.locator = "defmodule Missing.Renderer";
  assert.ok(semanticInventoryErrors(invalidRenderer, fixture, semanticSources).some((error) => error.startsWith("invalid source locator")));

  const wrongAccess = structuredClone(inventory);
  wrongAccess.surfaces.find((surface: SemanticSurface) => surface.routeId === "route.actor").access.supportDisposition = "admin_only";
  assert.ok(semanticInventoryErrors(wrongAccess, fixture, semanticSources).includes("unexpected support disposition for route.actor"));

  const missingU1 = structuredClone(inventory);
  delete missingU1.surfaces[0].uiCoverage.populated;
  assert.ok(semanticInventoryErrors(missingU1, fixture, semanticSources).includes("missing U1 state coverage for route.home"));

  const missingScopedExportState = structuredClone(inventory);
  delete missingScopedExportState.surfaces.find((surface: SemanticSurface) => surface.routeId === "route.exports")
    .uiCoverage["scoped-unavailable"];
  assert.ok(
    semanticInventoryErrors(missingScopedExportState, fixture, semanticSources)
      .includes("missing route-specific state coverage for route.exports"),
  );

  const missingResourceOwner = structuredClone(inventory);
  missingResourceOwner.resourceDispositions[0].sourceRefs[0].locator = "missing brand asset owner";
  assert.ok(semanticInventoryErrors(missingResourceOwner, fixture, semanticSources).some((error) => error.startsWith("invalid resource locator")));

  const homeOnlyTransactionState = structuredClone(inventory);
  homeOnlyTransactionState.surfaces.find((surface: SemanticSurface) => surface.routeId === "route.transaction").uiCoverage.empty.description =
    "No result state and validation feedback on the Home lookup.";
  assert.ok(semanticInventoryErrors(homeOnlyTransactionState, fixture, semanticSources).includes("Home-only U1 state description for route.transaction empty"));

  const wrongTransactionReadOwner = structuredClone(inventory);
  wrongTransactionReadOwner.surfaces.find((surface: SemanticSurface) => surface.routeId === "route.transaction")
    .sourceRefs.find((reference: SemanticReference) => reference.id === "source-txn-mount").locator = "handle_params(params, uri, socket) do";
  assert.ok(semanticInventoryErrors(wrongTransactionReadOwner, fixture, semanticSources)
    .includes("incorrect route-specific U1 source locator for route.transaction loading source-txn-mount"));

  const missingTransactionIdentityProof = structuredClone(inventory);
  const populatedTransaction = missingTransactionIdentityProof.surfaces
    .find((surface: SemanticSurface) => surface.routeId === "route.transaction").uiCoverage.populated;
  populatedTransaction.proofRefIds = populatedTransaction.proofRefIds.filter((id: string) => id !== "proof-txn-state-identity");
  assert.ok(semanticInventoryErrors(missingTransactionIdentityProof, fixture, semanticSources)
    .includes("missing route-specific U1 source/proof owner for route.transaction populated"));

  const falseTransactionPagination = structuredClone(inventory);
  falseTransactionPagination.surfaces.find((surface: SemanticSurface) => surface.routeId === "route.transaction")
    .actions.push("Load older or newer transaction changes");
  assert.ok(semanticInventoryErrors(falseTransactionPagination, fixture, semanticSources)
    .includes("unsupported transaction change pagination claim"));
});


test("Retention preview mapping rejects a stale changed-control source anchor", () => {
  const inventory = JSON.parse(readFileSync(semanticInventoryPath, "utf8"));
  const fixture = JSON.parse(readFileSync(fixturePath, "utf8"));
  assert.deepEqual(semanticInventoryErrors(inventory, fixture, semanticSources), []);
  const retention = inventory.surfaces.find((surface: SemanticSurface) => surface.routeId === "route.retention");
  const preview = retention.sourceRefs.find((reference: SemanticReference) => reference.id === "source-retention-preview");
  assert.ok(preview, "Retention preview must map its actual event owner");
  const changedSources = { ...semanticSources, [preview.path]: semanticSources[preview.path].replace(preview.locator, 'handle_event("obsolete_preview", _params, socket) do') };
  assert.ok(semanticInventoryErrors(inventory, fixture, changedSources).some((error) => error === `invalid source locator ${preview.path}#${preview.locator}`));
});
