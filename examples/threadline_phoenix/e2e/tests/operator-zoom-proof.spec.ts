import { installControlledClipboard } from "../support/operator-browser-evidence.js";
import { chromium, expect, test } from "@playwright/test";
import { execFileSync } from "node:child_process";
import { createRequire } from "node:module";
import { setAndReadTabZoom, withIsolatedZoomContext } from "../support/operator-tab-zoom.js";

const require = createRequire(import.meta.url);
const password = process.env.DEMO_SEED_PASSWORD ?? "password123456";
const acceptMode = process.env.THREADLINE_ZOOM_ACCEPT === "1";
type PageObservation = Awaited<ReturnType<typeof observePage>> & {
  overlay?: { opened: boolean; dismissed: boolean; focusReturned: boolean };
  tabZoom?: { tabId: number; zoomFactor: number };
};

test("isolated Chromium tab reports real 200% zoom on the operator investigation journey", async ({}, testInfo) => {
  test.skip(testInfo.project.name !== "desktop-chromium", "The extension proof runs only in desktop-chromium");

  await withIsolatedZoomContext(chromium, async (context, page) => {
    if (process.env.THREADLINE_PHASE253_CONTROLLED_CLIPBOARD === "1") await installControlledClipboard(page);
    const baseURL = testInfo.project.use.baseURL ?? "http://127.0.0.1:4002";
    await page.goto(new URL("/users/log_in", String(baseURL)).toString());
    const form = page.locator("#login_form");
    await form.getByLabel("Email").fill("admin@example.com");
    await form.getByLabel("Password").fill(password);
    await form.getByRole("button", { name: /log in/i }).click();
    await expect(page).toHaveURL(new URL("/", String(baseURL)).toString(), { timeout: 30_000 });
    await page.goto(new URL("/audit", String(baseURL)).toString());
    await expect(page.locator(".threadline-ui").first()).toBeVisible();
    await expect(page.locator("[data-phx-main].phx-connected")).toBeVisible();

    const zoom = await setAndReadTabZoom(context, page);
    expect(zoom.zoomFactor).toBe(2);
    expect(zoom.tabId).toBeGreaterThan(0);

    const observations: PageObservation[] = [];
    await expect(page).toHaveURL(/\/audit\/timeline\?/);
    await expect(page.getByRole("heading", { name: "Timeline" })).toBeVisible();
    const landingFilters = page.locator("#timeline-filters");
    const recordLookup = page.locator(".tl-timeline-record-lookup");
    await recordLookup.locator("summary").click();
    const recordForm = page.locator("#tl-record-lookup");
    const landingObservation: PageObservation = await observePage(page, "Timeline landing", [
      ["From date", landingFilters.getByLabel("From (UTC)", { exact: true })],
      ["To date", landingFilters.getByLabel("To (UTC)", { exact: true })],
      ["Table filter", landingFilters.getByLabel("Table", { exact: true })],
      ["Actor kind", landingFilters.getByLabel("Actor kind", { exact: true })],
      ["Actor ID", landingFilters.getByLabel("Actor ID", { exact: true })],
      ["Record history disclosure", recordLookup.locator("summary")],
      ["Record history table", recordForm.getByLabel("Table", { exact: true })],
      ["Record history ID", recordForm.getByLabel("Record id", { exact: true })],
      ["Open record history", recordForm.getByRole("button", { name: "Open record history", exact: true })],
      ["Apply query", landingFilters.getByRole("button", { name: "Apply", exact: true })],
    ], acceptMode);
    landingObservation.tabZoom = { tabId: zoom.tabId, zoomFactor: zoom.zoomFactor };
    observations.push(landingObservation);

    await page.goto(new URL("/audit/timeline?table=ticket_replies&from=2020-01-01T00%3A00&to=2099-01-01T00%3A00", String(baseURL)).toString());
    await expect(page.locator("[data-phx-main].phx-connected")).toBeVisible();
    const timelineZoom = await setAndReadTabZoom(context, page);
    expect(timelineZoom.tabId).toBe(zoom.tabId);
    expect(timelineZoom.zoomFactor).toBe(2);
    await expect(page.getByRole("heading", { name: "Timeline" })).toBeVisible();
    await expect(page.getByRole("button", { name: "Apply", exact: true })).toBeVisible();
    await expect(page.locator("#filter-correlation-id")).toBeHidden();
    const more = page.locator("#timeline-filters .tl-timeline-more-filters");
    const moreSummary = more.locator("summary");
    await moreSummary.click();
    const advancedObservation = await observePage(page, "Timeline advanced filters", [
      ["Request or job ID", more.getByLabel("Request or job ID", { exact: true })],
      ["Schema filter", more.getByLabel("Schema", { exact: true })],
      ["Apply with advanced filters", page.getByRole("button", { name: "Apply", exact: true })],
    ], acceptMode);
    await moreSummary.click();
    await expect(more.getByLabel("Request or job ID", { exact: true })).toBeHidden();

    const toolsButton = page.getByRole("button", { name: "Search tools", exact: true });
    let overlay = { openerVisible: false, opened: false, dismissed: false, focusReturned: false };
    overlay.openerVisible = await toolsButton.isVisible();
    if (overlay.openerVisible) {
      await toolsButton.click();
      const drawer = page.getByRole("dialog", { name: "Search tools" });
      await expect(drawer).toBeVisible({ timeout: 2_000 }).catch(() => undefined);
      overlay.opened = await drawer.isVisible();
      if (overlay.opened) {
        await page.keyboard.press("Escape");
        await expect(drawer).toBeHidden({ timeout: 2_000 }).catch(() => undefined);
        overlay.dismissed = !(await drawer.isVisible());
        overlay.focusReturned = await toolsButton.evaluate((element) => element === document.activeElement);
        if (!overlay.dismissed) {
          const close = drawer.getByRole("button", { name: "Close", exact: true });
          if (await close.isVisible()) {
            await close.click();
            await expect(drawer).toBeHidden({ timeout: 2_000 }).catch(() => undefined);
          }
        }
      }
    }
    const timelineObservation: PageObservation = await observePage(page, "Timeline", [
      ["From date", page.getByLabel("From (UTC)", { exact: true })],
      ["To date", page.getByLabel("To (UTC)", { exact: true })],
      ["Table filter", page.locator("#timeline-filters").getByLabel("Table", { exact: true })],
      ["Actor kind", page.getByLabel("Actor kind", { exact: true })],
      ["Actor ID", page.getByLabel("Actor ID", { exact: true })],
      ["More filters disclosure", moreSummary],
      ["Search tools", toolsButton],
      ["Apply query", page.getByRole("button", { name: "Apply", exact: true })],
    ], acceptMode);
    const themeControls = await openThemeControls(page);
    const themeObservation = await observePage(page, "Timeline theme", themeControls, acceptMode);
    timelineObservation.controls.push(...advancedObservation.controls);
    timelineObservation.controls.push(...themeObservation.controls);
    timelineObservation.overlay = overlay;
    timelineObservation.tabZoom = { tabId: timelineZoom.tabId, zoomFactor: timelineZoom.zoomFactor };
    observations.push(timelineObservation);
    if (acceptMode) {
      expect(overlay.opened, "Timeline Search tools did not open at 200% zoom").toBe(true);
      expect(overlay.dismissed, "Escape did not dismiss Timeline Search tools").toBe(true);
      expect(overlay.focusReturned, "Focus did not return to Search tools after dismissal").toBe(true);
    }

    const transactionLink = page.getByTestId("timeline-row").filter({
      has: page.locator(".tl-change__op").filter({ hasText: /^UPDATE$/ }),
    }).first().getByTestId("transaction-link");
    await expect(transactionLink).toBeVisible();
    const transactionHref = await transactionLink.getAttribute("href");
    expect(transactionHref).not.toBeNull();
    const transactionUrl = new URL(transactionHref!, String(baseURL));
    expect(transactionUrl.pathname).toMatch(/^\/audit\/transactions\/[^/?]+$/);
    expect(transactionUrl.origin).toBe(new URL(page.url()).origin);
    expect(transactionUrl.searchParams.get("origin")).toBe("timeline");
    expect(transactionUrl.searchParams.get("table")).toBe("ticket_replies");
    expect(transactionUrl.searchParams.get("from")).toBe(new URL(page.url()).searchParams.get("from"));
    expect(transactionUrl.searchParams.get("to")).toBe(new URL(page.url()).searchParams.get("to"));
    await page.goto(new URL(transactionHref!, String(baseURL)).toString());
    await expect(page.locator("[data-phx-main].phx-connected")).toBeVisible();
    const transactionZoom = await setAndReadTabZoom(context, page);
    expect(transactionZoom.tabId).toBe(zoom.tabId);
    expect(transactionZoom.zoomFactor).toBe(2);
    await expect(page.getByTestId("transaction-change-row").first()).toBeVisible();
    const firstChange = page.getByTestId("transaction-change-row").filter({
      has: page.locator(".tl-change__table").filter({ hasText: /^ticket_replies$/ }),
    });
    await expect(firstChange).toHaveCount(1);
    const disclosures = page.locator(
      "details.tl-full-value > summary, details.tl-ref__disclosure > summary, summary:has-text(\"Show full\")",
    );
    await expect(firstChange.locator(".tl-change__heading")).toHaveText("Updated ticket_replies");
    const bodyField = firstChange.locator(".tl-diff__row").filter({
      has: page.locator(".tl-change__field-name").filter({ hasText: /^body$/ }),
    });
    const cells = bodyField.locator(".tl-diff__cell");
    await expect(cells).toHaveCount(2);
    await expect(cells.nth(0).getByText("Before", { exact: true })).toBeVisible();
    await expect(cells.nth(0).getByText("Original reply from Zendesk sync.", { exact: true })).toBeVisible();
    await expect(cells.nth(1).getByText("After", { exact: true })).toBeVisible();
    await expect(cells.nth(1).getByText("Updated reply — issue resolved.", { exact: true })).toBeVisible();
    const beforeBox = (await cells.nth(0).boundingBox())!;
    const afterBox = (await cells.nth(1).boundingBox())!;
    expect(afterBox.y, "Before/After stack at actual 200% zoom").toBeGreaterThanOrEqual(beforeBox.y + beforeBox.height);
    // A full-value disclosure only exists when the seeded change has a long
    // value, so it is required only when the page renders one.
    const transactionControls: [string, import("@playwright/test").Locator][] = [
      ["Transaction ID copy", page.getByRole("button", { name: "Copy transaction id", exact: true })],
      ...((await disclosures.count()) > 0
        ? [["Native full-value disclosure", disclosures.first()] as [string, import("@playwright/test").Locator]]
        : []),
      ["Transaction row history", firstChange.getByTestId("row-history-link")],
    ];
    const transactionObservation: PageObservation = await observePage(page, "Transaction", transactionControls, acceptMode);
    transactionObservation.tabZoom = { tabId: transactionZoom.tabId, zoomFactor: transactionZoom.zoomFactor };
    observations.push(transactionObservation);

    const browserVersion = execFileSync(chromium.executablePath(), ["--version"], { encoding: "utf8" }).trim();
    const result = {
      browserVersion,
      acceptMode,
      playwrightVersion: require("@playwright/test/package.json").version,
      tabId: zoom.tabId,
      tabUrl: zoom.url,
      zoomFactor: zoom.zoomFactor,
      viewport: page.viewportSize(),
      devicePixelRatio: await page.evaluate(() => window.devicePixelRatio),
      observations,
    };
    console.log(`THREADLINE_ZOOM_OBSERVATION=${JSON.stringify(result)}`);
    await testInfo.attach("investigation-real-200-percent-zoom", { body: Buffer.from(JSON.stringify(result)), contentType: "application/json" });
    await testInfo.attach("investigation-real-200-percent-zoom-after-only", { body: await page.screenshot(), contentType: "image/png" });

    if (acceptMode) {
      for (const observation of observations) {
        expect(observation.overflow, `${observation.route} has whole-page horizontal overflow`).toBeLessThanOrEqual(1);
        for (const control of observation.controls) {
          expect(control.visible, `${observation.route} control ${control.name} is hidden`).toBe(true);
          expect(control.reachable, `${observation.route} control ${control.name} is off-screen or covered`).toBe(true);
        }
      }
    }
  });
});

