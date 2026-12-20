import { createHash, randomUUID } from "node:crypto";
import {
  appendFileSync,
  existsSync,
  lstatSync,
  mkdirSync,
  readFileSync,
  realpathSync,
  writeFileSync,
} from "node:fs";
import { execFileSync } from "node:child_process";
import { dirname, isAbsolute, join, relative, resolve, sep } from "node:path";
import { fileURLToPath } from "node:url";
import { createRequire } from "node:module";
import { chromium, type Browser, type BrowserContext, type Locator, type Page, type TestInfo } from "@playwright/test";
import {
  atomicWriteFile,
  resolveContainedPath,
} from "./operator-surface-paths.js";
import { assertNoCanaryLeak } from "./operator-evidence-manifest.js";
import { installControlledClipboard, login } from "./operator-browser-evidence.js";
import { setAndReadTabZoom, withIsolatedZoomContext, type TabZoomObservation } from "./operator-tab-zoom.js";

const repoRoot = resolve(dirname(fileURLToPath(import.meta.url)), "../../../..");
const canary = "synthetic-secret-canary-239-6f71";
const expectedAction = "ticket_replied_and_closed";
const expectedCorrelation = "walk-acme-4521-close";
const expectedDatabase = "threadline_phoenix_testp250pair";
const expectedPartition = "p250pair";
const expectedSystemId = "7706932079119234489";
const mountedDatabase = "threadline_phoenix_testthreadline256pair";
const mountedPartition = "threadline256pair";
const mountedCaptureIds = [
  "home-dark", "home-light", "transaction-dark", "transaction-light",
  "ticket-prior-dark", "ticket-prior-light", "reply-history-dark", "reply-history-light",
  "row-history-dark", "row-history-light", "timeline-restored-dark", "timeline-restored-light",
] as const;
const mountedInstrumentationFiles = [
  "e2e/tests/operator-earned-flows.spec.ts",
  "e2e/tests/operator-storybook.spec.ts",
  "e2e/support/operator-investigation-pair.ts",
  "e2e/support/operator-investigation-pair.test.ts",
  "e2e/support/operator-tab-zoom.ts",
  "e2e/support/operator-browser-evidence.ts",
  "e2e/playwright.config.ts",
];
const mountedFixtureFiles = [
  "DEMO-MANIFEST.md",
  "lib/threadline_phoenix/demo/manifest.ex",
  "lib/threadline_phoenix/demo/seed/anchors.ex",
  "lib/threadline_phoenix_web/router.ex",
  "test/threadline_phoenix/demo_contract_test.exs",
  "lib/threadline_phoenix_web/storybook/fixtures.ex",
  "storybook/patterns/acme_4521_transaction.story.exs",
];
const forbiddenAppPorts = new Set([5432, 60025]);
const digestPattern = /^[a-f0-9]{64}$/;

const styleFiles = [
"01_tokens.css", "02_base_shell.css", "03_page_home.css", "04a_controls_fields.css", "04b_controls_buttons.css", "04c_controls_date_picker.css", "05_feedback.css", "06a_layout_primitives.css", "06b_layout_tables.css", "07a_find_primitives.css", "07b_detail_panels.css", "08a_overlays.css", "08b_feedback_motion.css", "09_responsive.css"
];
const embeddedFonts = [
  ["Threadline Familjen Grotesk", "400 700", "FamiljenGrotesk-normal-400-700.woff2"],
  ["Threadline Geist", "400 700", "Geist-normal-400-700.woff2"],
  ["Threadline IBM Plex Mono", "400", "IBMPlexMono-normal-400.woff2"],
  ["Threadline IBM Plex Mono", "500", "IBMPlexMono-normal-500.woff2"],
] as const;
const legacyEmbeddedFonts = [
  ["Geist", 400, "geist-400.woff2"], ["Geist", 500, "geist-500.woff2"],
  ["Geist", 600, "geist-600.woff2"], ["IBM Plex Mono", 400, "ibm-plex-mono-400.woff2"],
  ["IBM Plex Mono", 500, "ibm-plex-mono-500.woff2"],
] as const;
const productionSources = [
  "lib/threadline/operator_surface/live/timeline_live.ex",
  "lib/threadline/operator_surface/live/timeline_live/changes.ex",
  "lib/threadline/operator_surface/live/transaction_live.ex",
  "lib/threadline/operator_surface/live/row_history_component.ex",
  "lib/threadline/operator_surface/live/row_history_live.ex",
  "lib/threadline/operator_surface/components/surface_header.ex",
  "lib/threadline/operator_surface/components/logo.ex",
  "lib/threadline/operator_surface/presentation.ex",
  "lib/threadline/operator_surface/ui/data.ex",
  "lib/threadline/operator_surface/ui/display.ex",
  "lib/threadline/operator_surface/style.ex",
  "lib/threadline/operator_surface/fonts.ex",
  "lib/threadline/operator_surface/script.ex",
  "lib/threadline/operator_surface/components/icon.ex",
  ...styleFiles.map((file) => `lib/threadline/operator_surface/style/${file}`),
  ...legacyEmbeddedFonts.map(([, , file]) => `priv/fonts/${file}`),
  "brand/assets/logo/threadline-lockup-dark.svg",
  "brand/assets/logo/threadline-lockup-light.svg",
  "brand/assets/icon/favicon.svg",
  "brand/assets/fonts/web/FamiljenGrotesk-normal-400-700.woff2",
  "brand/assets/fonts/web/Geist-normal-400-700.woff2",
  "brand/assets/fonts/web/IBMPlexMono-normal-400.woff2",
  "brand/assets/fonts/web/IBMPlexMono-normal-500.woff2",
];
const mountedProductionSources = [
  ...productionSources,
  "lib/threadline/operator_surface/live/start_live.ex",
  "lib/threadline/operator_surface/ui/page.ex",
];

type Materialization = {
  readonly sha256: string;
  readonly history_sha256?: string;
  readonly history_change_count?: number;
  readonly snapshot: {
    readonly database: string;
    readonly actions: readonly Record<string, unknown>[];
    readonly transactions: readonly Record<string, unknown>[];
    readonly changes: readonly Record<string, unknown>[];
    readonly ticket_row_hashes: readonly { id: string; sha256: string }[];
    readonly reply_row_hashes: readonly { id: string; sha256: string }[];
  };
  readonly method?: string;
};
type AppReceipt = {
  readonly checkout: string;
  readonly database: string;
  readonly db_host: string;
  readonly db_port: number;
  readonly pair_partition: string;
  readonly pg_system_id: string;
  readonly pid: number;
  readonly port: number;
  readonly source_head: string;
  readonly launched_source: SourceIdentity;
  readonly launched_source_extras?: SourceIdentity;
  readonly launched_source_observed_at: string;
  readonly status: string;
  readonly url: string;
  readonly materialization: string;
  readonly instrumentation_source?: SourceIdentity;
  readonly fixture_source?: SourceIdentity;
};

export type InvestigationJourney = {
  readonly timelineUrl: string;
  readonly actionId: string;
  readonly transactionId: string;
  readonly changeIds: readonly string[];
  readonly replyId: string;
  readonly ticketId: string;
  readonly actorId: string;
  readonly eventTime: string;
  readonly actionInsertedAt: string;
  readonly copyValue: string;
  readonly copyStatus: string;
  readonly keyboardActivation: boolean;
  readonly filtersRestored: boolean;
  readonly navigationMode?: "legacy-before" | "strict-after";
  readonly copyContext?: "timeline" | "transaction-history";
  readonly returnMode?: "browser-back" | "ui-links";
};

type AssetIdentity = { readonly sha256: string; readonly bytes?: number };
export type SourceIdentity = { readonly files: Readonly<Record<string, AssetIdentity>> };
type ServedAssetIdentity = {
  readonly stylesheetSha256: string;
  readonly fontFaceCount: number;
  readonly fonts: Readonly<Record<string, AssetIdentity>>;
  readonly fontFaces: readonly { readonly family: string; readonly weight: string; readonly file: string }[];
  readonly inlineScriptSha256: string | null;
  readonly svgCount: number;
  readonly svgMarkupSha256: string;
};
type BrowserCondition = {
  readonly project: string;
  readonly browser: string;
  readonly playwright: string;
  readonly viewport: { readonly width: number; readonly height: number; readonly dpr: number };
  readonly preference: string;
  readonly mountedTheme: string;
  readonly effectiveTheme: string;
  readonly systemScheme: string;
  readonly reducedMotion: boolean;
  readonly browserZoom: "unverified" | 1 | 2;
  readonly zoomObservation?: TabZoomObservation;
};
type MeasuredRegion = {
  readonly selector: string;
  readonly rect: { readonly x: number; readonly y: number; readonly width: number; readonly height: number };
  readonly coordinateSpace: "viewport-css-px";
  readonly scale: "css";
  readonly scroll: { readonly x: number; readonly y: number };
  readonly image: { readonly width: number; readonly height: number };
  readonly clipping: { readonly ancestorSelector: string; readonly overflowX: string; readonly overflowY: string };
};
export type InvestigationCapture = {
  readonly id: string;
  readonly route: string;
  readonly state: string;
  readonly condition: BrowserCondition;
  readonly shell: AssetIdentity & { readonly file: string };
  readonly content: AssetIdentity & { readonly file: string };
  readonly observation: AssetIdentity & { readonly file: string };
  readonly assets: ServedAssetIdentity;
  readonly regions?: {
    readonly shell: MeasuredRegion;
    readonly content: MeasuredRegion;
    readonly screenshotMasks: readonly string[];
  };
};
type CaptureSession = {
  readonly root: string;
  readonly half: "before" | "after";
  readonly candidateId?: string;
  readonly canonical: boolean;
  readonly pairId: string;
  readonly capturedAt: string;
  readonly relativeDir: string;
  readonly outputFile: string;
  readonly receipt: AppReceipt;
  readonly live: Awaited<ReturnType<typeof assertLivePair>>;
  readonly materialization: LiveMaterialization;
  readonly captures: InvestigationCapture[];
};
const captureSessions = new WeakMap<TestInfo, CaptureSession>();
export type InvestigationHalf = {
  readonly schemaVersion: 1 | 2;
  readonly contract?: "mounted-256";
  readonly half: "before" | "after";
  readonly capturedAt: string;
  readonly canonical: boolean;
  readonly candidateId?: string;
  readonly pairId: string;
  readonly materializationSha256: string;
  readonly historySha256?: string;
  readonly historyChangeCount?: number;
  readonly selected: {
    readonly database: string;
    readonly partition: string;
    readonly httpPort: number;
    readonly actionId: string;
    readonly actionName: string;
    readonly transactionId: string;
    readonly changeIds: readonly string[];
    readonly replyId: string;
    readonly ticketId: string;
    readonly actorId: string;
    readonly eventTime: string;
    readonly actionInsertedAt: string;
  };
  readonly server: {
    readonly pid: number;
    readonly port: number;
    readonly sourceHeadAtStart: string;
    readonly servingSource: SourceIdentity;
  };
  readonly testSource: SourceIdentity;
  readonly additionalRuntimeSources?: { readonly launched: SourceIdentity; readonly serving: SourceIdentity; readonly test: SourceIdentity };
  readonly browser: { readonly project: string; readonly version: string; readonly playwright: string };
  readonly journey: InvestigationJourney;
  readonly captures: readonly InvestigationCapture[];
  readonly instrumentationSource?: SourceIdentity;
  readonly fixtureSource?: SourceIdentity;
  readonly app?: { readonly pid: number; readonly url: string; readonly checkout: string; readonly cwd: string; readonly dbHost: string; readonly dbPort: number; readonly pgSystemId: string };
};

const sha256 = (value: string | Uint8Array) => createHash("sha256").update(value).digest("hex");

export function mountedInlineScriptDigest(value: string | null): string {
  return value === null ? sha256("") : value;
}
const now = () => new Date().toISOString();
const require = createRequire(import.meta.url);
const playwrightVersion = () => require("@playwright/test/package.json").version as string;

export const mountedPairValidatorBaseline = {
  path: "e2e/support/operator-investigation-pair.ts",
  sha256: "b0ce55edc6e47cd0521b86d1734b55746269e39e356da4a29efe96aa5c590aa1",
  bytes: 142_890,
} as const;

function pairRoot(): string {
  const value = process.env.THREADLINE_PHASE250_PAIR_ROOT;
  if (!value || !isAbsolute(value) || !existsSync(value)) throw new Error("Missing durable absolute THREADLINE_PHASE250_PAIR_ROOT");
  const root = realpathSync(value);
  const worktree = realpathSync(repoRoot);
  if (root === worktree || root.startsWith(`${worktree}${sep}`) || worktree.startsWith(`${root}${sep}`)) {
    throw new Error("The Phase250 pair root must stay outside disposable source checkouts");
  }
  return root;
}

function appReceiptPath(root = pairRoot()): string {
  return process.env.THREADLINE_INVESTIGATION_PAIR_CONTRACT === "mounted-256"
    ? resolve(root, "mounted-app.json")
    : resolve(dirname(root), "threadline-250-app.json");
}

function materializationPath(root = pairRoot()): string {
  return resolve(root, "materialization.json");
}

function readJson<T>(path: string): T {
  return JSON.parse(readFileSync(path, "utf8")) as T;
}

export function readInvestigationMaterialization(): Materialization {
  const value = readJson<Materialization>(materializationPath());
  if (process.env.THREADLINE_INVESTIGATION_PAIR_CONTRACT === "mounted-256") assertMountedMaterialization(value);
  else assertMaterialization(value);
  return value;
}

function assertMountedMaterialization(value: Materialization): void {
  if (value.snapshot.database !== mountedDatabase || value.snapshot.actions.length !== 1 ||
      value.snapshot.transactions.length !== 1 || value.snapshot.changes.length !== 2 ||
      !validDigest(value.history_sha256) || !Number.isInteger(value.history_change_count) || value.history_change_count! < 3) {
    throw new Error("mounted-256 materialization must bind one seeded action, transaction, two changes and complete history");
  }
  const [action] = value.snapshot.actions as Array<Record<string, any>>;
  const [transaction] = value.snapshot.transactions as Array<Record<string, any>>;
  const byTable = new Map(value.snapshot.changes.map((change: any) => [change.table_name, change]));
  const reply: any = byTable.get("ticket_replies");
  const ticket: any = byTable.get("tickets");
  if (action.name !== expectedAction || action.correlation_id !== expectedCorrelation || action.actor_ref?.type !== "user" ||
      !action.id || !action.actor_ref?.id || !Number.isFinite(Date.parse(action.inserted_at)) ||
      transaction.action_id !== action.id || transaction.actor_ref?.id !== action.actor_ref.id || !transaction.id ||
      !Number.isFinite(Date.parse(transaction.occurred_at)) || Date.parse(action.inserted_at) === Date.parse(transaction.occurred_at) ||
      !reply || !ticket || reply.op !== "insert" || ticket.op !== "update" ||
      reply.transaction_id !== transaction.id || ticket.transaction_id !== transaction.id ||
      reply.data_after?.body !== "Thanks — we're closing this out." || reply.data_after?.internal_note_body !== "[REDACTED]" ||
      ticket.data_after?.number !== 4521 || ticket.data_after?.status !== "closed" ||
      ticket.data_after?.closed_at !== "2026-05-26T14:30:00" ||
      new Set(value.snapshot.changes.map((change: any) => change.id)).size !== 2 ||
      !value.snapshot.ticket_row_hashes.some((row) => row.id === ticket.table_pk?.id && validDigest(row.sha256)) ||
      !value.snapshot.reply_row_hashes.some((row) => row.id === reply.table_pk?.id && validDigest(row.sha256)) ||
      !validDigest(value.sha256) || JSON.stringify(value).includes(canary)) {
    throw new Error("mounted-256 materialization does not match the safe Acme #4521 seeded evidence");
  }
}

function assertMaterialization(value: Materialization): void {
  if (value.snapshot.database !== expectedDatabase || value.snapshot.actions.length !== 1 ||
      value.snapshot.transactions.length !== 1 || value.snapshot.changes.length !== 2) {
    throw new Error("Pair materialization must contain one selected action, transaction and two changes in its owned database");
  }
  const [action] = value.snapshot.actions as Array<Record<string, any>>;
  const [transaction] = value.snapshot.transactions as Array<Record<string, any>>;
  const actionTime = Date.parse(action.inserted_at);
  const eventTime = Date.parse(transaction.occurred_at);
  if (action.name !== expectedAction || action.correlation_id !== expectedCorrelation || action.actor_ref?.type !== "user" ||
      !action.id || !action.actor_ref?.id || !Number.isFinite(actionTime) || !Number.isFinite(eventTime) || actionTime === eventTime ||
      transaction.action_id !== action.id || transaction.actor_ref?.id !== action.actor_ref?.id || !transaction.id) {
    throw new Error("Pair materialization does not identify the selected Acme close action and transaction");
  }
  const byTable = new Map(value.snapshot.changes.map((change: any) => [change.table_name, change]));
  const reply: any = byTable.get("ticket_replies");
  const ticket: any = byTable.get("tickets");
  if (!reply || !ticket || reply.op !== "insert" || ticket.op !== "update" || reply.transaction_id !== transaction.id || ticket.transaction_id !== transaction.id ||
      !reply.id || !ticket.id || reply.table_pk?.id !== reply.data_after?.id || ticket.table_pk?.id !== ticket.data_after?.id ||
      reply.captured_at !== transaction.occurred_at || ticket.captured_at !== transaction.occurred_at ||
      reply.data_after?.body !== "Thanks — we're closing this out." || reply.data_after?.internal_note_body !== "[REDACTED]" ||
      ticket.data_after?.number !== 4521 || ticket.data_after?.status !== "closed" ||
      ticket.data_after?.closed_at !== "2026-05-26T14:30:00") {
    throw new Error("Pair materialization is missing the expected redacted reply or ticket close state");
  }
  const changeIds = value.snapshot.changes.map((change: any) => change.id);
  const validRowHashes = (rows: readonly { id: string; sha256: string }[], id: string) =>
    rows.length === 1 && rows[0]?.id === id && digestPattern.test(rows[0].sha256);
  if (new Set(changeIds).size !== 2 ||
      !validRowHashes(value.snapshot.ticket_row_hashes, ticket.table_pk.id) ||
      !validRowHashes(value.snapshot.reply_row_hashes, reply.table_pk.id)) {
    throw new Error("Pair materialization is missing unique changes or the selected subject-row fingerprints");
  }
  const serialized = JSON.stringify(value);
  if (serialized.includes(canary) || !/^[a-f0-9]{64}$/.test(value.sha256)) {
    throw new Error("Pair materialization is malformed or exposes the seeded secret canary");
  }
}

