import { expect, Locator, Page, test } from "@playwright/test";
import { execFileSync } from "node:child_process";
import { installControlledClipboard, seedPaths } from "../support/operator-browser-evidence.js";

const password = process.env.DEMO_SEED_PASSWORD ?? "password123456";
const adminEmail = "admin@example.com";
const rowTable = "ticket_replies";
const correlatedTable = "posts";
const expectedTheme =
  process.env.THREADLINE_E2E_THEME === "system" ? "system" : "dark";

const viewports = [
  { name: "phone-320", width: 320, height: 760, isMobile: true },
  { name: "phone-375", width: 375, height: 812, isMobile: true },
  { name: "tablet-768", width: 768, height: 900, isMobile: false },
  { name: "desktop-1024", width: 1024, height: 900, isMobile: false },
  { name: "desktop-1440", width: 1440, height: 960, isMobile: false },
];
const acceptanceViewports = [320, 375, 768, 1280].map(
  (width) =>
    viewports.find((viewport) => viewport.width === width) ?? {
      name: `viewport-${width}`,
      width,
      height: 900,
      isMobile: false,
    },
);

type TimelineParams = {
  correlation?: string;
  table?: string;
};

type CorrelatedPost = {
  correlation: string;
  table: string;
};

async function login(page: Page) {
  await page.goto("/users/log_in", { waitUntil: "domcontentloaded" });
  const form = page.locator("#login_form");
  await form.getByLabel("Email").fill(adminEmail);
  await form.getByLabel("Password").fill(password);
  await form.getByRole("button", { name: /log in/i }).click();
  await expect(page).toHaveURL("/", { timeout: 30_000 });
}

async function createCorrelatedPost(page: Page): Promise<CorrelatedPost> {
  const suffix = `${Date.now()}-${Math.random().toString(16).slice(2)}`;
  const correlation = `tl-184-${suffix}`;
  const slug = `timeline-proof-${suffix}`;
  const response = await page.request.post("/api/posts", {
    data: {
      post: {
        title: "Timeline browser proof",
        slug,
      },
    },
    headers: {
      "content-type": "application/json",
      "x-correlation-id": correlation,
      "x-request-id": `tl-184-${suffix}`,
    },
  });

  expect(response.status()).toBe(201);

  return { correlation, table: correlatedTable };
}

function timelineUrl(params: TimelineParams = {}) {
  const search = new URLSearchParams({
    from: "2020-01-01T00:00",
    to: "2099-01-01T00:00",
  });

  if (params.table) {
    search.set("table", params.table);
  }

  if (params.correlation) {
    search.set("correlation_id", params.correlation);
  }

  return `/audit/timeline?${search.toString()}`;
}

function moreTimelineFilters(page: Page) {
  return page.locator("#timeline-filters .tl-timeline-more-filters");
}

async function openTimelineFilters(page: Page) {
  const details = moreTimelineFilters(page);
  if ((await details.getAttribute("open")) === null) {
    await details.locator("summary", { hasText: /^More filters$/ }).click();
  }
  await expect(details).toHaveAttribute("open", "");
  return details;
}

async function closeTimelineFilters(details: Locator) {
  if ((await details.getAttribute("open")) !== null) {
    await details.locator("summary", { hasText: /^More filters$/ }).click();
    await expect(details).not.toHaveAttribute("open", "");
  }
}

async function expectLiveViewConnected(page: Page) {
  const liveRoot = page.locator("[data-phx-main]").first();
  if ((await liveRoot.count()) > 0) {
    await expect(liveRoot).toHaveClass(/phx-connected/);
  }
}

async function expectNoHorizontalOverflow(page: Page) {
  const { overflow, offenders } = await page.evaluate(() => {
    const root = document.documentElement;
    return {
      overflow: root.scrollWidth - root.clientWidth,
      offenders: Array.from(document.querySelectorAll("body *"))
        .map((element) => {
          const rect = element.getBoundingClientRect();
          return {
            selector: `${element.tagName.toLowerCase()}${element.id ? `#${element.id}` : ""}${typeof element.className === "string" && element.className ? `.${element.className.trim().replace(/\s+/g, ".")}` : ""}`,
            left: Math.round(rect.left),
            right: Math.round(rect.right),
            width: Math.round(rect.width),
          };
        })
        .filter((element) => element.right > root.clientWidth + 1)
        .slice(0, 8),
    };
  });

  expect(overflow, `horizontal overflow offenders: ${JSON.stringify(offenders)}`).toBeLessThanOrEqual(1);
}

async function expectBoxWithinViewport(locator: Locator, viewportWidth: number) {
  const edgeTolerance = 4;
  await expect(locator).toBeVisible();
  const rect = await locator.boundingBox();
  expect(rect).not.toBeNull();
  expect(rect!.x).toBeGreaterThanOrEqual(-edgeTolerance);
  expect(rect!.x + rect!.width).toBeLessThanOrEqual(
    viewportWidth + edgeTolerance,
  );
}

async function expectFocused(locator: Locator) {
  await expect(locator).toBeFocused();
  const hasVisibleCue = await locator.evaluate((element) => {
    const style = window.getComputedStyle(element);

    return (
      style.boxShadow !== "none" ||
      (style.outlineStyle !== "none" && style.outlineWidth !== "0px")
    );
  });

  expect(hasVisibleCue).toBe(true);
}