test("inspection routes preserve exact scope and controls at verified real 200% tab zoom", async ({}, testInfo) => {
  test.skip(testInfo.project.name !== "desktop-chromium", "The extension proof runs only in desktop-chromium");
  await withIsolatedZoomContext(chromium, async (context, page) => {
    if (process.env.THREADLINE_PHASE253_CONTROLLED_CLIPBOARD === "1") await installControlledClipboard(page);
    const baseURL = String(testInfo.project.use.baseURL ?? "http://127.0.0.1:4002");
    let blockReconnect = false;
    await page.routeWebSocket(/\/live\/websocket/, (socket) => {
      if (blockReconnect) socket.close();
      else socket.connectToServer();
    });
    const visit = async (path: string) => {
      await page.goto(new URL(path, baseURL).toString());
      if (path.startsWith("/audit")) await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
    };
    await visit("/users/log_in");
    const form = page.locator("#login_form");
    await form.getByLabel("Email").fill("admin@example.com");
    await form.getByLabel("Password").fill(password);
    await form.getByRole("button", { name: /log in/i }).click();
    await expect(page).toHaveURL(new URL("/", baseURL).toString());
    const observations: PageObservation[] = [];

    await visit("/audit/coverage?schema=public");
    const coverageZoom = await setAndReadTabZoom(context, page);
    expect(coverageZoom.zoomFactor).toBe(2);
    await expect(page.locator("#coverage-schema")).toHaveValue("public");
    observations.push({ ...await observePage(page, "Coverage", [
      ["Host schema", page.locator("#coverage-schema")],
      ["Refresh coverage", page.getByRole("button", { name: "Refresh coverage", exact: true })],
    ], true), tabZoom: coverageZoom });

    await visit("/audit/evidence");
    const seeded = page.locator(".tl-record-card").filter({ has: page.locator('code[data-tl-copy*="walk-retention-offboarded-co"]') });
    await expect(seeded).toHaveCount(1);
    const reference = (await seeded.locator("code[data-tl-copy]").getAttribute("data-tl-copy"))!;
    expect(JSON.parse(reference).run_id).toBe("walk-retention-offboarded-co");
    await visit(`/audit/evidence?subject=retention_run&subject_ref_json=${encodeURIComponent(reference)}`);
    const evidenceZoom = await setAndReadTabZoom(context, page);
    expect(evidenceZoom.tabId).toBe(coverageZoom.tabId);
    // The selected result card carries the copyable run reference.
    await expect(
      page.locator(".tl-record-card").first().locator('code[data-tl-copy*="walk-retention-offboarded-co"]'),
    ).toBeVisible();
    // The card itself is not focusable; its copyable reference is the reachable control.
    const resultCard = page.locator(".tl-record-card").first();
    const resultReference = resultCard.getByRole("button", { name: "Copy reference", exact: true });
    observations.push({ ...await observePage(page, "Results", [["Cleanup result", resultReference]], true), tabZoom: evidenceZoom });

    await visit("/audit/policy/redaction?schema=public");
    const policyZoom = await setAndReadTabZoom(context, page);
    expect(policyZoom.tabId).toBe(coverageZoom.tabId);
    const posture = page.getByRole("region", { name: "Redaction policy posture" });
    await expect(posture).toBeVisible();
    await expect(posture).toContainText("Tables with drift");
    const row = page.locator("details.tl-policy__row").filter({ has: page.getByText("posts", { exact: true }) });
    observations.push({ ...await observePage(page, "Redaction policy", [
      ["Refresh policy inspection", page.getByRole("button", { name: "Refresh policy inspection", exact: true })],
      ["Exact posts policy disclosure", row.locator("summary")],
    ], true), tabZoom: policyZoom });
    await page.keyboard.press("Enter");
    await expect(row).toHaveAttribute("open", "");
    await expect(row.getByRole("table")).toBeVisible();

    const longCorrelation = `zoom-proof-filter-${"x".repeat(80)}`;
    await visit(`/audit/exports?table=ticket_replies&correlation_id=${encodeURIComponent(longCorrelation)}`);
    const exportZoom = await setAndReadTabZoom(context, page);
    expect(exportZoom.tabId).toBe(coverageZoom.tabId);
    expect(exportZoom.zoomFactor).toBe(2);
    await expect(page.getByTestId("timeline-export-context")).toContainText("zoom-proof-filt");
    await expect(page.getByTestId("export-jobs")).toBeVisible();
    observations.push({ ...await observePage(page, "Exports", [
      ["Queue Timeline export", page.getByRole("button", { name: "Queue Timeline export", exact: true })],
      ["Export details", page.getByTestId("export-jobs").getByRole("link", { name: /Timeline export for/ }).first()],
    ], true), tabZoom: exportZoom });

    const root = page.locator("[data-phx-main]");
    const main = page.locator("#tl-main");
    await main.focus();
    blockReconnect = true;
    await page.evaluate(() => (window as any).liveSocket.disconnect());
    await expect(root).toHaveClass(/phx-loading/);
    const reconnectBanner = page.locator(".tl-reconnect-banner");
    await expect(reconnectBanner).toBeVisible();
    await expect(reconnectBanner.locator(".tl-reconnect-banner__reconnecting")).toHaveText(
      "Reconnecting. Actions resume after the data refreshes.",
    );
    const bannerLayout = await page.evaluate(() => ({
      viewportWidth: window.innerWidth,
      documentWidth: document.documentElement.scrollWidth,
      clientWidth: document.documentElement.clientWidth,
      bannerWidth: document.querySelector(".tl-reconnect-banner")!.scrollWidth,
      bannerClientWidth: document.querySelector(".tl-reconnect-banner")!.clientWidth,
    }));
    expect(bannerLayout.viewportWidth).toBe(640);
    expect(bannerLayout.documentWidth - bannerLayout.clientWidth).toBeLessThanOrEqual(1);
    expect(bannerLayout.bannerWidth - bannerLayout.bannerClientWidth).toBeLessThanOrEqual(1);
    await expect(main).toBeVisible();
    await expect.poll(() => page.evaluate(() => document.activeElement?.id)).toBe("tl-main");
    observations.push({
      route: "Reconnect status at 200%",
      path: new URL(page.url()).pathname + new URL(page.url()).search,
      viewport: { width: bannerLayout.viewportWidth, height: page.viewportSize()?.height },
      documentWidth: bannerLayout.documentWidth,
      clientWidth: bannerLayout.clientWidth,
      overflow: bannerLayout.documentWidth - bannerLayout.clientWidth,
      controls: [{ name: "Reconnecting status", visible: true, reachable: true, focused: false }],
      tabZoom: exportZoom,
    });
    blockReconnect = false;
    await page.evaluate(() => (window as any).liveSocket.connect());
    await expect(root).toHaveClass(/phx-connected/);
    await expect(reconnectBanner).toBeHidden();

    await visit("/audit/policy/retention");
    const retentionZoom = await setAndReadTabZoom(context, page);
    expect(retentionZoom.tabId).toBe(coverageZoom.tabId);
    expect(retentionZoom.zoomFactor).toBe(2);
    await expect(page.locator("#retention-runs")).toBeVisible();
    // History links to the start-cleanup screen, which estimates on open and then
    // offers the review action.
    await page.getByRole("link", { name: "Start a cleanup", exact: true }).first().click();
    const start = page.getByRole("button", { name: "Start the cleanup", exact: true });
    await expect(start).toBeVisible();
    observations.push({ ...await observePage(page, "Retention history", [
      ["Start the cleanup", start],
    ], true), tabZoom: retentionZoom });
    await page.setViewportSize({ width: 1280, height: 420 });
    expect((await setAndReadTabZoom(context, page)).zoomFactor).toBe(2);
    await start.click();
    const pruneDialog = page.getByRole("dialog", { name: "Permanently delete old audit history?" });
    await expect(pruneDialog).toBeVisible();
    await expect(pruneDialog).toContainText("This cleanup applies to audit history across all tenants in this audit store");
    const keepAuditData = pruneDialog.getByRole("button", { name: "Keep audit data", exact: true });
    await keepAuditData.scrollIntoViewIfNeeded();
    observations.push({ ...await observePage(page, "Retention confirmation at 200%", [
      ["Confirmation policy name", pruneDialog.getByRole("textbox", { name: "Policy name to confirm" })],
      ["Keep audit data", keepAuditData],
    ], true), tabZoom: retentionZoom });
    await testInfo.attach("retention-real-200-percent-zoom-after-only", { body: await page.screenshot(), contentType: "image/png" });
    await keepAuditData.click();
    await expect(page.locator("#prune-confirm")).toBeHidden();
    // The review action unmounts with the preview; focus lands on the page main.
    await expect(page.locator("#tl-main")).toBeFocused();

    console.log(`THREADLINE_INSPECTION_ZOOM_OBSERVATION=${JSON.stringify(observations)}`);
    await testInfo.attach("inspection-real-200-percent-zoom", { body: Buffer.from(JSON.stringify(observations, null, 2)), contentType: "application/json" });
  });
});