function readAppReceipt(): AppReceipt {
  const receipt = readJson<AppReceipt>(appReceiptPath());
  if (process.env.THREADLINE_INVESTIGATION_PAIR_CONTRACT === "mounted-256") {
    const root = pairRoot();
    if (receipt.status !== "ready" || receipt.database !== mountedDatabase || receipt.pair_partition !== mountedPartition ||
        receipt.db_port !== Number(process.env.THREADLINE_OWNED_DB_PORT) || receipt.db_host !== "127.0.0.1" ||
        !/^[0-9]+$/.test(receipt.pg_system_id) || !Number.isInteger(receipt.pid) || receipt.pid <= 0 ||
        !Number.isInteger(receipt.port) || receipt.port < 1 || receipt.port > 65535 || forbiddenAppPorts.has(receipt.port) ||
        receipt.url !== `http://127.0.0.1:${receipt.port}` || process.env.THREADLINE_INVESTIGATION_APP_URL !== receipt.url ||
        Number(process.env.THREADLINE_INVESTIGATION_APP_PID) !== receipt.pid || receipt.materialization !== materializationPath(root) ||
        !/^[a-f0-9]{40}$/.test(receipt.source_head) || !validMountedProductionIdentity(receipt.launched_source) ||
        !validSourceIdentity(receipt.instrumentation_source) || !validSourceIdentity(receipt.fixture_source) ||
        !Number.isFinite(Date.parse(receipt.launched_source_observed_at))) {
      throw new Error("mounted-256 app receipt does not match the task-owned listener, DB partition and current source contract");
    }
    return receipt;
  }
  if (receipt.status !== "ready" || receipt.database !== expectedDatabase || receipt.pair_partition !== expectedPartition ||
      !Number.isInteger(receipt.port) || receipt.port < 1 || receipt.port > 65535 || forbiddenAppPorts.has(receipt.port) ||
      receipt.db_port !== 60025 || receipt.db_host !== "127.0.0.1" || receipt.pg_system_id !== expectedSystemId ||
      receipt.url !== `http://127.0.0.1:${receipt.port}` || receipt.materialization !== materializationPath() ||
      !/^[a-f0-9]{40}$/.test(receipt.source_head) || !validSourceIdentity(receipt.launched_source, true) ||
      !Number.isFinite(Date.parse(receipt.launched_source_observed_at))) {
    throw new Error("Parent app receipt does not match the preserved pair service identity");
  }
  return receipt;
}

export function sourceIdentity(root: string): SourceIdentity {
  const files: Record<string, AssetIdentity> = {};
  for (const path of productionSources) {
    const bytes = readFileSync(resolve(root, path));
    files[path] = { sha256: sha256(bytes), bytes: bytes.byteLength };
  }
  return { files };
}

function mountedSourceIdentity(root: string, files: readonly string[]): SourceIdentity {
  const identities: Record<string, AssetIdentity> = {};
  for (const path of files) {
    const fullPath = resolve(root, path);
    const stat = lstatSync(fullPath);
    if (!stat.isFile() || stat.isSymbolicLink()) throw new Error(`Mounted source must be a regular file: ${path}`);
    const bytes = readFileSync(fullPath);
    identities[path] = { sha256: sha256(bytes), bytes: bytes.byteLength };
  }
  return { files: identities };
}

function mountedInstrumentationIdentity(exampleRoot: string): SourceIdentity {
  return mountedSourceIdentity(exampleRoot, mountedInstrumentationFiles);
}

function mountedFixtureIdentity(exampleRoot: string): SourceIdentity {
  return mountedSourceIdentity(exampleRoot, mountedFixtureFiles);
}

function mountedProductionIdentity(root: string): SourceIdentity {
  return mountedSourceIdentity(root, mountedProductionSources);
}

function validMountedProductionIdentity(value: any): boolean {
  return validSourceIdentity(value) &&
    JSON.stringify(Object.keys(value.files).sort()) === JSON.stringify([...mountedProductionSources].sort());
}

const additionalRuntimePath = "lib/threadline/operator_surface/live/timeline_live/helpers.ex";

export function additionalSourceIdentity(root: string): SourceIdentity {
  const file = resolve(root, additionalRuntimePath);
  const stat = lstatSync(file);
  if (!stat.isFile() || stat.isSymbolicLink()) throw new Error("Additional runtime source must be a regular helper file");
  const bytes = readFileSync(file);
  return { files: { [additionalRuntimePath]: { sha256: sha256(bytes), bytes: bytes.byteLength } } };
}

export function assertAdditionalSourceFreshness(
  launched: SourceIdentity | undefined, serving: SourceIdentity, test: SourceIdentity,
): void {
  for (const source of [launched, serving, test]) {
    if (!validSourceIdentity(source) || JSON.stringify(Object.keys(source!.files)) !== JSON.stringify([additionalRuntimePath])) {
      throw new Error("Additional runtime provenance requires the actual startup helper inventory");
    }
  }
  if (!sameSource(launched!, serving) || !sameSource(launched!, test)) {
    throw new Error("Additional runtime helper differs between startup, serving and test source");
  }
}

function currentAdditionalSources(receipt: AppReceipt) {
  const serving = additionalSourceIdentity(receipt.checkout);
  const test = additionalSourceIdentity(repoRoot);
  assertAdditionalSourceFreshness(receipt.launched_source_extras, serving, test);
  return { launched: receipt.launched_source_extras!, serving, test };
}

function assertMountedSourceFreshness(launched: SourceIdentity, serving: SourceIdentity, test: SourceIdentity): void {
  if (!validMountedProductionIdentity(launched) || !validMountedProductionIdentity(serving) || !validMountedProductionIdentity(test)) {
    throw new Error("mounted-256 launch, serving and test source identities must include StartLive and Page");
  }
  if (!sameSource(launched, serving) || !sameSource(launched, test)) {
    throw new Error("mounted-256 launch, serving and test production sources differ");
  }
}

function sameSource(left: SourceIdentity, right: SourceIdentity): boolean {
  const leftFiles = Object.keys(left.files).sort();
  const rightFiles = Object.keys(right.files).sort();
  return JSON.stringify(leftFiles) === JSON.stringify(rightFiles) &&
    leftFiles.every((path) => left.files[path]?.sha256 === right.files[path]?.sha256 && left.files[path]?.bytes === right.files[path]?.bytes);
}

type MountedAppIdentity = NonNullable<InvestigationHalf["app"]> & { readonly port: number };

function isMountedLoopbackApp(app: MountedAppIdentity): boolean {
  try {
    const url = new URL(app.url);
    return url.protocol === "http:" && url.hostname === "127.0.0.1" && url.origin === app.url &&
      Number(url.port) === app.port && Number.isInteger(app.port) && app.port > 0 &&
      app.dbHost === "127.0.0.1" && Number.isInteger(app.dbPort) && app.dbPort > 0 &&
      /^\d+$/.test(app.pgSystemId);
  } catch {
    return false;
  }
}

export function sameMountedAppIdentity(left: MountedAppIdentity, right: MountedAppIdentity): boolean {
  return isMountedLoopbackApp(left) && isMountedLoopbackApp(right) &&
    left.url === right.url && left.port === right.port && left.dbHost === right.dbHost &&
    left.dbPort === right.dbPort && left.pgSystemId === right.pgSystemId;
}

export function sameMountedInstrumentation(left: SourceIdentity, right: SourceIdentity): boolean {
  if (sameSource(left, right)) return true;
  const paths = Object.keys(left.files).sort();
  if (JSON.stringify(paths) !== JSON.stringify(Object.keys(right.files).sort()) ||
      !paths.includes(mountedPairValidatorBaseline.path)) return false;

  const priorValidator = left.files[mountedPairValidatorBaseline.path];
  const currentValidator = right.files[mountedPairValidatorBaseline.path];
  if (priorValidator?.sha256 !== mountedPairValidatorBaseline.sha256 ||
      priorValidator.bytes !== mountedPairValidatorBaseline.bytes ||
      !currentValidator || !validDigest(currentValidator.sha256) ||
      !Number.isInteger(currentValidator.bytes) || currentValidator.bytes! <= 0 ||
      currentValidator.sha256 === priorValidator.sha256) return false;

  return paths.filter((path) => path !== mountedPairValidatorBaseline.path)
    .every((path) => left.files[path]?.sha256 === right.files[path]?.sha256 &&
      left.files[path]?.bytes === right.files[path]?.bytes);
}

export function assertLaunchedSourceFreshness(
  launched: SourceIdentity,
  serving: SourceIdentity,
  test: SourceIdentity,
): void {
  if (!validSourceIdentity(launched, true) || !validSourceIdentity(serving, true) || !validSourceIdentity(test, true)) {
    throw new Error("Startup, serving and test source identities must contain the complete Phase250 inventory");
  }
  if (!sameSource(launched, serving)) throw new Error("Retained app startup source differs from current serving runtime source");
  if (!sameSource(launched, test)) throw new Error("Retained app startup source differs from current test runtime source");
}

function inspectOwnedListener(receipt: AppReceipt) {
  const listener = execFileSync("lsof", ["-nP", "-a", "-p", String(receipt.pid), `-iTCP:${receipt.port}`, "-sTCP:LISTEN", "-Fp"], { encoding: "utf8" }).trim();
  const cwdOutput = execFileSync("lsof", ["-a", "-p", String(receipt.pid), "-d", "cwd", "-Fn"], { encoding: "utf8" }).trim();
  const actualCwd = cwdOutput.split("\n").find((line) => line.startsWith("n"))?.slice(1);
  const expectedCwd = appWorkingDirectory(receipt);
  assertServingCheckout(receipt.checkout);
  if (!actualCwd) throw new Error("The recorded app PID has no discoverable working directory");
  assertListenerIdentity(receipt.pid, listener, actualCwd, expectedCwd);
  return { actualCwd, listener };
}

function appWorkingDirectory(receipt: AppReceipt): string {
  return resolve(receipt.checkout, "examples/threadline_phoenix");
}

export function assertServingCheckout(checkout: string): string {
  if (!isAbsolute(checkout)) throw new Error("Retained serving checkout must be an absolute path");
  try {
    return realpathSync(checkout);
  } catch {
    throw new Error("Retained serving checkout is missing or unavailable");
  }
}

export function assertListenerIdentity(pid: number, listener: string, actualCwd: string, expectedCwd: string): void {
  if (!Number.isInteger(pid) || pid <= 0 || listener.split("\n", 1)[0] !== `p${pid}` ||
      !isAbsolute(actualCwd) || !isAbsolute(expectedCwd) ||
      realpathSync(actualCwd) !== realpathSync(expectedCwd)) {
    throw new Error("The recorded app PID does not own the expected HTTP listener and retained serving checkout");
  }
}

async function assertLivePair(receipt = readAppReceipt()) {
  if (process.env.THREADLINE_INVESTIGATION_PAIR_CONTRACT !== "mounted-256" &&
      assertServingCheckout(receipt.checkout) === realpathSync(repoRoot)) throw new Error("The serving app and test source checkout must be distinct");
  const listener = inspectOwnedListener(receipt);
  const response = await fetch(`${receipt.url}/users/log_in`, { signal: AbortSignal.timeout(5000) });
  if (response.status !== 200) throw new Error(`Retained app readiness returned HTTP ${response.status}`);
  const mounted = process.env.THREADLINE_INVESTIGATION_PAIR_CONTRACT === "mounted-256";
  const servingSource = mounted ? mountedProductionIdentity(receipt.checkout) : sourceIdentity(receipt.checkout);
  const testSource = mounted ? mountedProductionIdentity(repoRoot) : sourceIdentity(repoRoot);
  if (mounted) assertMountedSourceFreshness(receipt.launched_source, servingSource, testSource);
  else assertLaunchedSourceFreshness(receipt.launched_source, servingSource, testSource);
  const additionalRuntimeSources = currentAdditionalSources(receipt);
  if (process.env.THREADLINE_INVESTIGATION_PAIR_CONTRACT === "mounted-256") {
    if (receipt.pg_system_id !== mountedSystemIdentifier()) throw new Error("mounted-256 PostgreSQL system identity changed after preparation");
    assertMountedAppPgBinding(receipt);
    const servingInstrumentation = mountedInstrumentationIdentity(resolve(receipt.checkout, "examples/threadline_phoenix"));
    const testInstrumentation = mountedInstrumentationIdentity(resolve(repoRoot, "examples/threadline_phoenix"));
    const servingFixtures = mountedFixtureIdentity(resolve(receipt.checkout, "examples/threadline_phoenix"));
    const testFixtures = mountedFixtureIdentity(resolve(repoRoot, "examples/threadline_phoenix"));
    if (!sameSource(servingInstrumentation, testInstrumentation) || !sameSource(receipt.instrumentation_source!, testInstrumentation) ||
        !sameSource(servingFixtures, testFixtures) || !sameSource(receipt.fixture_source!, testFixtures)) {
      throw new Error("mounted-256 launch, serving and test instrumentation/fixture sources differ");
    }
  }
  return { listener, servingSource, testSource, additionalRuntimeSources };
}

function assertMountedAppPgBinding(receipt: AppReceipt): void {
  const output = execFileSync("lsof", ["-nP", "-a", "-p", String(receipt.pid), `-iTCP:${receipt.db_port}`, "-sTCP:ESTABLISHED", "-Fn"], { encoding: "utf8" });
  const clientPorts = [...output.matchAll(/n(?:127\.0\.0\.1|\[::ffff:127\.0\.0\.1\]):(\d+)->127\.0\.0\.1:\d+/g)]
    .map((match) => Number(match[1]));
  if (clientPorts.length === 0 || clientPorts.some((port) => !Number.isInteger(port) || port < 1 || port > 65535)) {
    throw new Error("The recorded mounted app PID has no owned loopback connection to its PostgreSQL cluster");
  }
  const ports = [...new Set(clientPorts)].join(",");
  const count = psql("postgres", `SELECT count(*) FROM pg_stat_activity WHERE datname = '${mountedDatabase}' AND client_addr = '127.0.0.1' AND client_port = ANY(ARRAY[${ports}]::integer[])`, 5_000);
  if (Number(count) < 1) throw new Error("The app's actual PostgreSQL client socket is not connected to the selected mounted-256 database");
}

export function prepareMountedPair() {
  const appPid = Number(process.env.THREADLINE_INVESTIGATION_APP_PID);
  const appUrl = process.env.THREADLINE_INVESTIGATION_APP_URL;
  const dbPort = Number(process.env.THREADLINE_OWNED_DB_PORT);
  if (process.env.THREADLINE_INVESTIGATION_PAIR_CONTRACT !== "mounted-256" ||
      process.env.MIX_TEST_PARTITION !== mountedPartition || !Number.isInteger(appPid) || appPid <= 0 ||
      !Number.isInteger(dbPort) || dbPort < 1 || dbPort > 65535 ||
      !appUrl || new URL(appUrl).origin !== appUrl || new URL(appUrl).hostname !== "127.0.0.1") {
    throw new Error("prepare-mounted requires mounted-256, threadline256pair, an owned app PID/loopback URL and numeric owned DB port");
  }
  const root = pairRoot();
  if (existsSync(materializationPath(root)) || existsSync(appReceiptPath(root)) || existsSync(resolve(root, "executor-invocations.jsonl"))) {
    throw new Error("mounted-256 pair root is already prepared; preserve it and select a fresh root");
  }
  const url = new URL(appUrl);
  const receipt: AppReceipt = {
    checkout: realpathSync(repoRoot), database: mountedDatabase, db_host: "127.0.0.1", db_port: dbPort,
    pair_partition: mountedPartition, pg_system_id: mountedSystemIdentifier(), pid: appPid, port: Number(url.port),
    source_head: execFileSync("git", ["rev-parse", "HEAD"], { cwd: repoRoot, encoding: "utf8" }).trim(),
    launched_source: mountedProductionIdentity(repoRoot), launched_source_extras: additionalSourceIdentity(repoRoot),
    instrumentation_source: mountedInstrumentationIdentity(resolve(repoRoot, "examples/threadline_phoenix")),
    fixture_source: mountedFixtureIdentity(resolve(repoRoot, "examples/threadline_phoenix")),
    launched_source_observed_at: now(), status: "ready", url: appUrl, materialization: materializationPath(root),
  };
  const binding = inspectOwnedListener(receipt);
  assertMountedAppPgBinding(receipt);
  const responseStatus = execFileSync("node", ["-e", "fetch(process.argv[1] + '/users/log_in').then(r => process.stdout.write(String(r.status))).catch(() => process.exit(1))", appUrl], { encoding: "utf8", timeout: 7_000 }).trim();
  if (responseStatus !== "200") throw new Error(`The task-owned mounted app readiness returned HTTP ${responseStatus || "no response"}`);
  if (!Number.isInteger(receipt.port) || receipt.port < 1 || receipt.port > 65535 || forbiddenAppPorts.has(receipt.port)) {
    throw new Error("The mounted app must own an allowed non-database loopback port");
  }
  const materialization = createMountedMaterialization();
  for (const [path, value] of [[materializationPath(root), materialization], [appReceiptPath(root), receipt]] as const) {
    const serialized = `${JSON.stringify(value, null, 2)}\n`;
    assertNoCanaryLeak(canary, path, serialized);
    writeFileSync(path, serialized, { flag: "wx", mode: 0o600 });
  }
  appendInvocation({ type: "prepare-mounted", database: mountedDatabase, partition: mountedPartition,
    systemId: receipt.pg_system_id, pid: receipt.pid, port: receipt.port, cwd: binding.actualCwd,
    materializationSha256: materialization.sha256, historySha256: materialization.history_sha256,
    instrumentationSha256: sha256(JSON.stringify(receipt.instrumentation_source)), fixtureSha256: sha256(JSON.stringify(receipt.fixture_source)), status: "passed" });
  return { prepared: true, database: mountedDatabase, partition: mountedPartition, systemId: receipt.pg_system_id,
    pid: receipt.pid, port: receipt.port, materializationSha256: materialization.sha256,
    historySha256: materialization.history_sha256, historyChangeCount: materialization.history_change_count };
}