async function isFocused(locator: Locator) {
  return locator.evaluateAll((elements) =>
    elements.some(
      (element) =>
        element === document.activeElement ||
        element.contains(document.activeElement),
    ),
  );
}

async function tabTo(
  page: Page,
  locator: Locator,
  label: string,
  maxTabs = 40,
) {
  await expect(locator, `${label} must exist before tabbing`).toBeVisible();

  for (let i = 0; i <= maxTabs; i += 1) {
    if (await isFocused(locator)) {
      await expectFocused(locator);
      return;
    }

    await page.keyboard.press("Tab");
  }

  throw new Error(`Could not reach ${label} with ${maxTabs} Tab presses`);
}

async function expectTimelineWorkflow(page: Page, viewportWidth: number) {
  await expectLiveViewConnected(page);
  await expect(page.locator(".threadline-ui").first()).toHaveAttribute(
    "data-tl-theme",
    expectedTheme,
  );
  await expect(
    page.getByRole("heading", { name: "Timeline", exact: true, level: 1 }),
  ).toBeVisible();

  const form = page.locator("#timeline-filters");
  await expect(form).toBeVisible();

  for (const label of ["From (UTC)", "To (UTC)", "Table", "Actor kind", "Actor ID"]) {
    await expect(form.getByLabel(label, { exact: true })).toBeVisible();
  }

  await expect(moreTimelineFilters(page).locator("summary")).toHaveText("More filters");
  await expect(moreTimelineFilters(page)).not.toHaveAttribute("open", "");
  await expect(page.getByRole("button", { name: "Search tools", exact: true })).toBeVisible();
  await expect(page.getByRole("link", { name: "Reset to last 24h" })).toBeVisible();
  await expect(
    form.getByRole("button", { name: "Apply", exact: true }),
  ).toBeVisible();

  const timeline = page.getByTestId("operator-timeline");
  const firstRow = page.getByTestId("timeline-row").first();
  const transaction = firstRow.getByTestId("transaction-link");

  await expect(timeline).toBeVisible();
  await expect(firstRow).toBeVisible();
  await expect(transaction).toBeVisible();

  const filtersLayout = await form.locator(".tl-filter-grid--primary").evaluate((element) => {
    const container = element.closest(".tl-timeline-command");
    if (!(container instanceof HTMLElement)) throw new Error("Timeline filters lost their responsive container");
    return {
      columns: getComputedStyle(element).gridTemplateColumns.split(" ").length,
      availableWidth: container.clientWidth,
      filtersWidth: element.getBoundingClientRect().width,
    };
  });
  const columns = viewportWidth >= 1280 && filtersLayout.availableWidth > 892
    ? 4
    : filtersLayout.availableWidth >= 480 && (viewportWidth >= 768 || filtersLayout.availableWidth <= 892)
      ? 2
      : 1;
  expect(filtersLayout.columns).toBe(columns);
  expect(filtersLayout.filtersWidth).toBeLessThanOrEqual(filtersLayout.availableWidth + 1);

  const rowMetrics = await page.evaluate(() => {
    const command = document.querySelector(".tl-timeline-command");
    const firstRow = document.querySelector('[data-testid="timeline-row"]');
    const action = firstRow?.querySelector('[data-testid="transaction-link"]');

    if (!command || !firstRow || !action) {
      throw new Error("Timeline command, row, or transaction action missing");
    }

    const commandRect = command.getBoundingClientRect();
    const rowRect = firstRow.getBoundingClientRect();

    return {
      commandBottom: commandRect.bottom,
      rowTop: rowRect.top,
      rowVisiblePx: Math.max(
        0,
        Math.min(rowRect.bottom, window.innerHeight) - Math.max(rowRect.top, 0),
      ),
      viewportHeight: window.innerHeight,
    };
  });

  expect(rowMetrics.rowTop).toBeGreaterThanOrEqual(rowMetrics.commandBottom);
  expect(rowMetrics.rowTop).toBeLessThan(rowMetrics.viewportHeight);
  // The compact phone command bar leaves the first row partially visible; the
  // guard only requires a readable slice (one dense text line), not a full row.
  expect(rowMetrics.rowVisiblePx).toBeGreaterThanOrEqual(24);

  await expectBoxWithinViewport(firstRow, viewportWidth);
  await transaction.scrollIntoViewIfNeeded();
  await expectBoxWithinViewport(transaction, viewportWidth);
  const actionHitTestable = await transaction.evaluate((action) => {
    const rect = action.getBoundingClientRect();
    const actionCenterX = rect.left + rect.width / 2;
    const actionCenterY = rect.top + rect.height / 2;
    const hitTarget = document.elementFromPoint(actionCenterX, actionCenterY);

    return hitTarget === action || Boolean(hitTarget && action.contains(hitTarget));
  });
  expect(actionHitTestable).toBe(true);

  const refStyle = await firstRow.locator(".tl-secondary-ref").first().evaluate((element) => {
    const style = window.getComputedStyle(element);
    return {
      overflowWrap: style.overflowWrap,
      wordBreak: style.wordBreak,
    };
  });
  expect([refStyle.overflowWrap, refStyle.wordBreak]).toContain("anywhere");

  await expectNoHorizontalOverflow(page);
}