async function observePage(
  page: import("@playwright/test").Page,
  route: string,
  targets: [string, import("@playwright/test").Locator][],
  requireReachable: boolean,
) {
  const controls = [];
  for (const [name, locator] of targets) {
    const found = (await locator.count()) > 0;
    if (!found) {
      controls.push({ name, found, visible: false, reachable: false, focused: false });
      if (requireReachable) expect(found, `${route} is missing required control ${name}`).toBe(true);
      continue;
    }

    const target = locator.first();
    const visible = await target.isVisible();
    let state = { reachable: false, focused: false };
    if (visible) {
      await target.scrollIntoViewIfNeeded();
      await target.focus();
      state = await target.evaluate((element) => {
        const label = element instanceof HTMLInputElement && (element.type === "radio" || element.type === "checkbox")
          ? element.labels?.[0]
          : undefined;
        const pointerTarget = label ?? element;
        const rect = pointerTarget.getBoundingClientRect();
        const x = rect.left + Math.min(Math.max(rect.width / 2, 1), Math.max(rect.width - 1, 1));
        const y = rect.top + Math.min(Math.max(rect.height / 2, 1), Math.max(rect.height - 1, 1));
        const hit = document.elementFromPoint(x, y);
        const focused = element === document.activeElement;
        const pointerReachable = rect.width > 0 && rect.height > 0 && rect.left >= -1 && rect.right <= innerWidth + 1 && rect.top >= -1 && rect.bottom <= innerHeight + 1 && hit !== null && (hit === pointerTarget || pointerTarget.contains(hit) || hit.contains(pointerTarget));
        return {
          reachable: focused && pointerReachable,
          focused,
          pointerTarget: `${pointerTarget.tagName.toLowerCase()}${pointerTarget.id ? `#${pointerTarget.id}` : ""}${typeof pointerTarget.className === "string" && pointerTarget.className ? `.${pointerTarget.className.trim().replace(/\s+/g, ".")}` : ""}`,
          targetRect: { left: rect.left, top: rect.top, right: rect.right, bottom: rect.bottom, width: rect.width, height: rect.height },
          hitTarget: hit ? `${hit.tagName.toLowerCase()}${hit.id ? `#${hit.id}` : ""}${typeof hit.className === "string" && hit.className ? `.${hit.className.trim().replace(/\s+/g, ".")}` : ""}` : null,
        };
      });
    }
    controls.push({ name, found, visible, ...state });
    if (requireReachable) {
      expect(visible, `${route} control ${name} is hidden`).toBe(true);
      expect(state.reachable, `${route} control ${name} is off-screen or covered: ${JSON.stringify(state)}`).toBe(true);
    }
  }

  const layout = await page.evaluate((routeName) => {
    const root = document.documentElement;
    return {
      route: routeName,
      path: location.pathname + location.search,
      viewport: { width: window.innerWidth, height: window.innerHeight },
      documentWidth: root.scrollWidth,
      clientWidth: root.clientWidth,
      overflow: root.scrollWidth - root.clientWidth,
    };
  }, route);
  expect(layout.viewport.width, `${route} CSS viewport width at 200% tab zoom`).toBe(640);
  if (requireReachable) expect(layout.overflow, `${route} has whole-page horizontal overflow`).toBeLessThanOrEqual(1);
  return { ...layout, controls };
}

async function openThemeControls(page: import("@playwright/test").Page): Promise<[string, import("@playwright/test").Locator][]> {
  const shell = page.getByTestId("operator-nav-shell");
  const theme = (name: string) => [`${name} theme`, shell.getByRole("button", { name, exact: true })] as [string, import("@playwright/test").Locator];
  const system = shell.getByRole("button", { name: "System", exact: true });
  if (!(await system.isVisible())) {
    const toggle = shell.locator(".tl-shell-nav__toggle");
    if (await toggle.isVisible()) await toggle.click();
  }
  return [theme("System"), theme("Light"), theme("Dark")];
}