type LiveMaterialization = {
  readonly matched: true;
  readonly sha256: string;
  readonly snapshot: Materialization["snapshot"];
  readonly history_sha256: string;
  readonly history_change_count: number;
};

function checkMaterialization(): LiveMaterialization {
  if (process.env.THREADLINE_INVESTIGATION_PAIR_CONTRACT === "mounted-256") return checkMountedMaterialization();
  const materialization = readInvestigationMaterialization();
  const helper = resolve(dirname(pairRoot()), "threadline-250-materialization.py");
  const result = execFileSync("python3", [helper, "--check"], { encoding: "utf8", timeout: 15_000 });
  const parsed = JSON.parse(result) as LiveMaterialization;
  if (parsed.matched !== true || parsed.sha256 !== materialization.sha256 || !validDigest(parsed.history_sha256) ||
      !Number.isInteger(parsed.history_change_count) || parsed.history_change_count < 1) {
    throw new Error("Live selected-row or history materialization changed after the preserved snapshot");
  }
  assertMaterialization({ sha256: parsed.sha256, snapshot: parsed.snapshot });
  assertSelectedMaterialization(materialization.snapshot, parsed.snapshot);
  return parsed;
}

function psql(database: string, sql: string, timeout = 15_000): string {
  const port = process.env.THREADLINE_OWNED_DB_PORT;
  if (!port || !/^\d+$/.test(port)) throw new Error("THREADLINE_OWNED_DB_PORT must name the task-owned PostgreSQL listener");
  return execFileSync("psql", ["-X", "-v", "ON_ERROR_STOP=1", "-h", "127.0.0.1", "-p", port,
    "-U", "postgres", "-d", database, "-Atqc", sql], {
    encoding: "utf8", timeout,
    env: { ...process.env, PGHOST: "127.0.0.1", PGPORT: port, PGUSER: "postgres", PGPASSWORD: "postgres", PGCONNECT_TIMEOUT: "5" },
  }).trim();
}

function mountedRawSnapshot() {
  const query = `
WITH chosen_action AS (
  SELECT id, name, correlation_id, actor_ref, inserted_at
  FROM threadline.audit_actions
  WHERE name = '${expectedAction}' AND correlation_id = '${expectedCorrelation}'
), chosen_transaction AS (
  SELECT t.id, t.action_id, t.actor_ref, t.occurred_at
  FROM threadline.audit_transactions t JOIN chosen_action a ON a.id = t.action_id
), chosen_changes AS (
  SELECT c.id, c.transaction_id, c.table_name, c.op, c.table_pk, c.data_after, c.captured_at
  FROM threadline.audit_changes c JOIN chosen_transaction t ON t.id = c.transaction_id
  WHERE c.table_name IN ('tickets', 'ticket_replies')
), selected_rows AS (
  SELECT table_name, table_pk ->> 'id' AS id
  FROM chosen_changes
)
SELECT jsonb_build_object(
  'snapshot', jsonb_build_object(
    'database', current_database(),
    'actions', COALESCE((SELECT jsonb_agg(to_jsonb(a) ORDER BY a.inserted_at, a.id) FROM chosen_action a), '[]'::jsonb),
    'transactions', COALESCE((SELECT jsonb_agg(to_jsonb(t) ORDER BY t.occurred_at, t.id) FROM chosen_transaction t), '[]'::jsonb),
    'changes', COALESCE((SELECT jsonb_agg(to_jsonb(c) ORDER BY c.captured_at, c.id) FROM chosen_changes c), '[]'::jsonb),
    'ticket_rows', COALESCE((SELECT jsonb_agg(to_jsonb(t)) FROM public.tickets t JOIN selected_rows s ON s.table_name = 'tickets' AND t.id::text = s.id), '[]'::jsonb),
    'reply_rows', COALESCE((SELECT jsonb_agg(to_jsonb(r)) FROM public.ticket_replies r JOIN selected_rows s ON s.table_name = 'ticket_replies' AND r.id::text = s.id), '[]'::jsonb)
  ),
  'history_rows', COALESCE((
    SELECT jsonb_agg(to_jsonb(h) ORDER BY h.captured_at, h.id)
    FROM threadline.audit_changes h
    WHERE h.table_name IN ('tickets', 'ticket_replies')
      AND h.table_pk ->> 'id' IN (SELECT id FROM selected_rows)
  ), '[]'::jsonb)
)::text;`;
  return JSON.parse(psql(mountedDatabase, query, 15_000)) as {
    snapshot: Materialization["snapshot"] & { ticket_rows: Record<string, unknown>[]; reply_rows: Record<string, unknown>[] };
    history_rows: Record<string, unknown>[];
  };
}

function createMountedMaterialization() {
  const raw = mountedRawSnapshot();
  const snapshot = raw.snapshot;
  const [ticketChange] = snapshot.changes.filter((change: any) => change.table_name === "tickets") as any[];
  const [replyChange] = snapshot.changes.filter((change: any) => change.table_name === "ticket_replies") as any[];
  const ticketRows = (snapshot as any).ticket_rows as Record<string, unknown>[];
  const replyRows = (snapshot as any).reply_rows as Record<string, unknown>[];
  const safeSnapshot = {
    database: snapshot.database,
    actions: snapshot.actions,
    transactions: snapshot.transactions,
    changes: snapshot.changes,
    ticket_row_hashes: ticketRows.map((row: any) => ({ id: String(row.id), sha256: sha256(JSON.stringify(row)) })),
    reply_row_hashes: replyRows.map((row: any) => ({ id: String(row.id), sha256: sha256(JSON.stringify(row)) })),
  };
  const historySha = sha256(JSON.stringify(raw.history_rows));
  const value: Materialization = {
    sha256: sha256(JSON.stringify({ snapshot: safeSnapshot, history_sha256: historySha, history_change_count: raw.history_rows.length })),
    history_sha256: historySha,
    history_change_count: raw.history_rows.length,
    snapshot: safeSnapshot,
    method: "read-only PostgreSQL 15 psql JSON snapshot; private row bytes hashed in process",
  };
  assertMountedMaterialization(value);
  if (!ticketChange || !replyChange || ticketRows.length !== 1 || replyRows.length !== 1) {
    throw new Error("mounted-256 requires exactly one selected ticket row and reply row");
  }
  return value;
}

function checkMountedMaterialization(): LiveMaterialization {
  const saved = readInvestigationMaterialization();
  const actual = createMountedMaterialization();
  if (actual.sha256 !== saved.sha256 || actual.history_sha256 !== saved.history_sha256 ||
      actual.history_change_count !== saved.history_change_count) {
    throw new Error("mounted-256 selected rows or complete ticket/reply history changed after the preserved snapshot");
  }
  assertSelectedMaterialization(saved.snapshot, actual.snapshot);
  return { matched: true, sha256: actual.sha256, snapshot: actual.snapshot,
    history_sha256: actual.history_sha256!, history_change_count: actual.history_change_count! };
}

function mountedSystemIdentifier(): string {
  const value = psql("postgres", "SELECT system_identifier::text FROM pg_control_system()", 5_000);
  if (!/^\d+$/.test(value)) throw new Error("Could not identify the task-owned PostgreSQL cluster");
  return value;
}

function assertSelectedMaterialization(expected: Materialization["snapshot"], actual: Materialization["snapshot"]): void {
  const [expectedAction] = expected.actions as Array<Record<string, any>>;
  const [actualAction] = actual.actions as Array<Record<string, any>>;
  const [expectedTransaction] = expected.transactions as Array<Record<string, any>>;
  const [actualTransaction] = actual.transactions as Array<Record<string, any>>;
  const expectedReply: any = expected.changes.find((change: any) => change.table_name === "ticket_replies");
  const actualReply: any = actual.changes.find((change: any) => change.table_name === "ticket_replies");
  const expectedTicket: any = expected.changes.find((change: any) => change.table_name === "tickets");
  const actualTicket: any = actual.changes.find((change: any) => change.table_name === "tickets");
  const ids = (snapshot: Materialization["snapshot"]) => snapshot.changes.map((change: any) => change.id).sort();
  if (actual.database !== expected.database || actualAction?.id !== expectedAction?.id || actualAction?.name !== expectedAction?.name ||
      actualAction?.inserted_at !== expectedAction?.inserted_at || actualAction?.actor_ref?.id !== expectedAction?.actor_ref?.id ||
      actualTransaction?.id !== expectedTransaction?.id || actualTransaction?.occurred_at !== expectedTransaction?.occurred_at ||
      actualReply?.id !== expectedReply?.id || actualReply?.table_pk?.id !== expectedReply?.table_pk?.id ||
      actualTicket?.id !== expectedTicket?.id || actualTicket?.table_pk?.id !== expectedTicket?.table_pk?.id ||
      JSON.stringify(ids(actual)) !== JSON.stringify(ids(expected)) ||
      JSON.stringify(actual.ticket_row_hashes) !== JSON.stringify(expected.ticket_row_hashes) ||
      JSON.stringify(actual.reply_row_hashes) !== JSON.stringify(expected.reply_row_hashes)) {
    throw new Error("Live selected action, transaction, changes, reply, ticket, actor or timestamp differs from the prepared snapshot");
  }
}

function assertSelectedFields(selected: any, actual: Materialization["snapshot"]): void {
  const [action] = actual.actions as Array<Record<string, any>>;
  const [transaction] = actual.transactions as Array<Record<string, any>>;
  const reply: any = actual.changes.find((change: any) => change.table_name === "ticket_replies");
  const ticket: any = actual.changes.find((change: any) => change.table_name === "tickets");
  const changeIds = actual.changes.map((change: any) => change.id).sort();
  if (selected?.database !== actual.database || selected?.actionId !== action?.id || selected?.actionName !== action?.name ||
      selected?.transactionId !== transaction?.id || JSON.stringify([...(selected?.changeIds ?? [])].sort()) !== JSON.stringify(changeIds) ||
      selected?.replyId !== reply?.table_pk?.id || selected?.ticketId !== ticket?.table_pk?.id ||
      selected?.actorId !== action?.actor_ref?.id || selected?.eventTime !== transaction?.occurred_at ||
      selected?.actionInsertedAt !== action?.inserted_at) {
    throw new Error("Before candidate selected fields do not match the live action, transaction, changes, reply, ticket, actor or exact timestamps");
  }
}

function appendInvocation(record: Record<string, unknown>) {
  const log = resolve(pairRoot(), "executor-invocations.jsonl");
  const safe = JSON.stringify({ at: now(), ...record });
  assertNoCanaryLeak(canary, "phase250 invocation log", safe);
  appendFileSync(log, `${safe}\n`, { mode: 0o600 });
}

function assertJourney(journey: InvestigationJourney, materialization: Materialization, half: "before" | "after"): void {
  const [action] = materialization.snapshot.actions as Array<Record<string, any>>;
  const [transaction] = materialization.snapshot.transactions as Array<Record<string, any>>;
  const reply: any = materialization.snapshot.changes.find((change: any) => change.table_name === "ticket_replies");
  const ticket: any = materialization.snapshot.changes.find((change: any) => change.table_name === "tickets");
  const replyId = reply?.table_pk?.id;
  const ticketId = ticket?.table_pk?.id;
  const eventTime = transaction.occurred_at;
  const returnedUrl = new URL(journey.timelineUrl, "http://127.0.0.1");
  const returnedParams = returnedUrl.searchParams;
  const exactFilterKeys = [...returnedParams.keys()].sort().join(",");
  if (journey.actionId !== action.id || journey.transactionId !== transaction.id || journey.replyId !== replyId ||
      journey.ticketId !== ticketId || journey.actorId !== action.actor_ref?.id ||
      journey.eventTime !== eventTime || journey.actionInsertedAt !== action.inserted_at ||
      returnedUrl.pathname !== "/audit/timeline" || exactFilterKeys !== "correlation_id,from,table,to" ||
      returnedParams.get("from") !== "2020-01-01T00:00" || returnedParams.get("to") !== "2099-01-01T00:00" ||
      returnedParams.get("table") !== "ticket_replies" || returnedParams.get("correlation_id") !== expectedCorrelation ||
      journey.changeIds.length !== 2 || !journey.changeIds.includes(reply.id) || !journey.changeIds.includes(ticket.id) ||
      journey.copyValue !== replyId || journey.copyStatus !== "Copied." || journey.keyboardActivation !== true ||
      journey.filtersRestored !== true) {
    throw new Error("Rendered whole-investigation journey did not bind to the exact selected records, copy control and restored query");
  }
  if (half === "before" && journey.navigationMode !== "legacy-before") {
    throw new Error("Before evidence must identify the supported legacy navigation path");
  }
  if (half === "after" && (journey.navigationMode !== "strict-after" || journey.copyContext !== "transaction-history" ||
      journey.returnMode !== "ui-links")) {
    throw new Error("After evidence must copy from transaction-origin reply history and return through UI links");
  }
}

async function pageAssetIdentity(page: Page, root: string, fontsDisabled = false): Promise<ServedAssetIdentity> {
  const styles = await page.locator("style").allTextContents();
  const stylesheet = styles.find((value) => value.includes(".threadline-ui"));
  const fontStyle = styles.find((value) => value.includes("@font-face")) ?? "";
  if (!stylesheet) throw new Error("Served operator stylesheet is missing");
  const localStyle = styleFiles.map((file) => readFileSync(join(root, "lib/threadline/operator_surface/style", file), "utf8")).join("");
  if (stylesheet !== localStyle) throw new Error("Served mounted stylesheet bytes differ from the actual serving source segments");
  const faceBlocks = [...fontStyle.matchAll(/@font-face\s*\{([^}]*)\}/g)].map((match) => match[1]!);
  const expectedFaces = fontsDisabled ? 0 : embeddedFonts.length;
  if (faceBlocks.length !== expectedFaces || (fontsDisabled && styles.some((value) => value.includes("data:font/woff2;base64,")))) {
    throw new Error(`Expected ${expectedFaces} actual embedded WOFF2 faces, found ${faceBlocks.length}`);
  }
  const fonts: Record<string, AssetIdentity> = {};
  const fontFaces = (fontsDisabled ? [] : embeddedFonts).map(([family, weight, file], index) => {
    const block = faceBlocks[index]!;
    const actualFamily = block.match(/font-family:\s*"([^"]+)"/)?.[1];
    const actualWeight = block.match(/font-weight:\s*([^;]+);/)?.[1]?.trim();
    const encoded = block.match(/data:font\/woff2;base64,([A-Za-z0-9+/=]+)/)?.[1];
    if (actualFamily !== family || actualWeight !== weight || !encoded) {
      throw new Error(`Served font-face descriptor does not match ${family} ${weight} ${file}`);
    }
    const served = Buffer.from(encoded, "base64");
    const local = readFileSync(join(root, "brand/assets/fonts/web", file));
    if (!served.equals(local)) throw new Error(`Served font bytes do not match ${file}`);
    fonts[file] = { sha256: sha256(served), bytes: served.byteLength };
    return { family, weight, file };
  });
  const scripts = await page.locator("script").allTextContents();
  const inlineScript = scripts.find((value) => value.includes("__tlCopyBound")) ?? null;
  const copyControlCount = await page.locator("[data-tl-copy]").count();
  if (!inlineScript && copyControlCount > 0) throw new Error("Mounted delegated copy script is missing for rendered copy controls");
  const svgs = await page.locator(".threadline-ui svg").evaluateAll((nodes) => nodes.map((node) => node.outerHTML));
  if (!svgs.length) throw new Error("No rendered Threadline SVG icons found");
  return {
    stylesheetSha256: sha256(stylesheet), fontFaceCount: faceBlocks.length, fonts, fontFaces,
    inlineScriptSha256: inlineScript ? sha256(inlineScript) : null, svgCount: svgs.length,
    svgMarkupSha256: sha256(svgs.join("\n")),
  };
}

async function observeCondition(page: Page, browser: Browser, info: TestInfo): Promise<BrowserCondition> {
  const root = page.locator(".threadline-ui").first();
  const dom = await root.evaluate((element) => {
    const selected = element.querySelector<HTMLButtonElement>('button[name="theme"][aria-pressed="true"]');
    const style = getComputedStyle(element);
    return {
      preference: selected?.value ?? "unknown",
      mountedTheme: element.getAttribute("data-tl-theme") ?? "unknown",
      effectiveTheme: style.colorScheme,
      systemScheme: matchMedia("(prefers-color-scheme: light)").matches ? "light" : "dark",
      reducedMotion: matchMedia("(prefers-reduced-motion: reduce)").matches,
      dpr: devicePixelRatio,
    };
  });
  const viewport = page.viewportSize();
  if (!viewport) throw new Error("Browser viewport is not measurable");
  return {
    project: info.project.name,
    browser: browser.version(),
    playwright: playwrightVersion(),
    viewport: { width: viewport.width, height: viewport.height, dpr: dom.dpr },
    preference: dom.preference,
    mountedTheme: dom.mountedTheme,
    effectiveTheme: dom.effectiveTheme,
    systemScheme: dom.systemScheme,
    reducedMotion: dom.reducedMotion,
    browserZoom: "unverified",
  };
}

async function applyTheme(page: Page, preference: "dark" | "light" | "system", system: "dark" | "light") {
  await page.emulateMedia({ colorScheme: system, reducedMotion: "reduce" });
  const legacyApply = page.getByRole("button", { name: "Apply theme", exact: true });
  if (await legacyApply.count()) {
    await page.locator(`input[name="theme"][value="${preference}"]`).check();
    await legacyApply.click();
  } else {
    await page.getByRole("button", { name: preference[0]!.toUpperCase() + preference.slice(1), exact: true }).click();
  }
  await page.waitForFunction((value) => document.querySelector(".threadline-ui")?.getAttribute("data-tl-theme") === value, preference);
  await page.waitForFunction(() => document.querySelector("[data-phx-main]")?.classList.contains("phx-connected") === true);
}

