import { test, expect, Page } from "@playwright/test";

const password = process.env.DEMO_SEED_PASSWORD ?? "password123456";
const adminEmail = "admin@example.com";
const rowTable = "ticket_replies";

async function login(page: Page, email: string) {
  await page.goto("/users/log_in", { waitUntil: "domcontentloaded" });
  const form = page.locator("#login_form");
  await form.getByLabel("Email").fill(email);
  await form.getByLabel("Password").fill(password);
  await form.getByRole("button", { name: /log in/i }).click();
  await expect(page).toHaveURL("/", { timeout: 30_000 });
}

// The server-rendered page is visible before the LiveView joins. A click made
// in that window is lost, or reloads the page it was made on.
async function joined(page: Page) {
  await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
}

// Resolves after the next patch the server sends on its own. On these pages that
// is the coverage poll; an answer to a click is a reply, not a "diff". The
// channel calls its handlers in order, so this one runs after the page is patched.
async function serverPatch(page: Page) {
  await page.evaluate(
    () =>
      new Promise<void>((resolve) => {
        (window as any).liveSocket.main.channel.on("diff", () => resolve());
      }),
  );
}

// Holds the server's replies until the returned function is called, so a test can
// act on the page before the view has joined.
async function holdJoin(page: Page) {
  let release = () => {};
  const released = new Promise<void>((resolve) => (release = resolve));
  await page.routeWebSocket(/\/live\/websocket/, (socket) => {
    const server = socket.connectToServer();
    server.onMessage((message) => void released.then(() => socket.send(message)));
  });
  return release;
}

// A value too long to show whole, so its change has a "Show full" control.
async function createLongValuePost(page: Page) {
  const correlation = `tl273-disclosure-${Date.now()}-${Math.random().toString(16).slice(2)}`;
  const response = await page.request.post("/api/posts", {
    data: { post: { title: `Held open ${"long-value-".repeat(8)}`, slug: correlation } },
    headers: {
      "content-type": "application/json",
      "x-correlation-id": correlation,
      "x-request-id": correlation,
    },
  });
  expect(response.status()).toBe(201);
  return correlation;
}

const postsTimeline = "/audit/timeline?table=posts&from=2020-01-01T00:00&to=2099-01-01T00:00";

async function gotoTicketRepliesTimeline(page: Page) {
  await page.goto(`/audit/timeline?table=${encodeURIComponent(rowTable)}`);
  await expect(page.locator("#filter-table")).toHaveValue(rowTable);
  await joined(page);
}

async function openFirstTicketReplyTransaction(page: Page) {
  await gotoTicketRepliesTimeline(page);

  const timelineRow = page.getByTestId("timeline-row").filter({ hasText: rowTable }).first();
  await expect(timelineRow).toBeVisible();

  const transactionLink = timelineRow.getByTestId("transaction-link");
  await expect(transactionLink).toBeVisible();
  const transactionHref = await transactionLink.getAttribute("href");
  expect(transactionHref, `expected ${rowTable} transaction href`).not.toBeNull();

  await transactionLink.click();
  await expect(page).toHaveURL(/\/audit\/transactions\/[^/]+$/);
  await expect(page.getByTestId("transaction-change-row").first()).toBeVisible();
  await joined(page);

  return transactionHref!;
}

