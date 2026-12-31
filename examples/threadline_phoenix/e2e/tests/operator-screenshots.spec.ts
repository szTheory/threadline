import { test, expect, Page, TestInfo } from "@playwright/test";
import { mkdirSync } from "node:fs";
import { join } from "node:path";

const password = process.env.DEMO_SEED_PASSWORD ?? "password123456";
const adminEmail = "admin@example.com";
const supportEmail = "support@acme.example.com";
const rowTable = "ticket_replies";
const leavingAgentId = "33123cc4-da21-5674-b030-e168cee90521";
const durableScreenshotNames = new Set([
  "actor",
  "coverage",
  "evidence",
  "exports",
  "home",
  "redaction",
  "retention",
  "row-history",
  "timeline",
  "timeline-dense",
  "timeline-empty",
  "transaction",
]);

async function login(page: Page, email = adminEmail) {
  await page.goto("/users/log_in", { waitUntil: "domcontentloaded" });
  const form = page.locator("#login_form");
  await form.getByLabel("Email").fill(email);
  await form.getByLabel("Password").fill(password);
  await form.getByRole("button", { name: /log in/i }).click();
  await expect(page).toHaveURL("/", { timeout: 30_000 });
}

async function capture(page: Page, testInfo: TestInfo, name: string) {
  await page.waitForLoadState("domcontentloaded");
  await page.screenshot({
    path: testInfo.outputPath(`${name}.png`),
    fullPage: true,
  });

  const outputDir = process.env.OPERATOR_SCREENSHOT_DIR;
  const viewport = screenshotViewport(testInfo);
  if (outputDir && viewport && durableScreenshotNames.has(name)) {
    mkdirSync(outputDir, { recursive: true });
    // Lane suffix: the light project (desktop-chromium-light) emits __light__
    // baselines; every dark project keeps emitting __default__ (D-02: no rename).
    const laneInfix =
      testInfo.project.name === "desktop-chromium-light" ? "__light__" : "__default__";
    await page.screenshot({
      path: join(outputDir, `${name}${laneInfix}${viewport}.png`),
      fullPage: true,
      scale: "css",
    });
  }
}

// The server-rendered page is visible before the LiveView joins. A click made
// in that window is lost, or reloads the page it was made on.
async function joined(page: Page) {
  await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
}

async function gotoTicketRepliesTimeline(page: Page) {
  await page.goto(`/audit/timeline?table=${encodeURIComponent(rowTable)}`);
  await expect(page.locator("#filter-table")).toHaveValue(rowTable);
  await joined(page);
}

function screenshotViewport(testInfo: TestInfo) {
  switch (testInfo.project.name) {
    case "desktop-chromium":
      return "1280";
    case "desktop-chromium-light":
      return "1280";
    case "mobile-chromium":
      return "375";
    default:
      return null;
  }
}