async function captureLane(
  page: Page,
  browser: Browser,
  info: TestInfo,
  sourceRoot: string,
  outputRoot: string,
  relativeDir: string,
  id: string,
  state: string,
  preference: "dark" | "light",
  system: "dark" | "light",
  servingSource: SourceIdentity,
  testSource: SourceIdentity,
): Promise<InvestigationCapture> {
  await applyTheme(page, preference, system);
  const shell = page.locator(".threadline-ui").first();
  const content = page.locator("#tl-main");
  const url = new URL(page.url());
  const condition = await observeCondition(page, browser, info);
  if (condition.effectiveTheme !== preference || condition.preference !== preference || condition.reducedMotion !== true) {
    throw new Error(`Theme/motion condition failed for ${id}`);
  }
  const historyTitle = page.locator('[data-testid="row-history-drawer"] .tl-subview__title');
  let historyGeometry: { titleTop: number; titleBottom: number; topbarBottom: number } | undefined;
  if (process.env.THREADLINE_PHASE250_PAIR_HALF === "after" && await historyTitle.count()) {
    const title = await historyTitle.boundingBox();
    const topbar = await page.locator(".tl-topbar").boundingBox();
    if (!title || !topbar || title.y < topbar.y + topbar.height - 1 || title.y + title.height > condition.viewport.height) {
      throw new Error(`Row-history title is clipped by the app bar or viewport at ${id}`);
    }
    historyGeometry = { titleTop: title.y, titleBottom: title.y + title.height, topbarBottom: topbar.y + topbar.height };
  }
  const assets = await pageAssetIdentity(page, sourceRoot);
  const outputDir = resolveContainedPath(outputRoot, relativeDir);
  mkdirSync(outputDir, { recursive: true, mode: 0o700 });
  const shellPath = resolveContainedPath(outputDir, `${id}-shell.png`);
  const contentPath = resolveContainedPath(outputDir, `${id}-content.png`);
  await shell.screenshot({ path: shellPath, animations: "disabled", scale: "css" });
  await content.screenshot({ path: contentPath, animations: "disabled", scale: "css", mask: [page.locator("time"), page.locator('[data-dynamic="true"]')], maskColor: preference === "light" ? "#F8FAFC" : "#0B1020" });
  const shellBytes = readFileSync(shellPath);
  const contentBytes = readFileSync(contentPath);
  assertNoCanaryLeak(canary, shellPath, shellBytes);
  assertNoCanaryLeak(canary, contentPath, contentBytes);
  const observation = {
    id, route: url.pathname + url.search, state, condition,
    assets,
    source: { test: testSource, serving: servingSource },
    additionalRuntimeSources: currentAdditionalSources(readAppReceipt()),
    viewport: condition.viewport,
    browserZoom: "unverified",
    capturedAt: now(),
    ...(historyGeometry ? { historyGeometry } : {}),
  };
  const observationPath = resolveContainedPath(outputDir, `${id}-observation.json`);
  const serialized = `${JSON.stringify(observation, null, 2)}\n`;
  assertNoCanaryLeak(canary, observationPath, serialized);
  atomicWriteFile(observationPath, serialized);
  const identity = (file: string, bytes: Buffer) => ({ file, sha256: sha256(bytes), bytes: bytes.byteLength });
  return {
    id, route: observation.route, state, condition,
    shell: identity(relative(outputRoot, shellPath), shellBytes),
    content: identity(relative(outputRoot, contentPath), contentBytes),
    observation: identity(relative(outputRoot, observationPath), Buffer.from(serialized)),
    assets,
  };
}

function pngSize(bytes: Buffer): { width: number; height: number } {
  if (bytes.length < 24 || !bytes.subarray(0, 8).equals(Buffer.from([137, 80, 78, 71, 13, 10, 26, 10])) || bytes.toString("ascii", 12, 16) !== "IHDR") {
    throw new Error("Mounted capture is not a complete PNG image");
  }
  return { width: bytes.readUInt32BE(16), height: bytes.readUInt32BE(20) };
}

async function mountedRegion(
  page: Page,
  locator: Locator,
  selector: string,
  imageBytes: Buffer,
): Promise<MeasuredRegion> {
  const measured = await locator.evaluate((element) => {
    const rect = element.getBoundingClientRect();
    let ancestor: Element | null = element.parentElement;
    let clipping = element.closest(".threadline-ui");
    let overflowX = "visible";
    let overflowY = "visible";
    while (ancestor) {
      const style = getComputedStyle(ancestor);
      if (style.overflowX !== "visible" || style.overflowY !== "visible") {
        clipping = ancestor;
        overflowX = style.overflowX;
        overflowY = style.overflowY;
        break;
      }
      ancestor = ancestor.parentElement;
    }
    const clip = clipping as HTMLElement | null;
    return {
      rect: { x: rect.x, y: rect.y, width: rect.width, height: rect.height },
      scroll: { x: window.scrollX, y: window.scrollY },
      clipping: {
        ancestorSelector: clip?.id ? `#${clip.id}` : clip?.classList.length ? `.${[...clip.classList].join(".")}` : "document",
        overflowX, overflowY,
      },
    };
  });
  const image = pngSize(imageBytes);
  if (![measured.rect.x, measured.rect.y, measured.rect.width, measured.rect.height, measured.scroll.x, measured.scroll.y].every(Number.isFinite) ||
      measured.rect.width <= 0 || measured.rect.height <= 0 || Math.abs(image.width - Math.round(measured.rect.width)) > 1 ||
      Math.abs(image.height - Math.round(measured.rect.height)) > 1) {
    throw new Error(`Mounted ${selector} image dimensions do not match its measured CSS rectangle`);
  }
  return { selector, rect: measured.rect, coordinateSpace: "viewport-css-px", scale: "css", scroll: measured.scroll, image, clipping: measured.clipping };
}

async function captureMountedLane(
  page: Page,
  context: BrowserContext,
  browser: Browser,
  info: TestInfo,
  session: CaptureSession,
  id: string,
  state: string,
  preference: "dark" | "light",
  themePrepared = false,
): Promise<InvestigationCapture> {
  const selectedPreference = await page.locator('.threadline-ui button[name="theme"][aria-pressed="true"]').getAttribute("value");
  if (selectedPreference !== preference) {
    if (themePrepared) throw new Error(`Mounted ${id} checkpoint was not themed through its supported parent route`);
    await applyTheme(page, preference, "dark");
  }
  await page.evaluate(async () => { await document.fonts.ready; await new Promise<void>((resolve) => requestAnimationFrame(() => requestAnimationFrame(() => resolve()))); });
  await page.evaluate(() => { window.scrollTo(0, 0); });
  await page.waitForTimeout(50);
  const zoomObservation = await setAndReadTabZoom(context, page, 1);
  const browserCondition = await observeCondition(page, browser, info);
  const condition: BrowserCondition = { ...browserCondition, browserZoom: 1, zoomObservation };
  if (condition.effectiveTheme !== preference || condition.preference !== preference || condition.reducedMotion !== true ||
      condition.viewport.width !== 1280 || condition.viewport.height !== 900 || condition.viewport.dpr !== 1 ||
      zoomObservation.zoomFactor !== 1 || zoomObservation.url !== page.url()) {
    throw new Error(`mounted-256 browser condition is incomplete for ${id}`);
  }
  const shell = page.locator(".threadline-ui").first();
  const content = page.locator("#tl-main");
  await shell.waitFor({ state: "visible" });
  await content.waitFor({ state: "visible" });
  const shellBytes = await shell.screenshot({ animations: "disabled", scale: "css" });
  const contentBytes = await content.screenshot({ animations: "disabled", scale: "css", mask: [page.locator("time"), page.locator('[data-dynamic="true"]')], maskColor: preference === "light" ? "#F8FAFC" : "#0B1020" });
  const shellPath = resolveContainedPath(session.root, `${session.relativeDir}/${id}-shell.png`);
  const contentPath = resolveContainedPath(session.root, `${session.relativeDir}/${id}-content.png`);
  const observationPath = resolveContainedPath(session.root, `${session.relativeDir}/${id}-observation.json`);
  assertNoCanaryLeak(canary, shellPath, shellBytes);
  assertNoCanaryLeak(canary, contentPath, contentBytes);
  writeFileSync(shellPath, shellBytes, { flag: "wx", mode: 0o600 });
  writeFileSync(contentPath, contentBytes, { flag: "wx", mode: 0o600 });
  const regions = {
    shell: await mountedRegion(page, shell, ".threadline-ui", shellBytes),
    content: await mountedRegion(page, content, "#tl-main", contentBytes),
    screenshotMasks: ["time", '[data-dynamic="true"]'],
  };
  const url = new URL(page.url());
  const rawAssets = await pageAssetIdentity(page, session.receipt.checkout);
  const assets = { ...rawAssets, inlineScriptSha256: mountedInlineScriptDigest(rawAssets.inlineScriptSha256) };
  const serving = mountedProductionIdentity(session.receipt.checkout);
  const test = mountedProductionIdentity(repoRoot);
  const instrumentationSource = mountedInstrumentationIdentity(resolve(repoRoot, "examples/threadline_phoenix"));
  const fixtureSource = mountedFixtureIdentity(resolve(repoRoot, "examples/threadline_phoenix"));
  const observation = {
    id, route: url.pathname + url.search, state, condition, assets, regions,
    source: { test, serving }, instrumentationSource, fixtureSource,
    capturedAt: now(), masks: ["time", '[data-dynamic="true"]'],
  };
  const serialized = `${JSON.stringify(observation, null, 2)}\n`;
  assertNoCanaryLeak(canary, observationPath, serialized);
  writeFileSync(observationPath, serialized, { flag: "wx", mode: 0o600 });
  const identity = (file: string, bytes: Buffer) => ({ file: relative(session.root, file), sha256: sha256(bytes), bytes: bytes.byteLength });
  return { id, route: observation.route, state, condition, shell: identity(shellPath, shellBytes), content: identity(contentPath, contentBytes),
    observation: identity(observationPath, Buffer.from(serialized)), assets, regions };
}

async function captureMountedSystemObservations(
  page: Page, context: BrowserContext, browser: Browser, info: TestInfo, session: CaptureSession,
) {
  const output = [];
  for (const system of ["dark", "light"] as const) {
    await page.emulateMedia({ colorScheme: system, reducedMotion: "reduce" });
    await page.getByRole("button", { name: "System", exact: true }).click();
    await page.waitForFunction((value) => document.querySelector(".threadline-ui")?.getAttribute("data-tl-theme") === "system" &&
      (getComputedStyle(document.querySelector(".threadline-ui")!).colorScheme === value), system);
    const zoomObservation = await setAndReadTabZoom(context, page, 1);
    const condition = { ...await observeCondition(page, browser, info), browserZoom: 1 as const, zoomObservation };
    if (condition.preference !== "system" || condition.mountedTheme !== "system" || condition.effectiveTheme !== system ||
        condition.systemScheme !== system || zoomObservation.url !== page.url() || zoomObservation.zoomFactor !== 1) {
      throw new Error(`mounted-256 system theme observation did not resolve to ${system}`);
    }
    const rawAssets = await pageAssetIdentity(page, session.receipt.checkout);
    const assets = { ...rawAssets, inlineScriptSha256: mountedInlineScriptDigest(rawAssets.inlineScriptSha256) };
    const observation = {
      id: `system-${system}`, route: new URL(page.url()).pathname + new URL(page.url()).search, condition,
      assets, capturedAt: now(),
    };
    const text = `${JSON.stringify(observation, null, 2)}\n`;
    const path = resolveContainedPath(session.root, `${session.relativeDir}/${observation.id}-observation.json`);
    assertNoCanaryLeak(canary, path, text);
    writeFileSync(path, text, { flag: "wx", mode: 0o600 });
    output.push({ id: observation.id, route: observation.route, file: relative(session.root, path), sha256: sha256(text), condition });
  }
  return output;
}

async function captureSystemObservations(
  page: Page,
  browser: Browser,
  info: TestInfo,
  sourceRoot: string,
  outputRoot: string,
  relativeDir: string,
  servingSource: SourceIdentity,
  testSource: SourceIdentity,
) {
  const observations = [];
  for (const system of ["dark", "light"] as const) {
    await applyTheme(page, "system", system);
    const condition = await observeCondition(page, browser, info);
    if (condition.preference !== "system" || condition.mountedTheme !== "system" || condition.effectiveTheme !== system || condition.systemScheme !== system) {
      throw new Error(`System scheme observation did not resolve to ${system}`);
    }
    const observation = {
      id: `system-${system}`, route: new URL(page.url()).pathname + new URL(page.url()).search,
      condition, assets: await pageAssetIdentity(page, sourceRoot), source: { serving: servingSource, test: testSource },
      capturedAt: now(),
    };
    const directory = resolveContainedPath(outputRoot, relativeDir);
    mkdirSync(directory, { recursive: true, mode: 0o700 });
    const path = resolveContainedPath(directory, `${observation.id}-observation.json`);
    const text = `${JSON.stringify(observation, null, 2)}\n`;
    assertNoCanaryLeak(canary, path, text);
    atomicWriteFile(path, text);
    observations.push({ id: observation.id, file: relative(outputRoot, path), sha256: sha256(text), condition });
  }
  return observations;
}

async function beginCaptureSession(info: TestInfo): Promise<CaptureSession> {
  const existing = captureSessions.get(info);
  if (existing) return existing;
  const half = process.env.THREADLINE_PHASE250_PAIR_HALF;
  if (half !== "before" && half !== "after") throw new Error("Set THREADLINE_PHASE250_PAIR_HALF to before or after");
  const candidateId = process.env.THREADLINE_PHASE250_PAIR_CANDIDATE;
  if ((half === "before" && !validCandidateId(candidateId)) || (half === "after" && candidateId)) {
    throw new Error("Before captures require a fresh candidate ID; after captures cannot write into a before candidate");
  }
  const root = pairRoot();
  const candidateRoot = candidateId ? resolveContainedPath(root, `candidates/${candidateId}`) : undefined;
  if (candidateRoot && existsSync(candidateRoot)) throw new Error("Candidate ID already exists; preserve it and choose a new ID for this attempt");
  const receipt = readAppReceipt();
  const materialization = checkMaterialization();
  const live = await assertLivePair(receipt);
  const mounted = process.env.THREADLINE_INVESTIGATION_PAIR_CONTRACT === "mounted-256";
  const assignedPartition = mounted ? mountedPartition : expectedPartition;
  if (process.env.MIX_TEST_PARTITION !== assignedPartition || process.pid === receipt.pid || forbiddenAppPorts.has(receipt.port)) {
    throw new Error("Pair materialization, protected port, or assigned partition differs from the parent binding");
  }
  const capturedAt = now();
  const pairId = randomUUID();
  const attemptName = `${capturedAt.replaceAll(":", "-")}-${pairId}`;
  const relativeDir = candidateId
    ? `candidates/${candidateId}/captures/before/${attemptName}`
    : `captures/${half}/${attemptName}`;
  const pointerFile = resolve(root, "captures", half, "canonical.json");
  const canonical = half === "after" && !existsSync(pointerFile);
  const outputFile = candidateId
    ? `candidates/${candidateId}/captures/before/half.json`
    : `${relativeDir}/half.json`;
  mkdirSync(resolveContainedPath(root, relativeDir), { recursive: true, mode: 0o700 });
  const session: CaptureSession = {
    root, half, ...(candidateId ? { candidateId } : {}), canonical, pairId, capturedAt,
    relativeDir, outputFile, receipt, live, materialization, captures: [],
  };
  captureSessions.set(info, session);
  appendInvocation({ type: "pair-capture-begin", half, candidateId: candidateId ?? null, pairId, materializationSha256: materialization.sha256, status: "started" });
  return session;
}

async function captureMountedCheckpoint(
  sourceRoute: string,
  info: TestInfo,
  session: CaptureSession,
  id: "home" | "transaction" | "ticket-prior" | "reply-history" | "row-history",
  state: "home-start" | "transaction-detail" | "prior-ticket-history-snapshot" | "transaction-origin-reply-history" | "first-class-row-history",
): Promise<void> {
  if (info.project.name !== "desktop-chromium") throw new Error("mounted-256 evidence is restricted to desktop-chromium");
  const capturePageUrl = new URL(sourceRoute);
  if (capturePageUrl.origin !== process.env.THREADLINE_INVESTIGATION_APP_URL) throw new Error("Mounted checkpoint must come from the task-owned loopback app");
  await withIsolatedZoomContext(chromium, async (context, page) => {
    await installControlledClipboard(page);
    await login(page);
    const actualBrowser = context.browser();
    if (!actualBrowser) throw new Error("Isolated mounted-256 context did not expose its actual browser identity");
    for (const preference of ["dark", "light"] as const) {
      await prepareMountedCheckpoint(page, capturePageUrl, id, preference);
      session.captures.push(await captureMountedLane(page, context, actualBrowser, info, session,
        `${id}-${preference}`, state, preference, true));
    }
  });
}