async function expectDrawerFocusReturn(page: Page, viewportWidth: number) {
  const filtersButton = page.getByRole("button", { name: "Search tools", exact: true });
  await filtersButton.click();

  const drawer = page.getByRole("dialog", { name: "Search tools" });
  await expect(drawer).toBeVisible();
  await expectBoxWithinViewport(drawer, viewportWidth);
  await expect(drawer.getByLabel("Schema", { exact: true })).toHaveCount(0);
  await expect(drawer.getByLabel("Request or job ID", { exact: true })).toHaveCount(0);
  await expect(drawer.getByRole("link", { name: "Carry to Exports" })).toBeVisible();
  await expect(drawer.getByRole("button", { name: "Export changes" })).toBeVisible();

  await page.keyboard.press("Escape");
  await expect(drawer).toBeHidden();
  await expectFocused(filtersButton);
  const details = await openTimelineFilters(page);
  await expectBoxWithinViewport(details.getByLabel("Schema", { exact: true }), viewportWidth);
  await expectBoxWithinViewport(details.getByLabel("Request or job ID", { exact: true }), viewportWidth);
  await expectNoHorizontalOverflow(page);
  await closeTimelineFilters(details);
}

async function expectFullValueCopy(page: Page, proof: CorrelatedPost) {
  const row = page.getByTestId("timeline-row").filter({ hasText: proof.table });
  await expect(row).toHaveCount(1);
  const actorCopy = row.getByRole("button", { name: "Copy actor ref" });
  const actorRef = await actorCopy.isVisible() ? await actorCopy.getAttribute("data-tl-copy") : null;
  if (actorRef) expect(actorRef).toMatch(/\S+\/\S+/);
  await expect(row.getByRole("button", { name: "Copy request or job ID" })).toHaveCount(0);

  const sourceUrl = page.url();
  await row.getByTestId("transaction-link").click();
  const header = page.locator(".tl-transaction__detail-header");
  const correlationCopy = header.getByRole("button", { name: "Copy request or job ID" });
  await expect(correlationCopy).toBeVisible();
  await expect(correlationCopy).toHaveAttribute("data-tl-copy", proof.correlation);
  await expect(correlationCopy.locator("code.tl-secondary-ref")).toHaveAttribute(
    "data-tl-copy",
    proof.correlation,
  );
  if (actorRef) {
    await expect(header.getByRole("button", { name: "Copy actor ref" })).toHaveAttribute(
      "data-tl-copy",
      actorRef,
    );
  }

  await page.goBack();
  await expect(page).toHaveURL(sourceUrl);
}

async function expectExportAnchorsUseCurrentQuery(page: Page, proof: CorrelatedPost) {
  await page.getByRole("button", { name: "Search tools", exact: true }).click();
  const drawer = page.getByRole("dialog", { name: "Search tools" });
  await expect(drawer).toBeVisible();

  const carry = drawer.getByRole("link", { name: "Carry to Exports" });
  await expect(carry).toHaveAttribute(
    "href",
    new RegExp(
      `/audit/exports\\?.*table=${proof.table}.*correlation_id=${proof.correlation}`,
    ),
  );

  for (const format of ["CSV", "JSON", "NDJSON"]) {
    const link = drawer.getByRole("link", { name: format, exact: true });
    await expect(link).toBeVisible();
    await expect(link).toBeEnabled();
    await expect(link).not.toHaveAttribute("aria-disabled", "true");
    await expect(link).not.toHaveAttribute("tabindex", "-1");
    await expect(link).not.toHaveAttribute("data-tl-mutating", "");
    await expect(link).toHaveAttribute("download", "");
    await expect(link).toHaveAttribute(
      "href",
      new RegExp(
        `/audit/exports/changes\\.${format.toLowerCase()}\\?.*table=${proof.table}.*correlation_id=${proof.correlation}`,
      ),
    );
  }

  // Disabled until the view has joined, and Tab steps over a disabled button.
  const exportChanges = drawer.getByRole("button", { name: "Export changes" });
  await expect(exportChanges).toBeEnabled();
  await carry.focus();
  await page.keyboard.press("Tab");
  await expect(exportChanges).toBeFocused();

  for (const format of ["CSV", "JSON", "NDJSON"]) {
    await page.keyboard.press("Tab");
    await expect(drawer.getByRole("link", { name: format, exact: true })).toBeFocused();
  }

  await page.keyboard.press("Escape");
  await expect(drawer).toBeHidden();
}