test.describe("operator surface screenshots", () => {
  test.beforeEach(async ({ page }, testInfo) => {
    if (!process.env.OPERATOR_SCREENSHOT_DIR) {
      return;
    }

    if (testInfo.project.name === "desktop-chromium") {
      await page.setViewportSize({ width: 1280, height: 900 });
    }

    if (testInfo.project.name === "mobile-chromium") {
      await page.setViewportSize({ width: 375, height: 812 });
    }
  });

  test("admin investigation and governance surfaces", async ({ page }, testInfo) => {
    await login(page);

    await page.goto("/audit");
    await expect(page.getByTestId("operator-header")).toBeVisible();
    await capture(page, testInfo, "home");

    await page.goto("/audit/timeline");
    await expect(page.getByTestId("operator-header")).toBeVisible();
    await capture(page, testInfo, "timeline");

    await gotoTicketRepliesTimeline(page);
    const ticketReplyRow = page
      .getByTestId("timeline-row")
      .filter({ hasText: rowTable })
      .first();
    await expect(ticketReplyRow).toBeVisible();
    await capture(page, testInfo, "timeline-dense");

    await ticketReplyRow.getByTestId("transaction-link").click();
    await expect(page).toHaveURL(/\/audit\/transactions\/[^/]+$/);
    const ticketReplyChange = page
      .getByTestId("transaction-change-row")
      .filter({ hasText: rowTable })
      .first();
    await expect(ticketReplyChange).toBeVisible();
    await joined(page);
    await capture(page, testInfo, "transaction");

    await ticketReplyChange.getByTestId("row-history-link").first().click();
    await expect(page).toHaveURL(/\/history\/ticket_replies\//);
    await expect(page.getByTestId("row-history-drawer")).toBeVisible();
    await expect(page.getByTestId("row-history-drawer").getByText("[REDACTED]")).toBeVisible();
    await capture(page, testInfo, "row-history");

    await gotoTicketRepliesTimeline(page);
    await expect(
      page
        .getByTestId("timeline-row")
        .filter({ hasText: rowTable })
        .filter({ hasText: "DELETE" })
        .first(),
    ).toBeVisible();
    await capture(page, testInfo, "admin-delete-ticket-replies-timeline");

    await page.goto(`/audit/actors/user/${leavingAgentId}`);
    await joined(page);
    await page.getByRole("button", { name: "30d" }).click();
    // The `<:heading>Actor: {type} / {id}</:heading>` literal this assertion
    // originally targeted was removed by commit 3022e2e0 ("feat(186-01): align
    // actor activity detail surface") well before this round; the page now
    // shows the actor id inside `<UI.ref>`'s truncated-with-full-in-title
    // `.tl-secondary-ref` span (same pattern already used below for the
    // evidence page's `7d3f9c2a-1b4e-4c8d-9f2a-6e5b8d1c3a70` ref), not as literal
    // visible text — `getByText` on the un-truncated UUID can never match.
    //
    // WR-09: three restorations over the prior round's replacement.
    // (a) `.first()` — `UI.ref` (`.tl-secondary-ref`) renders more than once on
    //     this surface (same component the exports page uses per-row); without
    //     `.first()` a duplicate render throws a strict-mode violation instead
    //     of passing, matching the pattern already used elsewhere in this file.
    // (b) `JSON.stringify(leavingAgentId)` — the id flows from seeded data into
    //     a CSS attribute selector; quoting it means a value containing a quote
    //     or backslash fails legibly instead of producing a silently-wrong
    //     selector.
    // (c) the actor **type** assertion the original `Actor: user / ${id}` text
    //     check covered alongside id — restored via the `<:metadata key="Kind">`
    //     row (actor_live.ex:156, rendered `<dt>Kind</dt><dd>user</dd>` by
    //     `UI.kv`, ui.ex:441-450) rather than a loose page-wide text regex.
    const actorRef = page
      .locator(`.tl-secondary-ref[data-tl-copy=${JSON.stringify(leavingAgentId)}]`)
      .first();
    await expect(actorRef).toBeVisible();
    const kindRow = page.locator(".tl-kv__row", {
      has: page.locator(".tl-kv__key", { hasText: "Kind" }),
    });
    await expect(kindRow.locator(".tl-kv__value")).toHaveText("user");
    await expect(page.getByRole("button", { name: "30d", pressed: true })).toBeVisible();
    await expect(page.locator("#transactions-list, .tl-empty")).toBeVisible();
    await capture(page, testInfo, "actor");

    await page.goto("/audit/evidence");
    await expect(page.getByTestId("evidence-table").first()).toBeVisible();
    await expect(page.locator('.tl-secondary-ref[data-tl-copy*="7d3f9c2a-1b4e-4c8d-9f2a-6e5b8d1c3a70"]')).toBeVisible();
    await capture(page, testInfo, "evidence");

    await page.goto("/audit/coverage");
    await expect(page.getByTestId("coverage-table")).toBeVisible();
    await capture(page, testInfo, "coverage");

    await page.goto("/audit/policy/redaction");
    await expect(page.getByTestId("policy-section").first()).toBeVisible();
    await expect(page.getByRole("heading", { name: "Redaction policy" })).toBeVisible();
    await capture(page, testInfo, "redaction");

    await page.goto("/audit/policy/retention");
    await expect(page.getByRole("heading", { name: "Audit cleanup" })).toBeVisible();
    await capture(page, testInfo, "retention");

    await page.goto("/audit/exports");
    await expect(page.getByRole("heading", { name: "Exports", exact: true })).toBeVisible();
    await expect(page.getByText("Completed").first()).toBeVisible();
    await expect(page.getByText("Failed").first()).toBeVisible();
    await expect(page.getByText("Queued").first()).toBeVisible();
    await capture(page, testInfo, "exports");
  });

  test("empty and denied states", async ({ page }, testInfo) => {
    await login(page);

    await page.goto("/audit/timeline?correlation_id=no-such-correlation");
    await expect(page.getByText("No changes match these filters")).toBeVisible();
    await capture(page, testInfo, "timeline-empty");

    await page.goto("/audit/timeline?from=not-a-date");
    await expect(page.locator("[role='alert']").first()).toBeVisible();
    await capture(page, testInfo, "admin-timeline-invalid-filter");

    await page.context().clearCookies();
    await login(page, supportEmail);

    await page.goto("/audit/timeline");
    await expect(page.getByTestId("timeline-row").first()).toBeVisible();
    await capture(page, testInfo, "support-acme-timeline");

    await page.goto("/audit/evidence");
    await expect(page.getByText("Results aren’t turned on")).toBeVisible();
    await capture(page, testInfo, "support-evidence-denied");

    await page.goto("/audit/coverage");
    const coverageAlert = page.locator("#tl-main").first();
    await expect(coverageAlert.getByRole("heading", { name: "Coverage isn’t turned on" })).toBeVisible();
    await expect(coverageAlert).toContainText("Coverage isn’t turned on");
    await expect(coverageAlert.getByText("mix threadline.health.coverage")).toBeVisible();
    await capture(page, testInfo, "support-coverage-denied");
  });
});