async function prepareMountedCheckpoint(
  page: Page,
  target: URL,
  id: "home" | "transaction" | "ticket-prior" | "reply-history" | "row-history",
  preference: "dark" | "light",
): Promise<void> {
  let parent: URL;
  if (id === "home" || id === "transaction") {
    parent = target;
  } else if (id === "ticket-prior" || id === "reply-history") {
    const historyIndex = target.pathname.indexOf("/history/");
    if (historyIndex < 0) throw new Error(`Mounted ${id} checkpoint has no emitted transaction history route`);
    parent = new URL(target);
    parent.pathname = target.pathname.slice(0, historyIndex);
    parent.searchParams.delete("as_of");
  } else {
    const row = target.pathname.match(/^\/audit\/rows\/([^/]+)\/([^/]+)$/);
    if (!row) throw new Error("Mounted row-history checkpoint has no first-class row route");
    parent = new URL("/audit/timeline", target.origin);
    for (const key of ["from", "to", "table", "correlation_id"] as const) {
      const value = target.searchParams.get(key);
      if (!value) throw new Error(`Mounted first-class row route is missing ${key}`);
      parent.searchParams.set(key, value);
    }
  }

  await page.goto(parent.toString(), { waitUntil: "domcontentloaded" });
  await page.waitForFunction(() => document.querySelector("[data-phx-main]")?.classList.contains("phx-connected") === true);
  await applyTheme(page, preference, "dark");

  if (id === "ticket-prior" || id === "reply-history") {
    const selected = target.pathname.match(/^\/audit\/transactions\/[^/]+\/history\/(tickets|ticket_replies)\/([^/]+)$/);
    if (!selected) throw new Error(`Mounted ${id} checkpoint has an unsupported transaction history route`);
    const row = page.getByTestId("transaction-change-row").filter({ hasText: selected[1]! });
    const link = row.getByTestId("row-history-link");
    const href = await link.getAttribute("href");
    if (!href || new URL(href, page.url()).pathname !== target.pathname) {
      throw new Error(`Mounted ${id} checkpoint does not match the transaction's rendered row-history link`);
    }
    await link.click();
    await page.waitForFunction(() => document.querySelector("[data-phx-main]")?.classList.contains("phx-connected") === true);
    const wantedAsOf = target.searchParams.get("as_of");
    if (wantedAsOf && new URL(page.url()).searchParams.get("as_of") !== wantedAsOf) {
      const links = page.locator(".tl-subview__timeline li a");
      const index = await links.evaluateAll((nodes, timestamp) => nodes.findIndex((node) =>
        new URL((node as HTMLAnchorElement).href).searchParams.get("as_of") === timestamp), wantedAsOf);
      if (index < 0) throw new Error(`Mounted ${id} target is absent from its rendered history timeline`);
      await links.nth(index).click();
      await page.waitForFunction(() => document.querySelector("[data-phx-main]")?.classList.contains("phx-connected") === true);
    }
  } else if (id === "row-history") {
    const row = target.pathname.match(/^\/audit\/rows\/([^/]+)\/([^/]+)$/)!;
    await page.locator(".tl-timeline-record-lookup summary").click();
    const lookup = page.locator("#tl-record-lookup");
    await lookup.locator('[name="record_lookup[table]"]').selectOption(decodeURIComponent(row[1]!));
    await lookup.locator('[name="record_lookup[record_id]"]').fill(decodeURIComponent(row[2]!));
    await lookup.getByRole("button", { name: "Open record history", exact: true }).click();
    await page.waitForURL((url) => url.pathname === target.pathname);
    await page.waitForFunction(() => document.querySelector("[data-phx-main]")?.classList.contains("phx-connected") === true);
  }

  const actual = new URL(page.url());
  if (actual.pathname + actual.search !== target.pathname + target.search) {
    throw new Error(`Mounted checkpoint UI path resolved to ${actual.pathname + actual.search}, expected ${target.pathname + target.search}`);
  }
}

export async function captureInvestigationCheckpoint(
  page: Page,
  browser: Browser,
  info: TestInfo,
  id: "home" | "transaction" | "ticket-prior" | "reply-history" | "row-history",
  state: "home-start" | "transaction-detail" | "prior-ticket-history-snapshot" | "transaction-origin-reply-history" | "timeline-origin-reply-history" | "first-class-row-history",
): Promise<void> {
  const session = await beginCaptureSession(info);
  if (session.captures.some((capture) => capture.id.startsWith(`${id}-`))) throw new Error(`Duplicate capture checkpoint: ${id}`);
  if (process.env.THREADLINE_INVESTIGATION_PAIR_CONTRACT === "mounted-256") {
    if (state === "timeline-origin-reply-history") throw new Error("mounted-256 cannot capture the legacy timeline-origin route as current evidence");
    await captureMountedCheckpoint(page.url(), info, session, id, state);
    return;
  }
  // Theme controls can add navigation history on legacy surfaces. Capture a
  // same-context copy so the tested journey's Back stack remains untouched.
  const capturePage = await page.context().newPage();
  try {
    await capturePage.goto(page.url(), { waitUntil: "domcontentloaded" });
    await capturePage.waitForFunction(() => document.querySelector("[data-phx-main]")?.classList.contains("phx-connected") === true);
    for (const theme of ["dark", "light"] as const) {
      const captureId = `${id}-${theme}`;
      const capture = await captureLane(
        capturePage, browser, info, session.receipt.checkout, session.root, session.relativeDir,
        captureId, state, theme, "dark", session.live.servingSource, session.live.testSource,
      );
      session.captures.push(capture);
    }
  } finally {
    await capturePage.close();
  }
}

export async function captureInvestigationHalf(
  page: Page,
  browser: Browser,
  info: TestInfo,
  journey: InvestigationJourney,
): Promise<InvestigationHalf> {
  const session = await beginCaptureSession(info);
  if (process.env.THREADLINE_INVESTIGATION_PAIR_CONTRACT === "mounted-256") {
    return captureMountedHalf(info, journey, session);
  }
  const { half, candidateId, root, relativeDir, pairId, capturedAt, receipt } = session;
  if (info.project.name !== "desktop-chromium") throw new Error("The selected pair capture is limited to desktop-chromium");
  const materialization = readInvestigationMaterialization();
  const actual = checkMaterialization();
  const live = await assertLivePair(receipt);
  assertJourney(journey, { ...materialization, snapshot: actual.snapshot }, half);
  if (actual.sha256 !== materialization.sha256 || actual.history_sha256 !== session.materialization.history_sha256 ||
      actual.history_change_count !== session.materialization.history_change_count || !sameSource(session.live.servingSource, live.servingSource) ||
      !sameSource(session.live.testSource, live.testSource)) {
    throw new Error("Pair materialization, protected port, or assigned partition differs from the parent binding");
  }
  await page.waitForFunction(() => document.querySelector("[data-phx-main]")?.classList.contains("phx-connected") === true);
  const captures: InvestigationCapture[] = [...session.captures];
  for (const theme of ["dark", "light"] as const) {
    captures.push(await captureLane(page, browser, info, repoRoot, root, relativeDir, `timeline-restored-${theme}`, "filtered-timeline-return", theme, "dark", live.servingSource, live.testSource));
  }
  const systemObservations = await captureSystemObservations(page, browser, info, repoRoot, root, relativeDir, live.servingSource, live.testSource);
  await applyTheme(page, "dark", "dark");
  const selected = actual.snapshot;
  const [action] = selected.actions as Array<Record<string, any>>;
  const [transaction] = selected.transactions as Array<Record<string, any>>;
  const manifest: InvestigationHalf = {
    schemaVersion: 1,
    half,
    capturedAt,
    canonical: session.canonical,
    ...(candidateId ? { candidateId } : {}),
    pairId,
    materializationSha256: materialization.sha256,
    historySha256: actual.history_sha256,
    historyChangeCount: actual.history_change_count,
    selected: {
      database: selected.database,
      partition: expectedPartition,
      httpPort: receipt.port,
      actionId: action.id,
      actionName: action.name,
      transactionId: transaction.id,
      changeIds: [...journey.changeIds].sort(),
      replyId: journey.replyId,
      ticketId: journey.ticketId,
      actorId: journey.actorId,
      eventTime: journey.eventTime,
      actionInsertedAt: journey.actionInsertedAt,
    },
    server: { pid: receipt.pid, port: receipt.port, sourceHeadAtStart: receipt.source_head, servingSource: live.servingSource },
    testSource: live.testSource,
    ...(session.half === "after" ? { additionalRuntimeSources: live.additionalRuntimeSources } : {}),
    browser: { project: info.project.name, version: browser.version(), playwright: playwrightVersion() },
    journey,
    captures,
  };
  const final = { ...manifest, systemObservations };
  const output = resolveContainedPath(root, session.outputFile);
  mkdirSync(dirname(output), { recursive: true, mode: 0o700 });
  const serialized = `${JSON.stringify(final, null, 2)}\n`;
  assertNoCanaryLeak(canary, output, serialized);
  atomicWriteFile(output, serialized);
  if (session.canonical) atomicWriteFile(resolveContainedPath(root, `captures/${half}/canonical.json`), JSON.stringify({ file: relative(root, output), sha256: sha256(serialized), pairId }, null, 2) + "\n");
  if (candidateId) {
    const candidateReceipt = {
      schemaVersion: 1,
      candidateId,
      createdAt: now(),
      half: { file: session.outputFile, sha256: sha256(serialized), pairId },
    };
    const candidatePath = resolveContainedPath(root, `candidates/${candidateId}/candidate.json`);
    atomicWriteFile(candidatePath, `${JSON.stringify(candidateReceipt, null, 2)}\n`);
  }
  appendInvocation({
    type: "pair-capture", half, pairId, canonical: session.canonical, candidateId: candidateId ?? null,
    materializationSha256: materialization.sha256, historySha256: actual.history_sha256,
    output: relative(root, output), outputSha256: sha256(serialized), runnerPid: process.pid, testCheckout: repoRoot,
    appPid: receipt.pid, appCheckout: receipt.checkout, appCwd: live.listener.actualCwd, status: "passed",
  });
  captureSessions.delete(info);
  return final as InvestigationHalf;
}

function assertMountedJourney(journey: InvestigationJourney, materialization: Materialization, half: "before" | "after"): void {
  const [action] = materialization.snapshot.actions as Array<Record<string, any>>;
  const [transaction] = materialization.snapshot.transactions as Array<Record<string, any>>;
  const reply: any = materialization.snapshot.changes.find((change: any) => change.table_name === "ticket_replies");
  const ticket: any = materialization.snapshot.changes.find((change: any) => change.table_name === "tickets");
  const route = localPathAndQuery(journey.timelineUrl) ? new URL(journey.timelineUrl, "http://127.0.0.1") : null;
  void half;
  if (!route || route.pathname !== "/audit/timeline" ||
      [...route.searchParams.keys()].sort().join(",") !== "correlation_id,from,table,to" ||
      route.searchParams.get("from") !== "2020-01-01T00:00" || route.searchParams.get("to") !== "2099-01-01T00:00" ||
      route.searchParams.get("table") !== "ticket_replies" || route.searchParams.get("correlation_id") !== expectedCorrelation ||
      journey.navigationMode !== "strict-after" || journey.copyContext !== "transaction-history" || journey.returnMode !== "ui-links" ||
      journey.actionId !== action.id || journey.transactionId !== transaction.id || journey.replyId !== reply?.table_pk?.id ||
      journey.ticketId !== ticket?.table_pk?.id || journey.actorId !== action.actor_ref?.id ||
      journey.eventTime !== transaction.occurred_at || journey.actionInsertedAt !== action.inserted_at ||
      JSON.stringify([...journey.changeIds].sort()) !== JSON.stringify(materialization.snapshot.changes.map((change: any) => change.id).sort()) ||
      journey.copyValue !== reply.table_pk.id || journey.copyStatus !== "Copied." || journey.keyboardActivation !== true ||
      journey.filtersRestored !== true) {
    throw new Error("mounted-256 journey does not bind the strict ordinary seeded Home-to-row-history return");
  }
}

async function captureMountedHalf(info: TestInfo, journey: InvestigationJourney, session: CaptureSession): Promise<InvestigationHalf> {
  const { half, candidateId, root, relativeDir, pairId, capturedAt, receipt } = session;
  if (info.project.name !== "desktop-chromium") throw new Error("mounted-256 pair is restricted to desktop-chromium");
  const materialization = readInvestigationMaterialization();
  const live = checkMaterialization();
  const current = await assertLivePair(receipt);
  assertMountedJourney(journey, { ...materialization, snapshot: live.snapshot }, half);
  if (live.sha256 !== session.materialization.sha256 || live.history_sha256 !== session.materialization.history_sha256 ||
      live.history_change_count !== session.materialization.history_change_count ||
      !sameSource(session.live.servingSource, current.servingSource) || !sameSource(session.live.testSource, current.testSource)) {
    throw new Error("mounted-256 app source or selected materialization/history changed during the journey");
  }
  const captureRoute = new URL(journey.timelineUrl, receipt.url).toString();
  let systemObservations: Awaited<ReturnType<typeof captureMountedSystemObservations>> = [];
  let browserVersion: string | undefined;
  await withIsolatedZoomContext(chromium, async (context, page) => {
    await installControlledClipboard(page);
    await login(page);
    await page.goto(captureRoute, { waitUntil: "domcontentloaded" });
    await page.waitForFunction(() => document.querySelector("[data-phx-main]")?.classList.contains("phx-connected") === true);
    const actualBrowser = context.browser();
    if (!actualBrowser) throw new Error("Isolated mounted-256 context did not expose its actual browser identity");
    browserVersion = actualBrowser.version();
    for (const preference of ["dark", "light"] as const) {
      session.captures.push(await captureMountedLane(page, context, actualBrowser, info, session,
        `timeline-restored-${preference}`, "filtered-timeline-return", preference));
    }
    systemObservations = await captureMountedSystemObservations(page, context, actualBrowser, info, session);
  });
  const selected = live.snapshot;
  if (!browserVersion) throw new Error("Isolated mounted-256 context did not report its running browser version");
  const [action] = selected.actions as Array<Record<string, any>>;
  const [transaction] = selected.transactions as Array<Record<string, any>>;
  const manifest: InvestigationHalf = {
    schemaVersion: 2,
    contract: "mounted-256",
    half,
    capturedAt,
    canonical: session.canonical,
    ...(candidateId ? { candidateId } : {}),
    pairId,
    materializationSha256: live.sha256,
    historySha256: live.history_sha256,
    historyChangeCount: live.history_change_count,
    selected: {
      database: selected.database,
      partition: mountedPartition,
      httpPort: receipt.port,
      actionId: action.id,
      actionName: action.name,
      transactionId: transaction.id,
      changeIds: selected.changes.map((change: any) => change.id).sort(),
      replyId: selected.changes.find((change: any) => change.table_name === "ticket_replies")!.table_pk.id,
      ticketId: selected.changes.find((change: any) => change.table_name === "tickets")!.table_pk.id,
      actorId: action.actor_ref.id,
      eventTime: transaction.occurred_at,
      actionInsertedAt: action.inserted_at,
    },
    server: { pid: receipt.pid, port: receipt.port, sourceHeadAtStart: receipt.source_head, servingSource: current.servingSource },
    testSource: current.testSource,
    instrumentationSource: mountedInstrumentationIdentity(resolve(repoRoot, "examples/threadline_phoenix")),
    fixtureSource: mountedFixtureIdentity(resolve(repoRoot, "examples/threadline_phoenix")),
    app: { pid: receipt.pid, port: receipt.port, url: receipt.url, checkout: receipt.checkout, cwd: current.listener.actualCwd,
      dbHost: receipt.db_host, dbPort: receipt.db_port, pgSystemId: receipt.pg_system_id },
    additionalRuntimeSources: current.additionalRuntimeSources,
    browser: { project: info.project.name, version: browserVersion, playwright: playwrightVersion() },
    journey,
    captures: session.captures,
    systemObservations,
  } as InvestigationHalf;
  const output = resolveContainedPath(root, session.outputFile);
  mkdirSync(dirname(output), { recursive: true, mode: 0o700 });
  const serialized = `${JSON.stringify(manifest, null, 2)}\n`;
  assertNoCanaryLeak(canary, output, serialized);
  writeFileSync(output, serialized, { flag: "wx", mode: 0o600 });
  if (session.canonical) {
    const pointer = resolveContainedPath(root, `captures/${half}/canonical.json`);
    writeFileSync(pointer, JSON.stringify({ file: relative(root, output), sha256: sha256(serialized), pairId }, null, 2) + "\n", { flag: "wx", mode: 0o600 });
  }
  if (candidateId) {
    const candidateReceipt = { schemaVersion: 1, contract: "mounted-256", candidateId, createdAt: now(),
      half: { file: session.outputFile, sha256: sha256(serialized), pairId } };
    const candidatePath = resolveContainedPath(root, `candidates/${candidateId}/candidate.json`);
    writeFileSync(candidatePath, `${JSON.stringify(candidateReceipt, null, 2)}\n`, { flag: "wx", mode: 0o600 });
  }
  appendInvocation({ type: "pair-capture", contract: "mounted-256", half, pairId, canonical: session.canonical,
    candidateId: candidateId ?? null, materializationSha256: live.sha256, historySha256: live.history_sha256,
    output: relative(root, output), outputSha256: sha256(serialized), runnerPid: process.pid,
    appPid: receipt.pid, appCheckout: receipt.checkout, appCwd: current.listener.actualCwd, status: "passed" });
  captureSessions.delete(info);
  return manifest;
}

function validDigest(value: unknown): value is string {
  return typeof value === "string" && digestPattern.test(value);
}

function validAssetIdentity(value: any): boolean {
  return validDigest(value?.sha256) && Number.isInteger(value?.bytes) && value.bytes > 0;
}

function validCandidateId(value: unknown): value is string {
  return typeof value === "string" && /^[A-Za-z0-9][A-Za-z0-9._-]{0,63}$/.test(value);
}

function capturedFileBelongsToHalf(file: unknown, half: "before" | "after", candidateId?: string): boolean {
  if (typeof file !== "string" || !file || isAbsolute(file) || /^[A-Za-z]:[\\/]/.test(file)) return false;
  const parts = file.split(/[\\/]+/);
  const prefix = candidateId ? ["candidates", candidateId, "captures", half] : ["captures", half];
  return prefix.every((part, index) => parts[index] === part) && !parts.includes("..") && !parts.includes(".");
}

function validSourceIdentity(value: any, requireCompleteInventory = false): boolean {
  if (!value?.files || typeof value.files !== "object" || Array.isArray(value.files) || Object.keys(value.files).length === 0) return false;
  if (requireCompleteInventory && JSON.stringify(Object.keys(value.files).sort()) !== JSON.stringify([...productionSources].sort())) return false;
  return Object.entries(value.files).every(([path, asset]: [string, any]) => Boolean(path) && validAssetIdentity(asset));
}

function validBrowserCondition(condition: any, browser: any): boolean {
  return condition?.project === browser.project && condition?.browser === browser.version &&
    condition?.playwright === browser.playwright && condition?.reducedMotion === true &&
    condition?.browserZoom === "unverified" && condition?.viewport?.width === 1280 &&
    condition?.viewport?.height === 900 && condition?.viewport?.dpr === 1;
}