async function expectTimelineRouteTransition(page: Page, proof: CorrelatedPost) {
  await seedPaths(page);
  const replyChange = page.getByTestId("transaction-change-row").filter({ hasText: rowTable });
  const seededDrawer = replyChange.getByTestId("row-history-link");
  await expect(seededDrawer).toBeVisible();
  const drawerPath = new URL((await seededDrawer.getAttribute("href"))!, page.url()).pathname;
  const recordPath = `/audit/rows/${drawerPath.split("/history/").at(-1)}`;
  const rowId = decodeURIComponent(recordPath.split("/").at(-1)!);
  await expect(replyChange.getByRole("button", { name: "Copy record ID", exact: true })).toHaveCount(0);
  await seededDrawer.click();
  const recordId = page.getByTestId("row-history-drawer").getByRole("button", { name: "Copy row id" });
  await expect(recordId).toBeVisible();
  await expect(recordId).toHaveAttribute(
    "data-tl-copy",
    rowId,
  );

  await page.goto(timelineUrl({ correlation: proof.correlation, table: proof.table }));
  await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
  const transaction = page.getByTestId("transaction-link").first();
  await expect(transaction).toBeVisible();
  await transaction.click();
  await expect(page).toHaveURL(/\/audit\/transactions\/[^/]+$/);
  await expect(page.getByRole("heading", { name: "Transaction", exact: true })).toBeVisible();
  await expect(page.locator(".tl-transaction__detail-header")).toBeVisible();

  const correlationPivot = page.locator(".tl-transaction__detail-header").getByRole("link", {
    name: "Open timeline",
    exact: true,
  });
  await expect(correlationPivot).toBeVisible();
  await correlationPivot.click();
  await expect.poll(() => new URL(page.url()).pathname).toBe("/audit/timeline");
  const relatedQuery = new URL(page.url()).searchParams;
  expect(relatedQuery.get("correlation_id")).toBe(proof.correlation);
  expect(relatedQuery.get("table")).toBe(proof.table);
  expect(relatedQuery.get("from")).toBe("2020-01-01T00:00");
  expect(relatedQuery.get("to")).toBe("2099-01-01T00:00");

  await page.goto(timelineUrl({ table: rowTable }));
  await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
  await expectLiveViewConnected(page);
  await page.locator(".tl-timeline-record-lookup > summary").click();
  const recordForm = page.locator("#tl-record-lookup");
  await recordForm.locator('[name="record_lookup[table]"]').selectOption(rowTable);
  await recordForm.locator('[name="record_lookup[record_id]"]').fill(rowId);
  await recordForm.getByRole("button", { name: "Open record history", exact: true }).click();
  await expect.poll(() => new URL(page.url()).pathname).toBe(recordPath);
  await expect(page.getByRole("heading", { name: "Row history", exact: true })).toBeVisible();
  await expect(
    page.locator(".tl-detail-header__title").filter({ hasText: new RegExp(`^${rowTable} /`) }),
  ).toBeVisible();
  const drawer = page.getByTestId("row-history-drawer");
  await expect(drawer).toBeVisible();
  await expect(drawer.getByRole("button", { name: "Copy row id" })).toHaveAttribute(
    "data-tl-copy",
    rowId,
  );

  await page.goto("/audit/actors/service_account/zendesk-sync");
  await expect(page.getByRole("heading", { name: "Actor activity", exact: true })).toBeVisible();
  await expect(
    page.locator(".tl-detail-header__title").filter({ hasText: "service_account actor" }),
  ).toBeVisible();
  await expect(page.getByRole("link", { name: "Open transaction" }).first()).toBeVisible();

  await page.goto(timelineUrl({ correlation: proof.correlation, table: proof.table }));
  await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
  await expectLiveViewConnected(page);
  await page.getByRole("button", { name: "Search tools", exact: true }).click();
  await page.getByRole("link", { name: "Carry to Exports" }).click();
  await expect.poll(() => new URL(page.url()).pathname).toBe("/audit/exports");
  const url = new URL(page.url());
  expect(url.searchParams.get("table")).toBe(proof.table);
  expect(url.searchParams.get("correlation_id")).toBe(proof.correlation);
}

async function expectUrlRecovery(page: Page, proof: CorrelatedPost) {
  await page.goto("/audit/timeline");
  await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
  await expectLiveViewConnected(page);
  await expect(page.locator("#filter-from")).toHaveValue(
    /\d{4}-\d{2}-\d{2}T\d{2}:\d{2}/,
  );

  await page.locator("#filter-table").fill(rowTable);
  const details = await openTimelineFilters(page);
  const requestId = details.getByLabel("Request or job ID", { exact: true });
  const apply = page.locator("#timeline-filters").getByRole("button", { name: "Apply", exact: true });
  await requestId.fill(proof.correlation);
  await apply.press("Enter");
  await expect.poll(() => new URL(page.url()).searchParams.get("table")).toBe(rowTable);
  expect(new URL(page.url()).searchParams.get("correlation_id")).toBe(
    proof.correlation,
  );

  await openTimelineFilters(page);
  await requestId.fill("");
  await apply.click();
  await expect
    .poll(() => new URL(page.url()).searchParams.get("correlation_id"))
    .toBeNull();

  await page.goBack();
  await expect.poll(() => new URL(page.url()).searchParams.get("correlation_id")).toBe(
    proof.correlation,
  );
  await expect(requestId).toBeVisible();
  await expect(requestId).toHaveValue(proof.correlation);

  await page.goForward();
  await expect
    .poll(() => new URL(page.url()).searchParams.get("correlation_id"))
    .toBeNull();
  await expect(page.locator("#filter-table")).toHaveValue(rowTable);
}

