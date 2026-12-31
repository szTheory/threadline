import { expect, Locator, Page, test } from "@playwright/test";
import { randomUUID } from "node:crypto";

const password = process.env.DEMO_SEED_PASSWORD ?? "password123456";
const adminEmail = "admin@example.com";

test.use({ viewport: { width: 375, height: 812 }, isMobile: true });

const destinations = [
  {
    label: "Timeline",
    testId: "operator-nav-timeline",
    path: "/audit/timeline",
  },
  {
    label: "Coverage",
    testId: "operator-nav-coverage",
    path: "/audit/coverage",
  },
  {
    label: "Results",
    testId: "operator-nav-evidence",
    path: "/audit/evidence",
  },
  {
    label: "Redaction",
    testId: "operator-nav-policy",
    path: "/audit/policy/redaction",
  },
  {
    label: "Audit cleanup",
    testId: "operator-nav-retention",
    path: "/audit/policy/retention",
  },
  { label: "Exports", testId: "operator-nav-exports", path: "/audit/exports" },
];

const representativeScreens = [
  "/audit/timeline",
  "/audit/coverage",
  "/audit/evidence",
  "/audit/policy/redaction",
  "/audit/policy/retention",
  "/audit/exports",
];

async function login(page: Page) {
  await page.goto("/users/log_in", { waitUntil: "domcontentloaded" });
  const form = page.locator("#login_form");
  await form.getByLabel("Email").fill(adminEmail);
  await form.getByLabel("Password").fill(password);
  await form.getByRole("button", { name: /log in/i }).click();
  await expect(page).toHaveURL("/", { timeout: 30_000 });
}

async function expectNoHorizontalOverflow(page: Page) {
  const overflow = await page.evaluate(() => {
    const root = document.documentElement;
    return root.scrollWidth - root.clientWidth;
  });

  expect(overflow).toBeLessThanOrEqual(1);
}

async function expectMobileLayoutViewport(page: Page) {
  const viewport = await page.evaluate(() => ({
    hasViewportMeta: !!document.querySelector('meta[name="viewport"]'),
    innerWidth: window.innerWidth,
    rootClientWidth: document.documentElement.clientWidth,
  }));

  expect(viewport.hasViewportMeta).toBeTruthy();
  expect(viewport.innerWidth).toBeLessThanOrEqual(375);
  expect(viewport.rootClientWidth).toBeLessThanOrEqual(375);
}

async function expectReachable(locator: Locator) {
  await locator.scrollIntoViewIfNeeded();
  await expect(locator).toBeVisible();
}

async function expectLiveViewConnected(page: Page) {
  const liveRoot = page.locator("[data-phx-main]").first();
  if ((await liveRoot.count()) > 0) {
    await expect(liveRoot).toHaveClass(/phx-connected/);
  }
}

async function expectHeaderDestinationsReachable(page: Page) {
  await expectLiveViewConnected(page);
  const shell = page.getByTestId("operator-nav-shell");
  await expect(shell).toBeVisible();
  const toggle = shell.locator(".tl-shell-nav__toggle");
  const nav = shell.locator(".tl-shell-nav__panel");
  if ((await toggle.isVisible()) && !(await nav.isVisible())) {
    await toggle.click();
  }
  await expect(nav).toBeVisible();

  await expect(page.getByTestId("operator-nav-overview")).toHaveCount(0);

  for (const group of ["Investigate", "Audit readiness", "Results & exports"]) {
    await expectReachable(
      nav.locator(".tl-shell-nav__label", { hasText: group }),
    );
  }

  for (const destination of destinations) {
    const link = page.getByTestId(destination.testId);
    await expectReachable(link);
    await expect(link).toHaveAttribute("href", destination.path);
  }
}

async function expectPath(page: Page, path: string) {
  await expect.poll(() => new URL(page.url()).pathname).toBe(path);
}

test.describe("operator Timeline landing mobile UAT", () => {
  test.beforeEach(async ({ page }) => {
    await login(page);
  });

  test("Timeline retains saved searches and direct lookup from the landing page", async ({
    page,
  }) => {
    const savedSearches = [
      { name: `Recent deletes ${randomUUID()}`, query: "table=ticket_replies" },
      {
        name: `Closed this week ${randomUUID()}`,
        query: "correlation_id=walk-acme-4521-close",
      },
    ];

    for (const savedSearch of savedSearches) {
      await page.goto(`/audit/timeline?${savedSearch.query}`);
      await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
      await expectLiveViewConnected(page);
      await page.getByRole("button", { name: "Search tools", exact: true }).click();
      const tools = page.getByRole("dialog", { name: "Search tools" });
      await expect(tools).toBeVisible();
      await tools
        .locator("#save-view-form")
        .getByLabel("Saved search name")
        .fill(savedSearch.name);
      await tools.getByRole("button", { name: "Save search", exact: true }).click();
      await expect(
        tools.getByRole("button", {
          name: `Apply saved search ${savedSearch.name}`,
          exact: true,
        }),
      ).toBeVisible();
    }

    await page.goto("/audit");
    await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
    await expectPath(page, "/audit/timeline");
    await expectLiveViewConnected(page);
    await expect(page.getByTestId("operator-nav-timeline")).toHaveAttribute("aria-current", "page");

    const main = page.locator("#tl-main");
    const lookup = main.locator(".tl-timeline-record-lookup");
    await lookup.locator("summary").click();
    await expect(lookup.getByLabel("Table")).toBeVisible();
    await expect(lookup.getByLabel("Record id")).toBeVisible();
    await expect(lookup.getByRole("button", { name: "Open record history" })).toBeVisible();
    await lookup.locator("summary").click();

    await main.getByRole("button", { name: "Search tools", exact: true }).click();
    const tools = page.getByRole("dialog", { name: "Search tools" });
    for (const { name } of savedSearches) {
      await expect(tools.getByRole("button", { name: `Apply saved search ${name}`, exact: true })).toBeVisible();
    }
    await tools.getByRole("button", { name: "Close", exact: true }).click();

    await expectMobileLayoutViewport(page);
    await expectNoHorizontalOverflow(page);
  });

  test("header destinations stay reachable from representative screens", async ({
    page,
  }) => {
    for (const screen of representativeScreens) {
      await page.goto(screen);
      await expectPath(page, screen);
      await expectLiveViewConnected(page);
      await expectMobileLayoutViewport(page);
      await expectHeaderDestinationsReachable(page);
      await expectNoHorizontalOverflow(page);
    }
  });

  test("Timeline navigation activates every enabled destination", async ({
    page,
  }) => {
    for (const destination of destinations) {
      await page.goto("/audit");
      await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
      await expectPath(page, "/audit/timeline");
      await expectLiveViewConnected(page);

      const shell = page.getByTestId("operator-nav-shell");
      await shell.locator(".tl-shell-nav__toggle").click();
      const link = page.getByTestId(destination.testId);
      await expectReachable(link);
      await link.click();

      await expectPath(page, destination.path);
      await expectMobileLayoutViewport(page);
      await expectNoHorizontalOverflow(page);
    }
  });
});