function localPathAndQuery(value: unknown): value is string {
  return typeof value === "string" && value.startsWith("/") && !value.startsWith("//") &&
    !value.includes("\\") && !/[\u0000-\u0020#]/.test(value);
}

function exactAfterContext(url: URL, timeline: URL, history: boolean): boolean {
  const keys = ["origin", "from", "to", "table", "correlation_id", ...(history ? ["as_of"] : [])].sort();
  return JSON.stringify([...url.searchParams.keys()].sort()) === JSON.stringify(keys) &&
    url.searchParams.get("origin") === "timeline" &&
    ["from", "to", "table", "correlation_id"].every((key) => url.searchParams.get(key) === timeline.searchParams.get(key)) &&
    (!history || Number.isFinite(Date.parse(url.searchParams.get("as_of") ?? "")));
}

function captureRouteWithoutAfterContext(route: string): string {
  const url = new URL(route, "http://127.0.0.1");
  for (const key of ["origin", "from", "to", "table", "correlation_id"]) url.searchParams.delete(key);
  return url.pathname + url.search;
}

function validateHalf(value: any, expectedHalf: "before" | "after") {
  if (value?.contract === "mounted-256") return validateMountedHalf(value, expectedHalf);
  const selected = value?.selected;
  const browser = value?.browser;
  const journey = value?.journey;
  const candidateId = value?.candidateId;
  const isCandidate = candidateId !== undefined;
  const mode = journey?.navigationMode ?? (expectedHalf === "before" && !isCandidate ? "legacy-before" : undefined);
  if (expectedHalf === "after" && (mode !== "strict-after" || journey?.copyContext !== "transaction-history" || journey?.returnMode !== "ui-links")) {
    throw new Error("After proof must use strict transaction-history copy and UI-link return; legacy browser-back evidence is insufficient");
  }
  const route = localPathAndQuery(journey?.timelineUrl) ? new URL(journey.timelineUrl, "http://127.0.0.1") : null;
  const routeKeys = route ? [...route.searchParams.keys()].sort().join(",") : "";
  if (!value || value.schemaVersion !== 1 || value.half !== expectedHalf ||
      (isCandidate && (!validCandidateId(candidateId) || expectedHalf !== "before" || value.canonical !== false)) ||
      (!isCandidate && expectedHalf === "before" && value.canonical !== true) ||
      (expectedHalf === "after" && typeof value.canonical !== "boolean") ||
      typeof value.pairId !== "string" || !value.pairId || !validDigest(value.materializationSha256) ||
      !Number.isFinite(Date.parse(value.capturedAt)) || selected?.database !== expectedDatabase || selected?.partition !== expectedPartition ||
      !Number.isInteger(selected?.httpPort) || selected.httpPort < 1 || selected.httpPort > 65535 || forbiddenAppPorts.has(selected.httpPort) ||
      !selected?.actionId || selected.actionName !== expectedAction || !selected?.transactionId ||
      !Array.isArray(selected.changeIds) || selected.changeIds.length !== 2 || new Set(selected.changeIds).size !== 2 ||
      !selected?.replyId || !selected?.ticketId || !selected?.actorId ||
      !Number.isFinite(Date.parse(selected.eventTime)) || !Number.isFinite(Date.parse(selected.actionInsertedAt)) ||
      Date.parse(selected.eventTime) === Date.parse(selected.actionInsertedAt) ||
      ((expectedHalf === "after" || isCandidate) && (!validDigest(value.historySha256) || !Number.isInteger(value.historyChangeCount) || value.historyChangeCount < 3)) ||
      !Number.isInteger(value.server?.pid) || value.server.pid <= 0 || value.server?.port !== selected.httpPort ||
      !/^[a-f0-9]{40}$/.test(value.server?.sourceHeadAtStart ?? "") ||
      !validSourceIdentity(value.testSource) || !validSourceIdentity(value.server?.servingSource) ||
      !sameSource(value.testSource, value.server.servingSource) ||
      browser?.project !== "desktop-chromium" || !browser.version || !browser.playwright ||
      !journey || journey.actionId !== selected.actionId || journey.transactionId !== selected.transactionId ||
      JSON.stringify([...(journey.changeIds ?? [])].sort()) !== JSON.stringify([...selected.changeIds].sort()) ||
      journey.replyId !== selected.replyId || journey.ticketId !== selected.ticketId || journey.actorId !== selected.actorId ||
      journey.eventTime !== selected.eventTime || journey.actionInsertedAt !== selected.actionInsertedAt ||
      journey.copyValue !== selected.replyId || journey.copyStatus !== "Copied." || journey.keyboardActivation !== true ||
      (expectedHalf === "before" && mode !== "legacy-before") ||
      (expectedHalf === "after" && (mode !== "strict-after" || journey.copyContext !== "transaction-history" || journey.returnMode !== "ui-links")) ||
      journey.filtersRestored !== true || !route || route.pathname !== "/audit/timeline" || routeKeys !== "correlation_id,from,table,to" ||
      route.searchParams.get("from") !== "2020-01-01T00:00" || route.searchParams.get("to") !== "2099-01-01T00:00" ||
      route.searchParams.get("table") !== "ticket_replies" || route.searchParams.get("correlation_id") !== expectedCorrelation ||
      !Array.isArray(value.captures) ||
      value.captures.length !== (isCandidate || expectedHalf === "after" ? 8 : 2) ||
      !Array.isArray(value.systemObservations) || value.systemObservations.length !== 2) {
    throw new Error(`Invalid or incomplete ${expectedHalf} investigation half`);
  }
  if (expectedHalf === "after") {
    const additional = value.additionalRuntimeSources;
    assertAdditionalSourceFreshness(additional?.launched, additional?.serving, additional?.test);
  }
  const ids = new Set(value.captures.map((capture: any) => capture?.id));
  const expectedIds = isCandidate || expectedHalf === "after"
    ? ["transaction-dark", "transaction-light", "ticket-prior-dark", "ticket-prior-light", "reply-history-dark", "reply-history-light", "timeline-restored-dark", "timeline-restored-light"]
    : ["timeline-restored-dark", "timeline-restored-light"];
  if (ids.size !== expectedIds.length || expectedIds.some((id) => !ids.has(id))) {
    throw new Error(`${expectedHalf} half lacks matching route-state shell and content captures`);
  }
  for (const capture of value.captures) {
    const theme = capture.id.endsWith("dark") ? "dark" : "light";
    const fontNames = Object.keys(capture.assets?.fonts ?? {}).sort();
    const routeFor = (id: string) => {
      if (!localPathAndQuery(capture.route)) return false;
      if (id.startsWith("timeline-restored-")) return capture.route === journey.timelineUrl && capture.state === "filtered-timeline-return";
      if (id.startsWith("transaction-")) {
        const url = new URL(capture.route, "http://127.0.0.1");
        return url.pathname === `/audit/transactions/${selected.transactionId}` && capture.state === "transaction-detail" &&
          (expectedHalf === "after" ? exactAfterContext(url, route!, false) : url.search === "");
      }
      if (id.startsWith("ticket-prior-")) {
        const url = new URL(capture.route, "http://127.0.0.1");
        return url.pathname === `/audit/transactions/${selected.transactionId}/history/tickets/${selected.ticketId}` &&
          url.searchParams.has("as_of") && capture.state === "prior-ticket-history-snapshot" &&
          (expectedHalf !== "after" || exactAfterContext(url, route!, true));
      }
      if (id.startsWith("reply-history-") && mode === "strict-after") {
        const url = new URL(capture.route, "http://127.0.0.1");
        return url.pathname === `/audit/transactions/${selected.transactionId}/history/ticket_replies/${selected.replyId}` &&
          exactAfterContext(url, route!, true) && Date.parse(url.searchParams.get("as_of")!) === Date.parse(selected.eventTime) &&
          capture.state === "transaction-origin-reply-history";
      }
      if (id.startsWith("reply-history-") && mode === "legacy-before") {
        const url = new URL(capture.route, "http://127.0.0.1");
        return url.pathname === `/audit/rows/ticket_replies/${selected.replyId}` && url.searchParams.get("origin") === "timeline" &&
          url.searchParams.get("from") === "2020-01-01T00:00" && url.searchParams.get("to") === "2099-01-01T00:00" &&
          url.searchParams.get("table") === "ticket_replies" && url.searchParams.get("correlation_id") === expectedCorrelation &&
          capture.state === "timeline-origin-reply-history";
      }
      return false;
    };
    if (!capture.route || !routeFor(capture.id) ||
        !validBrowserCondition(capture.condition, browser) || capture.condition.preference !== theme ||
        capture.condition.mountedTheme !== theme || capture.condition.effectiveTheme !== theme || capture.condition.systemScheme !== "dark" ||
        !capturedFileBelongsToHalf(capture.shell?.file, expectedHalf, candidateId) || !validAssetIdentity(capture.shell) ||
        !capturedFileBelongsToHalf(capture.content?.file, expectedHalf, candidateId) || !validAssetIdentity(capture.content) ||
        !capturedFileBelongsToHalf(capture.observation?.file, expectedHalf, candidateId) || !validAssetIdentity(capture.observation) ||
        capture.assets?.fontFaceCount !== (expectedHalf === "before" ? legacyEmbeddedFonts.length : embeddedFonts.length) ||
        JSON.stringify(fontNames) !== JSON.stringify((expectedHalf === "before" ? legacyEmbeddedFonts : embeddedFonts).map(([, , file]) => file).sort()) ||
        (expectedHalf === "after" && JSON.stringify(capture.assets?.fontFaces) !== JSON.stringify(embeddedFonts.map(([family, weight, file]) => ({ family, weight, file })))) ||
        !validDigest(capture.assets?.stylesheetSha256) || !validDigest(capture.assets?.inlineScriptSha256) ||
        !validDigest(capture.assets?.svgMarkupSha256) || !Number.isInteger(capture.assets?.svgCount) || capture.assets.svgCount <= 0 ||
        !Object.values(capture.assets.fonts).every((font: any) => validAssetIdentity(font))) {
      throw new Error(`${expectedHalf} half has incomplete or incomparable browser/source/assets evidence`);
    }
  }
  const expectedSystemIds = ["system-dark", "system-light"];
  for (const [index, observation] of value.systemObservations.entries()) {
    const system = index === 0 ? "dark" : "light";
    if (observation.id !== expectedSystemIds[index] || !capturedFileBelongsToHalf(observation.file, expectedHalf, candidateId) ||
        !validDigest(observation.sha256) || observation.condition?.project !== browser.project ||
        observation.condition?.browser !== browser.version || observation.condition?.playwright !== browser.playwright ||
        observation.condition?.preference !== "system" || observation.condition?.mountedTheme !== "system" ||
        observation.condition?.effectiveTheme !== system || observation.condition?.systemScheme !== system ||
        observation.condition?.reducedMotion !== true || observation.condition?.browserZoom !== "unverified" ||
        observation.condition?.viewport?.width !== 1280 || observation.condition?.viewport?.height !== 900 || observation.condition?.viewport?.dpr !== 1) {
      throw new Error(`${expectedHalf} half lacks matched dark/light system-preference observations`);
    }
  }
  return value;
}

function exactMountedRoute(routeValue: unknown, selected: any, journeyRoute: URL, capture: any): boolean {
  if (!localPathAndQuery(routeValue)) return false;
  const route = new URL(routeValue, "http://127.0.0.1");
  const hasTimelineContext = (includeAsOf: boolean) => exactAfterContext(route, journeyRoute, includeAsOf);
  if (capture.id.startsWith("home-")) return route.pathname === "/audit" && route.search === "" && capture.state === "home-start";
  if (capture.id.startsWith("transaction-")) {
    return route.pathname === `/audit/transactions/${selected.transactionId}` && capture.state === "transaction-detail" && hasTimelineContext(false);
  }
  if (capture.id.startsWith("ticket-prior-")) {
    return route.pathname === `/audit/transactions/${selected.transactionId}/history/tickets/${selected.ticketId}` &&
      capture.state === "prior-ticket-history-snapshot" && hasTimelineContext(true);
  }
  if (capture.id.startsWith("reply-history-")) {
    return route.pathname === `/audit/transactions/${selected.transactionId}/history/ticket_replies/${selected.replyId}` &&
      capture.state === "transaction-origin-reply-history" && hasTimelineContext(true) &&
      Date.parse(route.searchParams.get("as_of") ?? "") === Date.parse(selected.eventTime);
  }
  if (capture.id.startsWith("row-history-")) {
    return route.pathname === `/audit/rows/ticket_replies/${selected.replyId}` &&
      capture.state === "first-class-row-history" && hasTimelineContext(false);
  }
  if (capture.id.startsWith("timeline-restored-")) {
    return route.pathname + route.search === journeyRoute.pathname + journeyRoute.search && capture.state === "filtered-timeline-return";
  }
  return false;
}

function normalizeMountedCondition(condition: any) {
  const { zoomObservation, ...stable } = condition;
  return {
    ...stable,
    zoomObservation: zoomObservation ? { url: zoomObservation.url, zoomFactor: zoomObservation.zoomFactor } : null,
  };
}

function validateMountedHalf(value: any, expectedHalf: "before" | "after") {
  const selected = value?.selected;
  const browser = value?.browser;
  const journey = value?.journey;
  const candidateId = value?.candidateId;
  const isCandidate = candidateId !== undefined;
  const journeyRoute = localPathAndQuery(journey?.timelineUrl) ? new URL(journey.timelineUrl, "http://127.0.0.1") : null;
  const expectedCandidate = expectedHalf === "before" && isCandidate;
  if (!value || value.contract !== "mounted-256" || value.schemaVersion !== 2 || value.half !== expectedHalf ||
      (isCandidate && (!validCandidateId(candidateId) || expectedHalf !== "before" || value.canonical !== false)) ||
      (!isCandidate && expectedHalf === "before" && value.canonical !== true) ||
      (expectedHalf === "after" && value.canonical !== true) ||
      typeof value.pairId !== "string" || !value.pairId || !validDigest(value.materializationSha256) ||
      !validDigest(value.historySha256) || !Number.isInteger(value.historyChangeCount) || value.historyChangeCount < 3 ||
      !Number.isFinite(Date.parse(value.capturedAt)) || selected?.database !== mountedDatabase || selected?.partition !== mountedPartition ||
      !Number.isInteger(selected?.httpPort) || selected.httpPort < 1 || selected.httpPort > 65535 || forbiddenAppPorts.has(selected.httpPort) ||
      !selected.actionId || selected.actionName !== expectedAction || !selected.transactionId || !selected.replyId || !selected.ticketId || !selected.actorId ||
      !Array.isArray(selected.changeIds) || selected.changeIds.length !== 2 || new Set(selected.changeIds).size !== 2 ||
      !Number.isFinite(Date.parse(selected.eventTime)) || !Number.isFinite(Date.parse(selected.actionInsertedAt)) ||
      Date.parse(selected.eventTime) === Date.parse(selected.actionInsertedAt) ||
      !Number.isInteger(value.server?.pid) || value.server.pid <= 0 || value.server.port !== selected.httpPort ||
      !/^[a-f0-9]{40}$/.test(value.server?.sourceHeadAtStart ?? "") ||
      !validMountedProductionIdentity(value.server?.servingSource) || !validMountedProductionIdentity(value.testSource) ||
      !sameSource(value.server.servingSource, value.testSource) ||
      !validSourceIdentity(value.instrumentationSource) || !validSourceIdentity(value.fixtureSource) ||
      JSON.stringify(Object.keys(value.instrumentationSource.files).sort()) !== JSON.stringify([...mountedInstrumentationFiles].sort()) ||
      JSON.stringify(Object.keys(value.fixtureSource.files).sort()) !== JSON.stringify([...mountedFixtureFiles].sort()) ||
      !value.app || value.app.pid !== value.server.pid || value.app.port !== value.server.port || value.app.url !== `http://127.0.0.1:${value.app.port}` ||
      value.app.dbHost !== "127.0.0.1" || !Number.isInteger(value.app.dbPort) || value.app.dbPort < 1 ||
      !/^\d+$/.test(String(value.app.pgSystemId)) ||
      !journey || journey.navigationMode !== "strict-after" || journey.copyContext !== "transaction-history" || journey.returnMode !== "ui-links" ||
      journey.actionId !== selected.actionId || journey.transactionId !== selected.transactionId || journey.replyId !== selected.replyId ||
      journey.ticketId !== selected.ticketId || journey.actorId !== selected.actorId || journey.eventTime !== selected.eventTime ||
      journey.actionInsertedAt !== selected.actionInsertedAt || journey.copyValue !== selected.replyId || journey.copyStatus !== "Copied." ||
      journey.keyboardActivation !== true || journey.filtersRestored !== true ||
      JSON.stringify([...(journey.changeIds ?? [])].sort()) !== JSON.stringify([...selected.changeIds].sort()) ||
      !journeyRoute || journeyRoute.pathname !== "/audit/timeline" || [...journeyRoute.searchParams.keys()].sort().join(",") !== "correlation_id,from,table,to" ||
      journeyRoute.searchParams.get("from") !== "2020-01-01T00:00" || journeyRoute.searchParams.get("to") !== "2099-01-01T00:00" ||
      journeyRoute.searchParams.get("table") !== "ticket_replies" || journeyRoute.searchParams.get("correlation_id") !== expectedCorrelation ||
      browser?.project !== "desktop-chromium" || !browser.version || !browser.playwright ||
      !Array.isArray(value.captures) || value.captures.length !== mountedCaptureIds.length ||
      !Array.isArray(value.systemObservations) || value.systemObservations.length !== 2 ||
      (expectedHalf === "before" && !expectedCandidate)) {
    throw new Error(`Invalid or incomplete mounted-256 ${expectedHalf} half`);
  }
  if (expectedHalf === "after") assertAdditionalSourceFreshness(value.additionalRuntimeSources?.launched, value.additionalRuntimeSources?.serving, value.additionalRuntimeSources?.test);
  const ids = value.captures.map((capture: any) => capture?.id);
  if (new Set(ids).size !== mountedCaptureIds.length || mountedCaptureIds.some((id) => !ids.includes(id))) {
    throw new Error(`mounted-256 ${expectedHalf} half lacks the exact Home-to-row-history checkpoint set`);
  }
  for (const capture of value.captures) {
    const theme = capture.id.endsWith("dark") ? "dark" : "light";
    const observation = capture.condition?.zoomObservation;
    const expectedZoomUrl = `http://127.0.0.1:${selected.httpPort}${capture.route}`;
    const fontNames = Object.keys(capture.assets?.fonts ?? {}).sort();
    const regions = capture.regions;
    const validRegion = (region: any, selector: string) => region?.selector === selector &&
      region.coordinateSpace === "viewport-css-px" && region.scale === "css" &&
      [region.rect?.x, region.rect?.y, region.rect?.width, region.rect?.height, region.scroll?.x, region.scroll?.y].every(Number.isFinite) &&
      region.rect.width > 0 && region.rect.height > 0 && Number.isInteger(region.image?.width) && Number.isInteger(region.image?.height) &&
      region.image.width > 0 && region.image.height > 0 && Math.abs(region.image.width - Math.round(region.rect.width)) <= 1 &&
      Math.abs(region.image.height - Math.round(region.rect.height)) <= 1 && typeof region.clipping?.ancestorSelector === "string" &&
      typeof region.clipping?.overflowX === "string" && typeof region.clipping?.overflowY === "string";
    if (!mountedCaptureIds.some((id) => id === capture.id) || !exactMountedRoute(capture.route, selected, journeyRoute!, capture) ||
        capture.condition?.project !== browser.project || capture.condition?.browser !== browser.version ||
        capture.condition?.playwright !== browser.playwright || capture.condition?.viewport?.width !== 1280 ||
        capture.condition?.viewport?.height !== 900 || capture.condition?.viewport?.dpr !== 1 ||
        capture.condition?.preference !== theme || capture.condition?.mountedTheme !== theme || capture.condition?.effectiveTheme !== theme ||
        !["dark", "light"].includes(capture.condition?.systemScheme) || capture.condition?.reducedMotion !== true || capture.condition?.browserZoom !== 1 ||
        !Number.isInteger(observation?.tabId) || observation.tabId <= 0 || observation.url !== expectedZoomUrl ||
        observation.zoomFactor !== 1 || !Number.isFinite(Date.parse(observation.observedAt)) ||
        !validAssetIdentity(capture.shell) || !capturedFileBelongsToHalf(capture.shell.file, expectedHalf, candidateId) ||
        !validAssetIdentity(capture.content) || !capturedFileBelongsToHalf(capture.content.file, expectedHalf, candidateId) ||
        !validAssetIdentity(capture.observation) || !capturedFileBelongsToHalf(capture.observation.file, expectedHalf, candidateId) ||
        !validDigest(capture.assets?.stylesheetSha256) || !validDigest(capture.assets?.inlineScriptSha256) ||
        !validDigest(capture.assets?.svgMarkupSha256) || !Number.isInteger(capture.assets?.svgCount) || capture.assets.svgCount <= 0 ||
        capture.assets.fontFaceCount !== embeddedFonts.length ||
        JSON.stringify(fontNames) !== JSON.stringify(embeddedFonts.map(([, , file]) => file).sort()) ||
        JSON.stringify(capture.assets.fontFaces) !== JSON.stringify(embeddedFonts.map(([family, weight, file]) => ({ family, weight, file }))) ||
        !Object.values(capture.assets.fonts).every((font: any) => validAssetIdentity(font)) ||
        !regions || !validRegion(regions.shell, ".threadline-ui") || !validRegion(regions.content, "#tl-main") ||
        JSON.stringify(regions.screenshotMasks) !== JSON.stringify(["time", '[data-dynamic="true"]'])) {
      throw new Error(`mounted-256 ${expectedHalf} half has incomplete zoom, route, region or asset evidence for ${capture.id}`);
    }
  }
  for (const [index, observation] of value.systemObservations.entries()) {
    const system = index === 0 ? "dark" : "light";
    const zoom = observation.condition?.zoomObservation;
    if (observation.id !== `system-${system}` || !capturedFileBelongsToHalf(observation.file, expectedHalf, candidateId) ||
        !validDigest(observation.sha256) || observation.condition?.project !== browser.project ||
        observation.condition?.browser !== browser.version || observation.condition?.playwright !== browser.playwright ||
        observation.condition?.preference !== "system" || observation.condition?.mountedTheme !== "system" ||
        observation.condition?.effectiveTheme !== system || observation.condition?.systemScheme !== system ||
        observation.condition?.viewport?.width !== 1280 || observation.condition?.viewport?.height !== 900 ||
        observation.condition?.viewport?.dpr !== 1 || observation.condition?.reducedMotion !== true ||
        observation.condition?.browserZoom !== 1 || zoom?.zoomFactor !== 1 || !Number.isInteger(zoom?.tabId) ||
        zoom.url !== `http://127.0.0.1:${selected.httpPort}${observation.route}` || !Number.isFinite(Date.parse(zoom.observedAt))) {
      throw new Error(`mounted-256 ${expectedHalf} half lacks actual 100% system preference observation for ${system}`);
    }
  }
  return value;
}

function readContainedRegularFile(root: string, relativePath: string): Buffer {
  const actualRoot = realpathSync(root);
  const file = resolveContainedPath(actualRoot, relativePath);
  let stat;
  try {
    stat = lstatSync(file);
  } catch (error) {
    if ((error as NodeJS.ErrnoException).code === "ENOENT") {
      throw new Error(`Evidence file is missing from its private root: ${relativePath}`);
    }
    throw error;
  }
  if (!stat.isFile() || stat.isSymbolicLink()) throw new Error(`Evidence reference is not a regular file: ${relativePath}`);
  const actualFile = realpathSync(file);
  if (actualFile !== actualRoot && !actualFile.startsWith(`${actualRoot}${sep}`)) {
    throw new Error(`Evidence reference resolves outside its private root: ${relativePath}`);
  }
  return readFileSync(actualFile);
}

function assertEvidenceIdentity(root: string, relativePath: string, identity: AssetIdentity): void {
  const bytes = readContainedRegularFile(root, relativePath);
  if (sha256(bytes) !== identity.sha256 || (identity.bytes !== undefined && bytes.byteLength !== identity.bytes)) {
    throw new Error(`Evidence bytes do not match recorded digest/length: ${relativePath}`);
  }
}

export function assertInvestigationCaptureFiles(root: string, half: unknown): number {
  const value = half as any;
  const validated = validateHalf(value, value?.half);
  let files = 0;
  for (const capture of validated.captures as any[]) {
    for (const identity of [capture.shell, capture.content, capture.observation]) {
      assertEvidenceIdentity(root, identity.file, identity);
      files += 1;
    }
  }
  for (const observation of validated.systemObservations as any[]) {
    assertEvidenceIdentity(root, observation.file, observation);
    files += 1;
  }
  return files;
}

export function validateBeforeCandidateReceipt(root: string, candidateId: string, live: LiveMaterialization): InvestigationHalf {
  if (!validCandidateId(candidateId)) throw new Error("Invalid before-candidate selector");
  const candidateBytes = readContainedRegularFile(root, `candidates/${candidateId}/candidate.json`);
  const candidate = JSON.parse(candidateBytes.toString("utf8")) as {
    schemaVersion: number; contract?: string; candidateId: string; createdAt: string;
    half: { file: string; sha256: string; pairId: string };
  };
  if (candidate.schemaVersion !== 1 || candidate.candidateId !== candidateId || !Number.isFinite(Date.parse(candidate.createdAt)) ||
      candidate.half?.file !== `candidates/${candidateId}/captures/before/half.json` ||
      (process.env.THREADLINE_INVESTIGATION_PAIR_CONTRACT === "mounted-256" && candidate.contract !== "mounted-256") ||
      !validDigest(candidate.half?.sha256) || !candidate.half?.pairId) {
    throw new Error("Selected before candidate receipt has invalid identity or custody metadata");
  }
  const bytes = readContainedRegularFile(root, candidate.half.file);
  if (sha256(bytes) !== candidate.half.sha256) throw new Error("Selected before candidate capsule digest does not match its file");
  const before = validateHalf(JSON.parse(bytes.toString("utf8")), "before");
  if (before.candidateId !== candidateId || before.canonical !== false || candidate.half.pairId !== before.pairId) {
    throw new Error("Selected before candidate identity does not match its capsule");
  }
  assertInvestigationCaptureFiles(root, before);
  assertSelectedFields(before.selected, live.snapshot);
  if (before.materializationSha256 !== live.sha256 || before.historySha256 !== live.history_sha256 ||
      before.historyChangeCount !== live.history_change_count) {
    throw new Error("Selected before candidate materialization/history fingerprint differs from live rows");
  }
  return before as InvestigationHalf;
}

export function assertInvestigationPair(before: unknown, after: unknown) {
  const beforeIsMounted = (before as any)?.contract === "mounted-256";
  const afterIsMounted = (after as any)?.contract === "mounted-256";
  if (beforeIsMounted || afterIsMounted) {
    if (!beforeIsMounted || !afterIsMounted) throw new Error("mounted-256 evidence cannot be paired with a historical capture contract");
    const b: any = validateHalf(before, "before");
    const a: any = validateHalf(after, "after");
    if (a.canonical !== true || b.canonical !== false || b.pairId === a.pairId) {
      throw new Error("mounted-256 pair must have distinct before candidate and canonical after identities");
    }
    for (const key of ["database", "partition", "httpPort", "actionId", "actionName", "transactionId", "replyId", "ticketId", "actorId", "eventTime", "actionInsertedAt"] as const) {
      if (b.selected[key] !== a.selected[key]) throw new Error(`mounted-256 pair mismatch: selected.${key}`);
    }
    if (JSON.stringify([...b.selected.changeIds].sort()) !== JSON.stringify([...a.selected.changeIds].sort()) ||
        b.materializationSha256 !== a.materializationSha256 || b.historySha256 !== a.historySha256 ||
        b.historyChangeCount !== a.historyChangeCount || b.journey.timelineUrl !== a.journey.timelineUrl ||
        b.browser.project !== a.browser.project || b.browser.version !== a.browser.version || b.browser.playwright !== a.browser.playwright ||
        !sameMountedInstrumentation(b.instrumentationSource, a.instrumentationSource) || !sameSource(b.fixtureSource, a.fixtureSource) ||
        !sameMountedAppIdentity(b.app, a.app) || JSON.stringify(b.journey) !== JSON.stringify(a.journey)) {
      throw new Error("mounted-256 selected source, fixture, route, app/DB identity or materialization differs between halves");
    }
    const beforeById = new Map(b.captures.map((capture: any) => [capture.id, capture]));
    for (const capture of a.captures as any[]) {
      const previous: any = beforeById.get(capture.id);
      if (!previous || previous.route !== capture.route || previous.state !== capture.state ||
          JSON.stringify(normalizeMountedCondition(previous.condition)) !== JSON.stringify(normalizeMountedCondition(capture.condition)) ||
          previous.regions.shell.selector !== capture.regions.shell.selector || previous.regions.content.selector !== capture.regions.content.selector ||
          previous.regions.shell.coordinateSpace !== capture.regions.shell.coordinateSpace || previous.regions.content.coordinateSpace !== capture.regions.content.coordinateSpace ||
          previous.regions.shell.scale !== capture.regions.shell.scale || previous.regions.content.scale !== capture.regions.content.scale ||
          JSON.stringify(previous.regions.screenshotMasks) !== JSON.stringify(capture.regions.screenshotMasks) ||
          JSON.stringify(previous.regions.shell.clipping) !== JSON.stringify(capture.regions.shell.clipping) ||
          JSON.stringify(previous.regions.content.clipping) !== JSON.stringify(capture.regions.content.clipping)) {
        throw new Error(`mounted-256 capture route, condition or region identity differs for ${capture.id}`);
      }
    }
    if (JSON.stringify(b.systemObservations.map((v: any) => normalizeMountedCondition(v.condition))) !==
        JSON.stringify(a.systemObservations.map((v: any) => normalizeMountedCondition(v.condition)))) {
      throw new Error("mounted-256 system preference or browser condition differs between halves");
    }
    return { matched: true as const, contract: "mounted-256" as const, pairId: `${b.pairId}/${a.pairId}`, materializationSha256: b.materializationSha256 };
  }
  const b: any = validateHalf(before, "before");
  const a: any = validateHalf(after, "after");
  if (a.canonical !== true) throw new Error("After pair half must be the selected canonical capture");
  if (b.pairId === a.pairId) throw new Error("Before and after captures must have distinct pair identities");
  if (a.journey.navigationMode !== "strict-after" || a.journey.copyContext !== "transaction-history" || a.journey.returnMode !== "ui-links") {
    throw new Error("After proof must use strict transaction-history copy and UI-link return; legacy browser-back evidence is insufficient");
  }
  const keys = ["database", "partition", "httpPort", "actionId", "actionName", "transactionId", "replyId", "ticketId", "actorId", "eventTime", "actionInsertedAt"] as const;
  for (const key of keys) if (b.selected[key] !== a.selected[key]) throw new Error(`Pair mismatch: selected.${key}`);
  if (JSON.stringify([...b.selected.changeIds].sort()) !== JSON.stringify([...a.selected.changeIds].sort()) ||
      b.materializationSha256 !== a.materializationSha256 || b.historySha256 !== a.historySha256 ||
      b.historyChangeCount !== a.historyChangeCount || b.journey.timelineUrl !== a.journey.timelineUrl ||
      b.browser.version !== a.browser.version || b.browser.playwright !== a.browser.playwright ||
      b.browser.project !== a.browser.project) throw new Error("Pair materialization or browser identity differs between halves");
  const byId = new Map(b.captures.map((capture: any) => [capture.id, capture]));
  for (const capture of a.captures as any[]) {
    const previous: any = byId.get(capture.id);
    const routeMayDiffer = capture.id.startsWith("reply-history-");
    const comparableRoute = capture.id.startsWith("transaction-") || capture.id.startsWith("ticket-prior-")
      ? captureRouteWithoutAfterContext(capture.route) : capture.route;
    if (!previous || (!routeMayDiffer && (previous.route !== comparableRoute || previous.state !== capture.state)) ||
        JSON.stringify(previous.condition) !== JSON.stringify(capture.condition)) {
      throw new Error(`Pair capture condition or route differs for ${capture.id}`);
    }
  }
  if (JSON.stringify(b.systemObservations.map((v: any) => v.condition)) !== JSON.stringify(a.systemObservations.map((v: any) => v.condition))) {
    throw new Error("System preference/effective scheme observations differ between halves");
  }
  return { matched: true as const, pairId: `${b.pairId}/${a.pairId}`, materializationSha256: b.materializationSha256 };
}

export type InvestigationReviewBinding = {
  readonly reviewedRevision: string;
  readonly beforeCandidateId: string;
  readonly beforeHalfSha256: string;
  readonly afterFile: string;
  readonly afterSha256: string;
  readonly servingSource: SourceIdentity;
  readonly additionalRuntimeSources: InvestigationHalf["additionalRuntimeSources"];
};

// This checks custody and disposition, not the quality of independent judgment.
export function assertInvestigationReview(value: unknown, expected: InvestigationReviewBinding) {
  const review: any = value;
  if (review?.schemaVersion !== 1 || review.status !== "accepted" ||
      !/^[a-f0-9]{40}$/.test(review.reviewedRevision ?? "") ||
      !validDigest(review.beforeHalfSha256) || !validDigest(review.afterSha256) ||
      JSON.stringify(review.binding) !== JSON.stringify(expected) ||
      review.reviewedRevision !== expected.reviewedRevision ||
      review.beforeHalfSha256 !== expected.beforeHalfSha256 || review.afterSha256 !== expected.afterSha256) {
    throw new Error("Independent review is missing, unaccepted or bound to different source/capture bytes");
  }
  const roles = ["source-copy-security", "visual"];
  if (!Array.isArray(review.reviewers) || review.reviewers.length !== roles.length ||
      roles.some((role) => review.reviewers.filter((r: any) => r.role === role && r.status === "passed" &&
        typeof r.artifact?.file === "string" && validDigest(r.artifact.sha256)).length !== 1)) {
    throw new Error("Independent source/copy/security and visual review artifacts are required");
  }
  if (!Array.isArray(review.findings) || review.findings.some((finding: any) =>
    !["low", "medium", "high", "critical"].includes(finding.severity) ||
    (["high", "critical"].includes(finding.severity) && finding.disposition !== "resolved"))) {
    throw new Error("Independent review contains an unresolved high/critical finding or invalid disposition");
  }
  return { reviewIdentityMatched: true as const, judgment: "independent reviewer artifacts; identity check only" };
}

export function verifyBeforeReceipt() {
  const root = pairRoot();
  const candidateId = process.env.THREADLINE_PHASE250_PAIR_CANDIDATE;
  if (!validCandidateId(candidateId)) throw new Error(process.env.THREADLINE_INVESTIGATION_PAIR_CONTRACT === "mounted-256"
    ? "Select the fresh mounted-256 before candidate with THREADLINE_PHASE250_PAIR_CANDIDATE"
    : "Select the parent-reviewed complete Phase250 before candidate with THREADLINE_PHASE250_PAIR_CANDIDATE");
  const live = checkMaterialization();
  const before = validateBeforeCandidateReceipt(root, candidateId, live);
  const captureFileCount = before.captures.length * 3 + before.systemObservations.length;
  const receipt = readAppReceipt();
  const custody = inspectOwnedListener(receipt);
  const mounted = process.env.THREADLINE_INVESTIGATION_PAIR_CONTRACT === "mounted-256";
  const servingSource = mounted ? mountedProductionIdentity(receipt.checkout) : sourceIdentity(receipt.checkout);
  const testSource = mounted ? mountedProductionIdentity(repoRoot) : sourceIdentity(repoRoot);
  if (mounted) assertMountedSourceFreshness(receipt.launched_source, servingSource, testSource);
  else assertLaunchedSourceFreshness(receipt.launched_source, servingSource, testSource);
  if (process.env.THREADLINE_INVESTIGATION_PAIR_CONTRACT === "mounted-256") {
    assertMountedAppPgBinding(receipt);
    if (receipt.pg_system_id !== mountedSystemIdentifier() || !sameSource(receipt.instrumentation_source!, mountedInstrumentationIdentity(resolve(repoRoot, "examples/threadline_phoenix"))) ||
        !sameSource(receipt.fixture_source!, mountedFixtureIdentity(resolve(repoRoot, "examples/threadline_phoenix")))) {
      throw new Error("mounted-256 baseline is not bound to its current PostgreSQL, instrumentation and fixture identities");
    }
    const status = execFileSync("node", ["-e", "fetch(process.argv[1] + '/users/log_in').then(r => process.stdout.write(String(r.status))).catch(() => process.exit(1))", receipt.url], { encoding: "utf8", timeout: 7_000 }).trim();
    if (status !== "200") throw new Error(`mounted-256 retained app readiness returned HTTP ${status || "no response"}`);
  }
  if (live.sha256 !== before.materializationSha256 || live.history_sha256 !== before.historySha256 ||
      live.history_change_count !== before.historyChangeCount || receipt.port !== before.selected.httpPort ||
      realpathSync(custody.actualCwd) !== realpathSync(appWorkingDirectory(receipt))) {
    throw new Error("Selected before candidate is not bound to the current pair rows/history and retained serving app");
  }
  const result = {
    candidateIntegrity: true,
    parentAcceptance: false,
    candidateId,
    pairId: before.pairId,
    materializationSha256: live.sha256,
    historySha256: live.history_sha256,
    historyChangeCount: live.history_change_count,
    captureFileCount,
    source: process.env.THREADLINE_INVESTIGATION_PAIR_CONTRACT === "mounted-256"
      ? "task-owned loopback app/DB identity, exact current source and fixture inventories, live selected rows/history and immutable capture bytes"
      : "startup-bound runtime inventory, selected live rows/history and capture bytes",
    ...(process.env.THREADLINE_INVESTIGATION_PAIR_CONTRACT === "mounted-256" ? {
      contract: "mounted-256", appPid: receipt.pid, appPort: receipt.port, database: receipt.database,
      pgSystemId: receipt.pg_system_id, instrumentationSha256: sha256(JSON.stringify(receipt.instrumentation_source)),
      fixtureSha256: sha256(JSON.stringify(receipt.fixture_source)),
    } : {}),
  };
  appendInvocation({ type: "check-before", ...result, status: "passed" });
  return result;
}

export async function capturePhase250GateObservation(
  page: Page,
  browser: Browser,
  info: TestInfo,
  gate: "theme" | "fonts-loaded" | "fonts-disabled",
  renderedChecks?: Readonly<Record<string, unknown>>,
) {
  const root = pairRoot();
  const receipt = readAppReceipt();
  const live = await assertLivePair(receipt);
  if (info.project.name !== "desktop-chromium" || process.pid === receipt.pid) {
    throw new Error("Phase250 browser observations require the selected desktop project and a separate test process");
  }
  const condition = await observeCondition(page, browser, info);
  const assets = await pageAssetIdentity(page, receipt.checkout, gate === "fonts-disabled");
  const id = `${gate}-${randomUUID()}`;
  const outputDir = resolve(root, "gates", gate);
  mkdirSync(outputDir, { recursive: true, mode: 0o700 });
  const shellPath = resolveContainedPath(outputDir, `${id}-shell.png`);
  const contentPath = resolveContainedPath(outputDir, `${id}-content.png`);
  await page.locator(".threadline-ui").first().screenshot({ path: shellPath, animations: "disabled", scale: "css" });
  await page.locator("#tl-main").screenshot({
    path: contentPath,
    animations: "disabled",
    scale: "css",
    mask: [page.locator("time"), page.locator('[data-dynamic="true"]')],
    maskColor: condition.effectiveTheme === "light" ? "#F8FAFC" : "#0B1020",
  });
  const shellBytes = readFileSync(shellPath);
  const contentBytes = readFileSync(contentPath);
  assertNoCanaryLeak(canary, shellPath, shellBytes);
  assertNoCanaryLeak(canary, contentPath, contentBytes);
  const imageIdentity = (file: string, bytes: Buffer) => ({ file: relative(root, file), sha256: sha256(bytes), bytes: bytes.byteLength });
  const observation = {
    gate, id, route: new URL(page.url()).pathname + new URL(page.url()).search, condition, assets,
    shell: imageIdentity(shellPath, shellBytes), content: imageIdentity(contentPath, contentBytes),
    source: { serving: live.servingSource, test: live.testSource },
    additionalRuntimeSources: live.additionalRuntimeSources,
    ...(renderedChecks ? { renderedChecks } : {}),
    observedAt: now(),
  };
  const file = resolveContainedPath(outputDir, `${id}.json`);
  const serialized = `${JSON.stringify(observation, null, 2)}\n`;
  assertNoCanaryLeak(canary, file, serialized);
  atomicWriteFile(file, serialized);
  appendInvocation({ type: "browser-observation", gate, id, output: relative(root, file), status: "passed" });
  return observation;
}

const gateTitles = {
  theme: ["theme preference, effective cascade and reduced motion are distinct observed facts"],
  "fonts-loaded": [
    "Clipboard success waits for confirmation on direct entry and after patches",
    "Clipboard failure shows manual recovery without claiming success",
    "Clipboard fallback confirms success and restores focus and selection",
    "Copy feedback fits long URLs and redacted values stay non-copyable",
    "Phase250 fonts and brand boundaries",
  ],
  "fonts-disabled": ["Phase250 fonts and brand boundaries"],
} as const;
type Gate = keyof typeof gateTitles;

function validateGate(value: string): asserts value is Gate {
  if (!(value in gateTitles)) throw new Error(`Unknown Phase250 browser gate: ${value}`);
}

function browserGateFiles(gate: Gate) {
  const root = pairRoot();
  const invocationsDir = resolve(root, "browser-invocations");
  mkdirSync(invocationsDir, { recursive: true, mode: 0o700 });
  return { root, invocationsDir, report: process.env.THREADLINE_PHASE250_BROWSER_REPORT };
}

export async function browserBegin(gateValue: string) {
  validateGate(gateValue);
  const gate = gateValue;
  const { root, invocationsDir, report } = browserGateFiles(gate);
  if (!report || !isAbsolute(report)) throw new Error("Parent must supply a fresh absolute Playwright JSON report under the durable pair root");
  const safeReport = resolveContainedPath(root, relative(root, resolve(report)));
  if (!safeReport.startsWith(`${root}${sep}`) || existsSync(safeReport)) throw new Error("Playwright JSON report path is outside custody or already exists");
  const before = verifyBeforeReceipt();
  const receipt = readAppReceipt();
  const live = await assertLivePair(receipt);
  const nonce = randomUUID();
  const invocation = {
    schemaVersion: 1,
    gate,
    nonce,
    startedAt: now(),
    expected: gateTitles[gate].map((title) => ({ project: "desktop-chromium", title })),
    report: relative(root, safeReport),
    pairId: before.pairId,
    materializationSha256: before.materializationSha256,
    app: { pid: receipt.pid, port: receipt.port, checkout: receipt.checkout, cwd: live.listener.actualCwd, sourceHeadAtStart: receipt.source_head },
    executor: { pid: process.pid, checkout: repoRoot },
    servingSource: live.servingSource,
    testSource: live.testSource,
  };
  const path = resolveContainedPath(invocationsDir, `${gate}-${nonce}.json`);
  atomicWriteFile(path, `${JSON.stringify(invocation, null, 2)}\n`);
  atomicWriteFile(resolveContainedPath(invocationsDir, `${gate}-current.json`), JSON.stringify({ path: relative(root, path), nonce }, null, 2) + "\n");
  appendInvocation({ type: "browser-begin", gate, nonce, report: invocation.report, status: "ready" });
  return { ready: true, gate, nonce, report: invocation.report };
}

type PlaywrightResult = { readonly title: string; readonly projectName: string; readonly results: readonly { readonly status: string; readonly retry: number }[] };
function flattenPlaywrightReport(value: any): PlaywrightResult[] {
  const output: PlaywrightResult[] = [];
  function visit(suite: any, file = "") {
    if (!suite || typeof suite !== "object") throw new Error("Malformed Playwright suite tree");
    const currentFile = typeof suite.file === "string" && suite.file ? suite.file : file;
    if (suite.specs !== undefined && !Array.isArray(suite.specs)) throw new Error("Malformed Playwright specs list");
    for (const spec of suite.specs ?? []) {
      if (!spec || typeof spec.title !== "string" || !Array.isArray(spec.tests)) throw new Error("Malformed Playwright test spec");
      for (const test of spec.tests) {
        if (!test || typeof test.projectName !== "string" || !Array.isArray(test.results)) throw new Error("Malformed Playwright test result");
        output.push({ title: spec.title, projectName: test.projectName, results: test.results });
      }
    }
    if (suite.suites !== undefined && !Array.isArray(suite.suites)) throw new Error("Malformed nested Playwright suites list");
    for (const child of suite.suites ?? []) visit(child, currentFile);
  }
  if (!Array.isArray(value.suites)) throw new Error("Malformed Playwright root suites");
  for (const suite of value.suites) visit(suite);
  return output;
}

export function assertFreshBrowserReport(reportPath: string, startedAtValue: string, nowMs = Date.now()): void {
  const startedAt = Date.parse(startedAtValue);
  if (!isAbsolute(reportPath) || !Number.isFinite(startedAt) || startedAt > nowMs + 1_000 ||
      nowMs - startedAt > 30 * 60_000 || !existsSync(reportPath)) {
    throw new Error("Playwright report is absent or stale for this browser-begin receipt");
  }
  const reportStat = lstatSync(reportPath);
  if (!reportStat.isFile() || reportStat.isSymbolicLink() || reportStat.mtimeMs + 5_000 < startedAt) {
    throw new Error("Playwright report is not a fresh regular file for this browser-begin receipt");
  }
}

export function validateBrowserReport(gateValue: string, report: any) {
  validateGate(gateValue);
  const gate = gateValue;
  if (!report || !Array.isArray(report.errors) || report.errors.length !== 0 || !report.stats ||
      typeof report.stats.startTime !== "string" || !Number.isFinite(Date.parse(report.stats.startTime)) ||
      typeof report.stats.duration !== "number" || typeof report.stats.expected !== "number" ||
      typeof report.stats.unexpected !== "number" || typeof report.stats.skipped !== "number" ||
      typeof report.stats.flaky !== "number") throw new Error("Malformed or error-bearing Playwright report");
  const actual = flattenPlaywrightReport(report);
  const expected = gateTitles[gate];
  if (actual.length !== expected.length) throw new Error(`Gate ${gate} has ${actual.length} result rows, expected ${expected.length}`);
  const seen = new Set<string>();
  for (const result of actual) {
    if (result.projectName !== "desktop-chromium" || !(expected as readonly string[]).includes(result.title) || seen.has(result.title)) {
      throw new Error(`Unexpected, duplicate or wrong-project Playwright test result: ${result.projectName}/${result.title}`);
    }
    seen.add(result.title);
    if (result.results.length !== 1 || result.results[0]?.status !== "passed" || result.results[0]?.retry !== 0) {
      throw new Error(`Selected test did not pass exactly once on its first attempt: ${result.title}`);
    }
  }
  if (seen.size !== expected.length || expected.some((title) => !seen.has(title)) ||
      report.stats.expected !== expected.length || report.stats.unexpected !== 0 || report.stats.skipped !== 0 ||
      report.stats.flaky !== 0) {
    throw new Error(`Playwright summary statistics do not match the exact ${gate} gate case set`);
  }
  return actual.map(({ title, projectName, results }) => ({ title, projectName, status: results[0]!.status, retry: results[0]!.retry }));
}

function latestInvocation(root: string, gate: Gate) {
  const directory = resolve(root, "browser-invocations");
  const current = readJson<{ path: string; nonce: string }>(resolve(directory, `${gate}-current.json`));
  const path = resolveContainedPath(root, current.path);
  const invocation = readJson<any>(path);
  const reportPath = process.env.THREADLINE_PHASE250_BROWSER_REPORT;
  const invocationPath = `browser-invocations/${gate}-${current.nonce}.json`;
  const expected = gateTitles[gate].map((title) => ({ project: "desktop-chromium", title }));
  if (current.path !== invocationPath || current.nonce !== invocation.nonce || invocation.gate !== gate ||
      JSON.stringify(invocation.expected) !== JSON.stringify(expected)) {
    throw new Error("Current browser invocation pointer or exact gate identity does not match its receipt");
  }
  if (!reportPath || !isAbsolute(reportPath) || relative(root, resolve(reportPath)) !== invocation.report) throw new Error("Browser report path does not match the current fresh invocation");
  return { path, invocation, reportPath: resolveContainedPath(root, invocation.report) };
}

export async function browserCheck(gateValue: string) {
  validateGate(gateValue);
  const gate = gateValue;
  const root = pairRoot();
  const { path, invocation, reportPath } = latestInvocation(root, gate);
  assertFreshBrowserReport(reportPath, invocation.startedAt);
  const before = verifyBeforeReceipt();
  const receipt = readAppReceipt();
  const live = await assertLivePair(receipt);
  if (before.pairId !== invocation.pairId || before.materializationSha256 !== invocation.materializationSha256 ||
      receipt.pid !== invocation.app.pid || receipt.port !== invocation.app.port ||
      realpathSync(receipt.checkout) !== realpathSync(invocation.app.checkout) ||
      realpathSync(live.listener.actualCwd) !== realpathSync(invocation.app.cwd) ||
      realpathSync(repoRoot) !== realpathSync(invocation.executor.checkout) || process.pid === receipt.pid ||
      !sameSource(live.servingSource, invocation.servingSource) || !sameSource(live.testSource, invocation.testSource)) {
    throw new Error("Browser report source, app or materialization custody changed after browser-begin");
  }
  const reportBytes = readFileSync(reportPath);
  let report: any;
  try { report = JSON.parse(reportBytes.toString("utf8")); } catch { throw new Error("Malformed Playwright JSON report"); }
  const actual = validateBrowserReport(gate, report);
  const verified = {
    schemaVersion: 1,
    verified: true,
    gate,
    nonce: invocation.nonce,
    reportSha256: sha256(reportBytes),
    invocationSha256: sha256(readFileSync(path)),
    source: { serving: live.servingSource, test: live.testSource },
    additionalRuntimeSources: live.additionalRuntimeSources,
    results: actual,
    checkedAt: now(),
  };
  const pathOut = resolveContainedPath(root, `browser-invocations/${gate}-${invocation.nonce}-verified.json`);
  atomicWriteFile(pathOut, `${JSON.stringify(verified, null, 2)}\n`);
  appendInvocation({ type: "browser-check", gate, nonce: invocation.nonce, reportSha256: verified.reportSha256, output: relative(root, pathOut), status: "passed" });
  return { verifiedBrowserGate: true, gate, nonce: invocation.nonce, reportSha256: verified.reportSha256, results: actual.length };
}

function main() {
  const [command, argument] = process.argv.slice(2);
  const run = async () => {
    if (command === "prepare-mounted") return prepareMountedPair();
    if (command === "check-before") return verifyBeforeReceipt();
    if (command === "browser-begin" && argument) return browserBegin(argument);
    if (command === "browser-check" && argument) return browserCheck(argument);
    if (command === "candidate-check" && argument) {
      const root = pairRoot();
      const live = checkMaterialization();
      const before = validateBeforeCandidateReceipt(root, argument, live);
      const receipt = readAppReceipt();
      const mounted = process.env.THREADLINE_INVESTIGATION_PAIR_CONTRACT === "mounted-256";
      const serving = mounted ? mountedProductionIdentity(receipt.checkout) : sourceIdentity(receipt.checkout);
      const test = mounted ? mountedProductionIdentity(repoRoot) : sourceIdentity(repoRoot);
      if (mounted) assertMountedSourceFreshness(receipt.launched_source, serving, test);
      else assertLaunchedSourceFreshness(receipt.launched_source, serving, test);
      return {
        candidateIntegrity: true,
        parentAcceptance: false,
        candidateId: argument,
        pairId: before.pairId,
        halfSha256: readJson<any>(resolve(root, `candidates/${argument}/candidate.json`)).half.sha256,
        materializationSha256: live.sha256,
        historySha256: live.history_sha256,
        historyChangeCount: live.history_change_count,
      };
    }
    if (command === "pair") {
      const root = pairRoot();
      const candidateId = process.env.THREADLINE_PHASE250_PAIR_CANDIDATE;
      if (!validCandidateId(candidateId)) throw new Error("Select the parent-reviewed before candidate with THREADLINE_PHASE250_PAIR_CANDIDATE");
      const live = checkMaterialization();
      const before = validateBeforeCandidateReceipt(root, candidateId, live);
      const afterPtr = readJson<{ file: string; sha256: string; pairId: string }>(resolve(root, "captures/after/canonical.json"));
      if (!capturedFileBelongsToHalf(afterPtr.file, "after") || !validDigest(afterPtr.sha256) || !afterPtr.pairId) throw new Error("Canonical after pointer has invalid custody or digest metadata");
      const afterBytes = readContainedRegularFile(root, afterPtr.file);
      if (sha256(afterBytes) !== afterPtr.sha256) throw new Error("Canonical after capsule digest does not match its file");
      const after = JSON.parse(afterBytes.toString("utf8"));
      if (afterPtr.pairId !== after.pairId) throw new Error("Canonical after pointer identity does not match its capsule");
      assertInvestigationCaptureFiles(root, after);
      const matched = assertInvestigationPair(before, after);
      if (argument === undefined) return matched;
      if (argument !== "--require-review") throw new Error("Unknown pair option");
      const receipt = readAppReceipt();
      const current = await assertLivePair(receipt);
      if (JSON.stringify(current.servingSource) !== JSON.stringify(after.server.servingSource) ||
          JSON.stringify(current.additionalRuntimeSources) !== JSON.stringify(after.additionalRuntimeSources)) {
        throw new Error("After capture is stale for the current runtime source");
      }
      const candidate = readJson<any>(resolve(root, `candidates/${candidateId}/candidate.json`));
      const review = JSON.parse(readContainedRegularFile(root, "review/current.json").toString("utf8"));
      const identity = assertInvestigationReview(review, {
        reviewedRevision: after.server.sourceHeadAtStart,
        beforeCandidateId: candidateId,
        beforeHalfSha256: candidate.half.sha256,
        afterFile: afterPtr.file,
        afterSha256: afterPtr.sha256,
        servingSource: after.server.servingSource,
        additionalRuntimeSources: after.additionalRuntimeSources,
      });
      for (const reviewer of review.reviewers) {
        if (sha256(readContainedRegularFile(root, reviewer.artifact.file)) !== reviewer.artifact.sha256) {
          throw new Error("Independent review artifact bytes do not match their receipt");
        }
      }
      return { ...matched, ...identity };
    }
    throw new Error("Usage: operator-investigation-pair.ts prepare-mounted|check-before|candidate-check <id>|pair|browser-begin <gate>|browser-check <gate>");
  };
  void run().then((value) => process.stdout.write(`${JSON.stringify(value)}\n`)).catch((error) => {
    const message = error instanceof Error ? error.message : String(error);
    appendInvocation({ type: command ?? "unknown", argument: argument ?? null, status: "failed", error: message });
    process.stderr.write(`${message}\n`);
    process.exitCode = 1;
  });
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) main();