async function expectKeyboardWorkflow(page: Page, proof: CorrelatedPost) {
  await page.goto(timelineUrl({ correlation: proof.correlation, table: proof.table }));
  await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);

  await page.keyboard.press("Tab");
  const skipLink = page.locator(".tl-skip-link");
  await expectFocused(skipLink);
  await page.keyboard.press("Enter");
  await expect(page.locator("#tl-main")).toBeFocused();

  const form = page.locator("#timeline-filters");
  await tabTo(page, form.getByLabel("Table", { exact: true }), "Table");
  await tabTo(page, form.getByLabel("Actor kind", { exact: true }), "Actor kind");
  await tabTo(page, form.getByLabel("Actor ID", { exact: true }), "Actor ID");
  await tabTo(page, form.getByLabel("From (UTC)", { exact: true }), "From (UTC)");
  await tabTo(page, form.getByLabel("To (UTC)", { exact: true }), "To (UTC)");
  const advanced = moreTimelineFilters(page);
  await tabTo(page, advanced.locator("summary"), "More filters");
  await expect(advanced).toHaveAttribute("open", "");
  await page.keyboard.press("Space");
  await expect(advanced).not.toHaveAttribute("open", "");
  await page.keyboard.press("Space");
  await expect(advanced).toHaveAttribute("open", "");
  await tabTo(page, advanced.getByLabel("Schema", { exact: true }), "Schema");
  await tabTo(page, advanced.getByLabel("Request or job ID", { exact: true }), "Request or job ID");
  await tabTo(
    page,
    page.getByRole("link", { name: "Reset to last 24h" }),
    "Reset to last 24h",
  );
  await tabTo(
    page,
    form.getByRole("button", { name: "Apply", exact: true }),
    "Apply",
  );

  const row = page.getByTestId("timeline-row").filter({ hasText: proof.table });
  await expect(row).toHaveCount(1);
  await expect(row).toBeVisible();
  await tabTo(page, row.getByRole("button", { name: "Copy actor ref" }), "Copy actor ref");
  await tabTo(
    page,
    row.getByRole("link", { name: "Open transaction" }),
    "Open transaction",
  );
  await page.keyboard.press("Enter");
  await expect(page.getByRole("heading", { name: "Transaction", exact: true })).toBeVisible();
  const header = page.locator(".tl-transaction__detail-header");
  await tabTo(page, header.getByRole("button", { name: "Copy request or job ID" }), "Copy request or job ID");
  await tabTo(page, header.getByRole("link", { name: "Open timeline", exact: true }), "Related changes");

  await page.goto(timelineUrl({ table: rowTable }));
  await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
  const lookup = page.locator(".tl-timeline-record-lookup > summary");
  await tabTo(page, lookup, "Look up a record");
  await page.keyboard.press("Enter");
  const recordForm = page.locator("#tl-record-lookup");
  await tabTo(page, recordForm.getByLabel("Table", { exact: true }), "Record table");
  await tabTo(page, recordForm.getByLabel("Record id", { exact: true }), "Record ID");

  const older = page.getByRole("button", { name: "Older" });
  if ((await older.count()) > 0 && await older.isEnabled()) {
    await page.getByTestId("timeline-row").last().getByTestId("transaction-link").focus();
    await tabTo(page, older, "Older pager");
  } else if ((await older.count()) > 0) {
    await expect(older).toBeDisabled();
  }

  const filters = page.getByRole("button", { name: "Search tools", exact: true });
  await filters.focus();
  await page.keyboard.press("Enter");
  const drawer = page.getByRole("dialog", { name: "Search tools" });
  await expect(drawer).toBeVisible();
  await expect(drawer.getByRole("button", { name: "Close", exact: true })).toBeFocused();

  await tabTo(page, drawer.getByRole("link", { name: "Carry to Exports", exact: true }), "Carry to Exports");

  await page.keyboard.press("Escape");
  await expect(drawer).toBeHidden();
  await expectFocused(filters);
}

async function expectReducedMotionStableRows(page: Page) {
  await page.emulateMedia({ reducedMotion: "reduce" });
  await page.goto(timelineUrl({ table: rowTable }));
  // The connected render can move the rows, so measure only after it.
  await expectLiveViewConnected(page);
  const row = page.getByTestId("timeline-row").first();
  await expect(row).toBeVisible();

  const before = await row.boundingBox();
  const style = await row.evaluate((element) => {
    const computed = window.getComputedStyle(element);

    return {
      animationName: computed.animationName,
      transform: computed.transform,
      transitionProperty: computed.transitionProperty,
    };
  });

  await page.waitForTimeout(150);
  const after = await row.boundingBox();

  expect(before).not.toBeNull();
  expect(after).not.toBeNull();
  expect(Math.round(after!.x - before!.x)).toBe(0);
  expect(Math.round(after!.y - before!.y)).toBe(0);
  expect(style.animationName).toBe("none");
  expect(["none", "matrix(1, 0, 0, 1, 0, 0)"]).toContain(style.transform);
  expect(style.transitionProperty).not.toContain("all");
  await expectNoHorizontalOverflow(page);
}

