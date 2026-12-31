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
  // server's replies so the menu is opened before the join, every time.
  test("phone navigation opened before the view joins stays open", async ({ page }, testInfo) => {
    test.skip(testInfo.project.name !== "mobile-chromium", "the menu button shows at phone width only");

    let release = () => {};
    const released = new Promise<void>((resolve) => (release = resolve));
    await page.routeWebSocket(/\/live\/websocket/, (socket) => {
      const server = socket.connectToServer();
      server.onMessage((message) => void released.then(() => socket.send(message)));
    });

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