test.describe("operator surface (demo fiction)", () => {
  test.beforeEach(async ({ page }) => {
    await login(page, adminEmail);
  });

  test("ticket_replies table filter surfaces current seeded activity", async ({ page }) => {
    await gotoTicketRepliesTimeline(page);

    const row = page.getByTestId("timeline-row").filter({ hasText: rowTable }).first();
    await expect(row).toBeVisible();
    await expect(row.getByTestId("transaction-link")).toHaveAttribute(
      "href",
      /\/audit\/transactions\/[^/]+$/,
    );
  });

  test("evidence detail shows the saved cleanup result", async ({ page }) => {
    await page.goto("/audit/evidence");

    await expect(page.getByText("Completed").first()).toBeVisible();
    await expect(page.getByText("Recorded by").first()).toBeVisible();
    await expect(page.locator('.tl-secondary-ref[data-tl-copy*="7d3f9c2a-1b4e-4c8d-9f2a-6e5b8d1c3a70"]')).toBeVisible();
  });

  test("ticket_replies row history shows redacted capture", async ({ page }) => {
    await openFirstTicketReplyTransaction(page);

    const historyLink = page
      .getByTestId("transaction-change-row")
      .filter({ hasText: rowTable })
      .getByTestId("row-history-link")
      .first();
    await expect(historyLink).toBeVisible();
    await historyLink.click();

    await expect(page).toHaveURL(/\/history\/ticket_replies\//);
    await expect(page.getByTestId("row-history-drawer").getByText("[REDACTED]")).toBeVisible();
  });

  // Joining patches the whole page, as the coverage poll does later. Hold the
  // join so the control is opened before it, every time.
  test("phone navigation opened before the view joins stays open", async ({ page }, testInfo) => {
    test.skip(testInfo.project.name !== "mobile-chromium", "the menu button shows at phone width only");

    const release = await holdJoin(page);
    await page.goto("/audit/timeline");
    const main = page.locator("[data-phx-main]");
    const panel = page.locator(".tl-shell-nav__panel");
    await expect(main).not.toHaveClass(/phx-connected/);
    await page.locator(".tl-shell-nav__toggle").click();
    await expect(panel).toBeVisible();

    release();
    await joined(page);
    await expect(panel).toBeVisible();
  });

  test("a full value opened before the view joins stays open", async ({ page }) => {
    const correlation = await createLongValuePost(page);
    await page.goto(`${postsTimeline}&correlation_id=${correlation}`);
    const link = page.getByTestId("transaction-link");
    const href = await link.getAttribute("href");

    const release = await holdJoin(page);
    await page.goto(href!);
    const main = page.locator("[data-phx-main]");
    const fullValue = page.locator("details.tl-full-value").first();
    await expect(main).not.toHaveClass(/phx-connected/);
    await fullValue.locator("summary").click();
    await expect(fullValue).toHaveAttribute("open", "");

    release();
    await joined(page);
    await expect(fullValue).toHaveAttribute("open", "");
  });

  // Opening the lookup patches its whole form. A slow reply used to put the
  // untouched select back over the table already picked.
  test("a table picked while Look up a record opens stays picked", async ({ page }) => {
    await page.goto("/audit/timeline");
    await joined(page);
    await page.evaluate(() => (window as any).liveSocket.enableLatencySim(500));

    const summary = page.locator(".tl-timeline-record-lookup > summary");
    const form = page.locator("#tl-record-lookup");
    const table = form.locator('[name="record_lookup[table]"]');
    // A filter chosen and not yet applied, in the form beside the lookup.
    const actorKind = page.locator('#timeline-filters select[name="filter[actor_kind]"]');
    await actorKind.selectOption("user");
    await summary.click();
    await table.selectOption(rowTable);
    // Only a control without focus can be overwritten.
    const recordId = form.locator('[name="record_lookup[record_id]"]');
    await recordId.fill("4521");

    await expect(page.locator(".phx-click-loading")).toHaveCount(0);
    await expect(table).toHaveValue(rowTable);
    await expect(actorKind).toHaveValue("user");

    // More filters is a reply too: what was typed and not applied stays.
    const tableFilter = page.locator('#timeline-filters [name="filter[table]"]');
    const actorId = page.locator('#timeline-filters [name="filter[actor_id]"]');
    await tableFilter.fill(rowTable);
    await actorId.fill("4521");
    const moreFilters = page.locator(".tl-timeline-more-filters");
    await moreFilters.locator(":scope > summary").click();
    await expect(page.locator(".phx-click-loading")).toHaveCount(0);
    await expect(moreFilters).toHaveAttribute("open", "");
    await expect(tableFilter).toHaveValue(rowTable);
    await expect(actorId).toHaveValue("4521");
    await expect(actorKind).toHaveValue("user");

    // The form keeps its own values, so check it still submits, shows an error
    // and submits again.
    const submit = form.getByRole("button", { name: "Open record history", exact: true });
    await recordId.fill("");
    await submit.click();
    await expect(page.locator(".tl-timeline-record-lookup .tl-alert")).toContainText("Enter a record id.");
    await expect(table).toHaveValue(rowTable);
    await recordId.fill("4521");
    await submit.click();
    await expect.poll(() => new URL(page.url()).pathname).toBe(`/audit/rows/${rowTable}/4521`);
  });

  // LiveView drops a click on an element still awaiting its reply, while the
  // browser toggles the disclosure anyway. The reply then undid the second press.
  test("a disclosure reopened before the reply arrives stays open", async ({ page }) => {
    for (const [path, selector] of [
      ["/audit/timeline", ".tl-timeline-record-lookup"],
      ["/audit/timeline", ".tl-timeline-more-filters"],
      ["/audit/policy/redaction", "details.tl-policy__row"],
    ]) {
      await page.goto(path);
      await joined(page);
      const disclosure = page.locator(selector).first();
      const summary = disclosure.locator(":scope > summary");
      const waiting = page.locator(".phx-click-loading");

      await summary.click();
      await expect(waiting).toHaveCount(0);
      await expect(disclosure).toHaveAttribute("open", "");

      await page.evaluate(() => (window as any).liveSocket.enableLatencySim(500));
      await summary.click();
      await summary.click();
      await expect(waiting).toHaveCount(0);
      await expect.soft(disclosure, selector).toHaveAttribute("open", "");
      await page.evaluate(() => (window as any).liveSocket.disableLatencySim());
    }
  });

  // One real coverage poll, 30 seconds after the view joins, patches every
  // operator page. What the operator opened stays open through it.
  test("opened disclosures stay open past a coverage poll", async ({ page, context }, testInfo) => {
    test.skip(testInfo.project.name !== "mobile-chromium", "one project: this test waits for a real poll");
    test.setTimeout(90_000);

    const correlation = await createLongValuePost(page);

    // The full value is on the transaction page; a second tab lets one wait
    // cover both pages.
    const detail = await context.newPage();
    await detail.goto(`${postsTimeline}&correlation_id=${correlation}`);
    await joined(detail);
    await detail.getByTestId("transaction-link").click();
    await expect(detail).toHaveURL(/\/audit\/transactions\/[^/]+/);
    await expect(detail.getByTestId("transaction-change-row")).toBeVisible();
    await joined(detail);
    const fullValue = detail.locator("details.tl-full-value").first();
    await fullValue.locator("summary").click();
    await expect(fullValue).toHaveAttribute("open", "");

    await page.goto(postsTimeline);
    await joined(page);
    const lookup = page.locator(".tl-timeline-record-lookup");
    const moreFilters = page.locator(".tl-timeline-more-filters");
    const navPanel = page.locator(".tl-shell-nav__panel");
    await lookup.locator("summary").click();
    await moreFilters.locator("summary").click();
    await page.locator(".tl-shell-nav__toggle").click();
    await expect(lookup).toHaveAttribute("open", "");
    await expect(moreFilters).toHaveAttribute("open", "");
    await expect(navPanel).toBeVisible();

    await Promise.all([serverPatch(page), serverPatch(detail)]);

    await expect.soft(navPanel, "phone navigation").toBeVisible();
    await expect.soft(lookup, "Look up a record").toHaveAttribute("open", "");
    await expect.soft(moreFilters, "More filters").toHaveAttribute("open", "");
    await expect.soft(fullValue, "full value").toHaveAttribute("open", "");
  });

  test("ticket_replies delete row opens actor transaction", async ({ page }) => {
    await gotoTicketRepliesTimeline(page);

    const deleteRow = page
      .getByTestId("timeline-row")
      .filter({ hasText: rowTable })
      .filter({ hasText: "DELETE" })
      .first();
    await expect(deleteRow).toBeVisible();
    await deleteRow.getByTestId("transaction-link").click();

    await expect(page).toHaveURL(/\/audit\/transactions\/[^/]+$/);
    await expect(page.locator('a[href^="/audit/actors/user/"]').first()).toBeVisible();
    await expect(
      page
        .getByTestId("transaction-change-row")
        .filter({ hasText: rowTable })
        .filter({ hasText: "DELETE" }),
    ).toBeVisible();
  });
});