test.describe("Timeline investigation flow browser proof", () => {
  for (const viewport of acceptanceViewports) {
    test.describe(`long applied correlation at ${viewport.width}px`, () => {
      test.use({
        viewport: { width: viewport.width, height: viewport.height },
        isMobile: viewport.isMobile,
      });

      test("keeps the complete 232-character query and its exact result within the page", async ({ page }) => {
        await login(page);
        const suffix = `${Date.now()}-${Math.random().toString(16).slice(2)}`;
        const prefix = `tl239-long-${suffix}-`;
        const correlation = `${prefix}${"x".repeat(232 - prefix.length)}`;
        expect(correlation).toHaveLength(232);

        const response = await page.request.post("/api/posts", {
          data: { post: { title: "Long correlation proof", slug: `long-correlation-${suffix}` } },
          headers: {
            "content-type": "application/json",
            "x-correlation-id": correlation,
            "x-request-id": `long-request-${suffix}`,
          },
        });
        expect(response.status()).toBe(201);

        await page.goto(timelineUrl({ table: "posts" }));
        await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
        await expectLiveViewConnected(page);
        const filters = page.locator("#timeline-filters");
        const details = await openTimelineFilters(page);
        const correlationInput = details.getByLabel("Request or job ID", { exact: true });
        await correlationInput.fill(correlation);
        await expect(correlationInput).toHaveValue(correlation);
        await expectBoxWithinViewport(correlationInput, viewport.width);
        await filters.getByRole("button", { name: "Apply", exact: true }).click();

        await expect.poll(() => new URL(page.url()).searchParams.get("correlation_id")).toBe(correlation);
        await expect(correlationInput).toHaveValue(correlation);
        await expect(correlationInput).toBeVisible();
        await expectBoxWithinViewport(correlationInput, viewport.width);
        const activeFilter = page
          .locator(".tl-filter-chip")
          .filter({ hasText: correlation });
        await expect(activeFilter).toBeVisible();
        await expect(activeFilter).toContainText(correlation);
        const filterCornerRadius = await activeFilter.evaluate((element) =>
          Number.parseFloat(getComputedStyle(element).borderTopLeftRadius),
        );
        expect(filterCornerRadius).toBeLessThanOrEqual(6);
        const matchingRows = page.getByTestId("timeline-row").filter({ hasText: "posts" });
        await expect(matchingRows).toHaveCount(1);
        await expect(matchingRows.first()).toBeVisible();
        await expect(page.locator(".tl-pager__range")).toContainText("Showing 1 of 1 matching changes");
        await expectNoHorizontalOverflow(page);

        for (const control of [
          filters.getByLabel("From (UTC)", { exact: true }),
          filters.getByLabel("To (UTC)", { exact: true }),
          filters.getByRole("button", { name: "Apply", exact: true }),
          matchingRows.first().getByTestId("transaction-link"),
        ]) {
          await expectBoxWithinViewport(control, viewport.width);
        }
      });
    });
  }

  test("active filter chips remove only their matching filters", async ({ page }) => {
    await login(page);

    const query = new URLSearchParams({
      from: "2026-05-26T14:00",
      to: "2026-05-26T15:00",
      table: "ticket_replies",
      actor_kind: "user",
      actor_id: "maya.chen@replydock.example",
      correlation_id: "walk-acme-4521-close",
    });

    await page.goto(`/audit/timeline?${query.toString()}`);
    await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
    await expectLiveViewConnected(page);

    await page.getByRole("link", { name: "Remove request or job ID filter" }).click();
    await expect.poll(() => new URL(page.url()).searchParams.has("correlation_id")).toBe(false);

    let current = new URL(page.url());
    expect(current.searchParams.has("correlation_id")).toBe(false);
    expect(current.searchParams.get("table")).toBe("ticket_replies");
    expect(current.searchParams.get("actor_kind")).toBe("user");
    expect(current.searchParams.get("actor_id")).toBe("maya.chen@replydock.example");
    expect(current.searchParams.get("from")).toBe("2026-05-26T14:00");
    expect(current.searchParams.get("to")).toBe("2026-05-26T15:00");

    await page.getByRole("link", { name: "Remove actor filter" }).click();
    await expect.poll(() => new URL(page.url()).searchParams.has("actor_id")).toBe(false);
    current = new URL(page.url());
    expect(current.searchParams.has("actor_kind")).toBe(false);
    expect(current.searchParams.has("actor_id")).toBe(false);
    expect(current.searchParams.get("table")).toBe("ticket_replies");

    await page.getByRole("link", { name: "Use the last 24 hours" }).click();
    await expect.poll(() => new URL(page.url()).searchParams.has("from")).toBe(false);
    current = new URL(page.url());
    expect(current.searchParams.has("from")).toBe(false);
    expect(current.searchParams.has("to")).toBe(false);
    expect(current.searchParams.get("table")).toBe("ticket_replies");
  });

  test("starts at the Timeline landing, applies a query, and opens its transaction", async ({
    page,
  }) => {
    await login(page);
    const proof = await createCorrelatedPost(page);

    await page.goto("/audit");
    await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
    await expect(page).toHaveURL(/\/audit\/timeline(?:\?|$)/);
    await expect(page.getByRole("heading", { name: "Timeline", exact: true, level: 1 })).toBeVisible();

    const filters = page.locator("#timeline-filters");
    await filters.getByLabel("From (UTC)", { exact: true }).fill("2020-01-01T00:00");
    await filters.getByLabel("To (UTC)", { exact: true }).fill("2099-01-01T00:00");
    await filters.getByLabel("Table", { exact: true }).fill(proof.table);
    const details = await openTimelineFilters(page);
    await details.getByLabel("Request or job ID", { exact: true }).fill(proof.correlation);
    await filters.getByRole("button", { name: "Apply", exact: true }).click();

    await expect
      .poll(() => new URL(page.url()).searchParams.get("table"))
      .toBe(proof.table);
    await expect
      .poll(() => new URL(page.url()).searchParams.get("correlation_id"))
      .toBe(proof.correlation);
    await page.reload();
    await expect(filters.getByLabel("Table", { exact: true })).toHaveValue(
      proof.table,
    );

    const matchingRow = page.getByTestId("timeline-row").filter({ hasText: proof.table });
    await expect(matchingRow).toHaveCount(1);
    await expect(matchingRow).toBeVisible();
    await matchingRow.getByTestId("transaction-link").click();

    await expect(page).toHaveURL(/\/audit\/transactions\/[^/]+$/);
    await expect(
      page.getByRole("heading", { name: "Transaction", exact: true }),
    ).toBeVisible();
    const changes = page.getByTestId("transaction-change-row");
    await expect(changes).toHaveCount(1);
    await expect(changes.first()).toContainText("Inserted into");
    await expect(changes.first()).toContainText(proof.table);
  });

  test("keeps draft edits unapplied and drops unsupported URL parameters", async ({
    page,
  }) => {
    await login(page);
    const proof = await createCorrelatedPost(page);
    const appliedUrl = `${timelineUrl({ table: proof.table, correlation: proof.correlation })}&scope=forged`;
    await page.goto(appliedUrl);
    await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);

    const table = page.locator("#filter-table");
    const matchingRow = page.getByTestId("timeline-row").filter({ hasText: proof.table });
    await expect(matchingRow).toHaveCount(1);
    await expect(matchingRow).toBeVisible();
    await expect(page.locator(".tl-pager__range")).toContainText(
      "Showing 1 of 1 matching changes",
    );

    await table.fill("draft_without_apply");
    await expect(page).toHaveURL(appliedUrl);
    await expect(matchingRow).toBeVisible();
    await expect(page.locator(".tl-pager__range")).toContainText(
      "Showing 1 of 1 matching changes",
    );

    await page
      .locator("#timeline-filters")
      .getByRole("button", { name: "Apply", exact: true })
      .click();
    await expect.poll(() => new URL(page.url()).searchParams.get("table")).toBe(
      "draft_without_apply",
    );
    expect(new URL(page.url()).searchParams.has("scope")).toBe(false);
    await expect(matchingRow).toHaveCount(0);
    await expect(page.locator(".tl-pager__range")).toHaveCount(0);
    await expect(
      page
        .getByRole("status")
        .filter({ hasText: "No changes match these filters" }),
    ).toBeVisible();
  });

  for (const viewport of viewports) {
    test.describe(`${viewport.name}`, () => {
      test.use({
        viewport: { width: viewport.width, height: viewport.height },
        isMobile: viewport.isMobile,
      });

      test("keeps filter-scan-open-export workflow reachable without overflow", async ({
        page,
      }) => {
        await login(page);
        await page.goto(timelineUrl({ table: rowTable }));
        await expectTimelineWorkflow(page, viewport.width);
        await expectDrawerFocusReturn(page, viewport.width);
      });
    });
  }

  test("keeps keyboard-only filters, rows, pagination, drawer, and route transitions operable", async ({
    page,
  }) => {
    await login(page);
    const proof = await createCorrelatedPost(page);
    await page.setViewportSize({ width: 768, height: 900 });
    await expectKeyboardWorkflow(page, proof);
  });

  test("restores URL-backed filters and proves Timeline route handoffs", async ({
    page,
  }) => {
    await login(page);
    const proof = await createCorrelatedPost(page);
    await expectUrlRecovery(page, proof);
    await expectTimelineRouteTransition(page, proof);
  });

  test("binds full-value copy metadata and real direct export anchors to the current query", async ({
    page,
  }) => {
    await login(page);
    const proof = await createCorrelatedPost(page);
    await page.goto(timelineUrl({ correlation: proof.correlation, table: proof.table }));
    await expectFullValueCopy(page, proof);
    await expectExportAnchorsUseCurrentQuery(page, proof);
  });
});

test.describe("Timeline reduced-motion browser proof", () => {
  test.use({ reducedMotion: "reduce" });

  test("keeps Timeline rows static with reduced motion", async ({ page }) => {
    await login(page);
    await expectReducedMotionStableRows(page);
  });
});


test("Phase251 Timeline record lookup and actor lifecycle", async ({ page }) => {
  await page.setViewportSize({ width: 375, height: 900 });
  await installControlledClipboard(page);
  await login(page);
  const seeded = await seedPaths(page);
  const rowParts = new URL(seeded.row, page.url()).pathname.split("/");
  const table = decodeURIComponent(rowParts.at(-2)!);
  const rowId = decodeURIComponent(rowParts.at(-1)!);
  await page.goto("/audit");
  await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
  await expect(page).toHaveURL(/\/audit\/timeline\?/);
  await expectLiveViewConnected(page);
  await page.locator(".tl-timeline-record-lookup > summary").click();
  const recordForm = page.locator("#tl-record-lookup");
  await recordForm.locator('[name="record_lookup[table]"]').selectOption(table);
  await recordForm.locator('[name="record_lookup[record_id]"]').fill(rowId);
  const open = recordForm.getByRole("button", { name: "Open record history", exact: true });
  await open.focus();
  await expect(open).toBeFocused();
  await page.keyboard.press("Enter");
  await expect.poll(() => new URL(page.url()).pathname).toBe(new URL(seeded.row, page.url()).pathname);
  expect(new URL(page.url()).searchParams.get("origin")).toBe("timeline");
  await expect(page.getByTestId("row-history-drawer")).toBeVisible();
  await expect(page.getByRole("alert").filter({ hasText: "This snapshot time is invalid." })).toHaveCount(0);
  await page.reload();
  await expectLiveViewConnected(page);
  await expect(page.getByTestId("row-history-drawer").getByRole("heading", { name: /^Snapshot as of/ })).toBeVisible();

  await page.getByTestId("row-history-drawer").getByRole("link", { name: "Close", exact: true }).click();
  await expect(page).toHaveURL(/\/audit\/timeline\?/);
  await expectLiveViewConnected(page);
  await expect(page.locator("#timeline-filters")).toBeVisible();
  await page.locator("#filter-from").fill("2020-01-01T00:00");
  await page.locator("#filter-to").fill("2099-01-01T00:00");
  const correlation = "walk-acme-4521-close";
  const details = await openTimelineFilters(page);
  await details.getByLabel("Request or job ID", { exact: true }).fill(correlation);
  await page.locator("#timeline-filters").getByRole("button", { name: "Apply", exact: true }).click();
  await expect.poll(() => new URL(page.url()).searchParams.get("correlation_id")).toBe(correlation);
  await page.reload();
  await expectLiveViewConnected(page);
  await expect(page.locator("#filter-correlation-id")).toHaveValue(correlation);
  await page.goBack();
  await expectLiveViewConnected(page);
  await expect(page.locator("#filter-correlation-id")).toHaveValue("");
  await page.goForward();
  await expectLiveViewConnected(page);
  await expect.poll(() => new URL(page.url()).searchParams.get("correlation_id")).toBe(correlation);

  await page.goto("/audit/actors/service_account/zendesk-sync");
  await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
  await expectLiveViewConnected(page);
  await expect(page.locator(".tl-detail-header__title")).toContainText("service_account actor");
  await expect(page.getByTestId("actor-transaction-row").first()).toBeVisible();
  await page.locator(".tl-detail-header").getByRole("link", { name: "Open timeline", exact: true }).click();
  await expect.poll(() => new URL(page.url()).searchParams.get("actor_kind")).toBe("service_account");
  expect(new URL(page.url()).searchParams.get("actor_id")).toBe("zendesk-sync");
  await page.getByTestId("timeline-row").first().getByTestId("transaction-link").click();
  const actorPivot = page.locator('.tl-transaction__detail-header a[href="/audit/actors/service_account/zendesk-sync"]');
  await expect(actorPivot).toBeVisible();
  await actorPivot.click();
  await expect(page.locator(".tl-detail-header__title")).toContainText("service_account actor");

  // Read existing seeded examples only. Never fabricate a person link or mutate paired data.
  const partition = process.env.MIX_TEST_PARTITION ?? "";
  expect(partition).toMatch(/^(?:\d+|p251pair)?$/);
  expect(process.env.THREADLINE_E2E).toBe("1");
  if (partition === "p251pair") {
    expect(new URL(page.url()).origin).toBe("http://127.0.0.1:60152");
    expect(process.env.DB_HOST).toBe("127.0.0.1");
    expect(process.env.DB_PORT).toBe("60025");
  }
  const negativeIds = execFileSync("psql", ["-X", "-h", process.env.DB_HOST ?? "localhost", "-p", process.env.DB_PORT ?? "5432", "-U", "postgres", "-d", `threadline_phoenix_test${partition}`, "-v", "ON_ERROR_STOP=1", "-At", "-c",
    "SELECT json_build_array((SELECT id FROM threadline.audit_transactions WHERE actor_ref IS NULL ORDER BY id LIMIT 1), (SELECT id FROM threadline.audit_transactions WHERE actor_ref->>'type' = 'anonymous' AND actor_ref->>'id' IS NULL ORDER BY id LIMIT 1))::text",
  ], { env: { ...process.env, PGPASSWORD: process.env.PGPASSWORD ?? "postgres" }, encoding: "utf8" });
  const ids = JSON.parse(negativeIds) as string[];
  expect(ids).toHaveLength(2);
  for (const id of ids) {
    expect(id).toMatch(/^[0-9a-f-]{36}$/i);
    await page.goto(`/audit/transactions/${id}`);
    await expectLiveViewConnected(page);
    await expect(page.getByRole("heading", { name: "Transaction", exact: true })).toBeVisible();
    await expect(page.locator(`.tl-transaction__detail-header button[data-tl-copy="${id}"]`)).toBeVisible();
    await expect(page.locator('.tl-transaction__detail-header a[href*="/actors/"]')).toHaveCount(0);
  }
  const longId = `integration-long-${"id".repeat(80)}`;
  await page.goto(`/audit/actors/service_account/${longId}`);
  await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
  await expectLiveViewConnected(page);
  await expect(page.getByRole("heading", { name: "No actor activity recorded", exact: true })).toBeVisible();
  const copy = page.getByRole("button", { name: "Copy actor id", exact: true });
  await expect(copy).toHaveAttribute("data-tl-copy", longId);
  await expectNoHorizontalOverflow(page);
  await copy.click();
  await expect.poll(() => page.evaluate(() => (window as any).__phase251CopyCounter.lastValue)).toBe(longId);
  expect(await page.evaluate(() => (window as any).__phase251CopyCounter.count)).toBe(1);
  await expect(page.locator(".tl-copy-toast .tl-toast__body")).toHaveText("Copied to clipboard");
});
