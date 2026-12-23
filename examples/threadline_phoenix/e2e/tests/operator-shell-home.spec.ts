import { installControlledClipboard } from "../support/operator-browser-evidence.js";
import { expect, Locator, Page, test } from "@playwright/test";

const password = process.env.DEMO_SEED_PASSWORD ?? "password123456";
const adminEmail = "admin@example.com";
const expectedTheme =
  process.env.THREADLINE_E2E_THEME === "system" ? "system" : "dark";
const shellWidths = [320, 375, 768, 1024, 1280, 1440];

const destinations = [
  { label: "Timeline", testId: "operator-nav-timeline", path: "/audit/timeline" },
  { label: "Coverage", testId: "operator-nav-coverage", path: "/audit/coverage" },
  { label: "Results", testId: "operator-nav-evidence", path: "/audit/evidence" },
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

const adjacentRoutes = [
  {
    path: "/audit/timeline",
    currentTestId: "operator-nav-timeline",
    heading: "Timeline",
  },
  {
    path: "/audit/coverage",
    currentTestId: "operator-nav-coverage",
    heading: "Audit coverage",
  },
  {
    path: "/audit/evidence",
    currentTestId: "operator-nav-evidence",
    heading: "Results",
  },
  {
    path: "/audit/policy/redaction",
    currentTestId: "operator-nav-policy",
    heading: "Redaction policy",
  },
  {
    path: "/audit/policy/retention",
    currentTestId: "operator-nav-retention",
    heading: "Audit cleanup",
  },
  {
    path: "/audit/exports",
    currentTestId: "operator-nav-exports",
    heading: "Exports",
  },
];

async function login(page: Page) {
  if (process.env.THREADLINE_PHASE253_CONTROLLED_CLIPBOARD === "1") await installControlledClipboard(page);
  await page.goto("/users/log_in", { waitUntil: "domcontentloaded" });
  const form = page.locator("#login_form");
  await form.getByLabel("Email").fill(adminEmail);
  await form.getByLabel("Password").fill(password);
  await form.getByRole("button", { name: /log in/i }).click();
  await expect(page).toHaveURL("/", { timeout: 30_000 });
}

async function expectLiveViewConnected(page: Page) {
  const liveRoot = page.locator("[data-phx-main]").first();
  if ((await liveRoot.count()) > 0) {
    await expect(liveRoot).toHaveClass(/phx-connected/);
  }
}

async function expectNoHorizontalOverflow(page: Page) {
  const overflow = await page.evaluate(() => {
    const root = document.documentElement;
    return root.scrollWidth - root.clientWidth;
  });

  expect(overflow).toBeLessThanOrEqual(1);
}

async function expectFocusCue(locator: Locator, page: Page) {
  await locator.scrollIntoViewIfNeeded();
  await locator.focus();
  await expect(locator).toBeFocused();

  const focus = await locator.evaluate((element) => {
    const rect = element.getBoundingClientRect();
    const x = rect.left + Math.min(rect.width / 2, Math.max(1, rect.width - 1));
    const y = rect.top + Math.min(rect.height / 2, Math.max(1, rect.height - 1));
    const hit = document.elementFromPoint(x, y);
    const style = window.getComputedStyle(element);

    return {
      boxShadow: style.boxShadow,
      outlineStyle: style.outlineStyle,
      outlineWidth: style.outlineWidth,
      visible:
        rect.width > 0 &&
        rect.height > 0 &&
        rect.top >= 0 &&
        rect.left >= 0 &&
        rect.bottom <= window.innerHeight + 1 &&
        rect.right <= window.innerWidth + 1 &&
        !!hit &&
        (hit === element || element.contains(hit)),
    };
  });

  const hasFocusRing =
    focus.boxShadow !== "none" ||
    (focus.outlineStyle !== "none" && focus.outlineWidth !== "0px");

  expect(hasFocusRing).toBe(true);
  expect(focus.visible).toBe(true);
  await expectNoHorizontalOverflow(page);
}

async function expectMobileDisclosureNav(page: Page) {
  const shell = page.getByTestId("operator-nav-shell");
  await expect(shell).toBeVisible();
  await expect(shell).toHaveAttribute("aria-label", "Audit navigation");

  const disclosure = shell.locator(".tl-shell-nav__disclosure");
  const toggle = shell.locator(".tl-shell-nav__toggle");
  const panel = shell.locator(".tl-shell-nav__panel");

  await expect(toggle).toBeVisible();
  await expect(toggle).toHaveText("Audit navigation");
  await expect(panel).toBeHidden();

  await expectFocusCue(toggle, page);
  await page.keyboard.press("Enter");
  await expect(disclosure).toHaveAttribute("open", "");
  await expect(panel).toBeVisible();

  for (const destination of destinations) {
    const link = shell.getByTestId(destination.testId);
    await expect(link).toBeVisible();
    await expect(link).toHaveAttribute("href", destination.path);
  }

  for (const theme of ["System", "Light", "Dark"]) {
    await expect(shell.getByRole("button", { name: theme, exact: true })).toBeVisible();
  }
  await expect(shell.getByRole("button", { name: "Apply theme" })).toHaveCount(0);

  // Pointer activation should reopen the same native disclosure after keyboard activation.
  await toggle.click();
  await expect(panel).toBeHidden();
  await toggle.click();
  await expect(panel).toBeVisible();
  await expectFocusCue(shell.getByTestId("operator-nav-timeline"), page);
  await expectNoHorizontalOverflow(page);
}

async function expectDesktopRailNav(page: Page, heading = "Timeline") {
  const shell = page.getByTestId("operator-nav-shell");
  const panel = shell.locator(".tl-shell-nav__panel");
  const toggle = shell.locator(".tl-shell-nav__toggle");

  await expect(shell).toBeVisible();
  await expect(toggle).toBeHidden();
  await expect(panel).toBeVisible();

  const shellBox = await shell.boundingBox();
  expect(shellBox).not.toBeNull();
  expect(shellBox!.width).toBeGreaterThanOrEqual(194);
  expect(shellBox!.width).toBeLessThanOrEqual(234);

  for (const destination of destinations) {
    const link = panel.getByTestId(destination.testId);
    await expect(link).toBeVisible();
    await expect(link).toHaveAttribute("href", destination.path);
  }

  const mainBox = await page.locator("#tl-main").boundingBox();
  expect(mainBox).not.toBeNull();
  expect(mainBox!.width).toBeGreaterThan(shellBox!.width);
  await expect(
    page.locator("#tl-main").getByRole("heading", {
      name: heading,
      level: 1,
      exact: true,
    }),
  ).toBeVisible();
  await expectNoHorizontalOverflow(page);
}

async function expectTimelineTaskHierarchy(page: Page) {
  const main = page.locator("#tl-main");
  await expect(main.getByRole("heading", { name: "Timeline" })).toBeVisible();
  const timelineFilters = main.locator("#timeline-filters");
  for (const label of ["Table", "Actor kind", "Actor ID", "From (UTC)", "To (UTC)"]) {
    await expect(timelineFilters.getByLabel(label, { exact: true })).toBeVisible();
  }
  expect(await timelineFilters.locator(".tl-filter-grid--primary :is(input[name], select[name])").evaluateAll((controls) =>
    controls.map((control) => control.getAttribute("name")),
  )).toEqual(["filter[table]", "filter[actor_kind]", "filter[actor_id]", "filter[from]", "filter[to]"]);
  await expect(timelineFilters.getByRole("button", { name: "Apply", exact: true })).toBeVisible();
  const more = timelineFilters.locator(".tl-timeline-more-filters");
  const requestId = more.getByLabel("Request or job ID", { exact: true });
  await expect(requestId).toBeHidden();
  await more.locator("summary").click();
  await expect(requestId).toBeVisible();
  await expect(more.getByLabel("Schema", { exact: true })).toBeVisible();
  await more.locator("summary").click();
  await expect(requestId).toBeHidden();

  const lookup = main.locator(".tl-timeline-record-lookup");
  await expect(lookup.locator("summary")).toBeVisible();
  await expect(lookup.locator("form")).toBeHidden();

  await expect(page.getByTestId("operator-nav-overview")).toHaveCount(0);
  await expect(page.getByRole("link", { name: "Threadline Admin home" })).toHaveAttribute("href", "/audit/timeline");
}

async function expectActiveNavNonColorCue(page: Page, currentTestId: string) {
  const shell = page.getByTestId("operator-nav-shell");
  const currentLinks = shell.locator('[aria-current="page"]');
  await expect(currentLinks).toHaveCount(1);

  const current = shell.getByTestId(currentTestId);
  await expect(current).toHaveAttribute("aria-current", "page");
  await expect(current).toBeVisible();

  const style = await current.evaluate((element) => {
    const computed = window.getComputedStyle(element);
    const borderColors = [
      computed.borderTopColor,
      computed.borderRightColor,
      computed.borderBottomColor,
      computed.borderLeftColor,
    ];

    return {
      boxShadow: computed.boxShadow,
      borderColors,
      borderWidths: [
        computed.borderTopWidth,
        computed.borderRightWidth,
        computed.borderBottomWidth,
        computed.borderLeftWidth,
      ],
      fontWeight: computed.fontWeight,
    };
  });

  const hasBoxShadow = style.boxShadow !== "none";
  const hasVisibleBorder = style.borderColors.some(
    (color, index) =>
      style.borderWidths[index] !== "0px" &&
      color !== "transparent" &&
      color !== "rgba(0, 0, 0, 0)",
  );

  expect(hasBoxShadow || hasVisibleBorder).toBe(true);
  expect(Number.parseInt(style.fontWeight, 10)).toBeGreaterThanOrEqual(600);
}

async function expectThemePickerSelected(page: Page, theme: "dark" | "system") {
  const root = page.locator(".threadline-ui").first();
  await expect(root).toHaveAttribute("data-tl-theme", theme);

  const shell = page.getByTestId("operator-nav-shell");
  const selectedOption = shell.locator(`button[name="theme"][value="${theme}"]`);
  await expect(selectedOption).toHaveAttribute("aria-pressed", "true");
  await expect(selectedOption.locator(".tl-theme-picker__selected")).toContainText("✓");
  const style = await selectedOption.evaluate((element) => {
    const computed = window.getComputedStyle(element);
    return {
      boxShadow: computed.boxShadow,
      borderColor: computed.borderTopColor,
      fontWeight: computed.fontWeight,
    };
  });

  expect(style.boxShadow !== "none" || style.borderColor !== "rgba(0, 0, 0, 0)").toBe(true);
  expect(Number.parseInt(style.fontWeight, 10)).toBeGreaterThanOrEqual(500);
}

async function expectRecordLookupValidation(page: Page) {
  const lookup = page.locator(".tl-timeline-record-lookup");
  await lookup.locator("summary").click();
  await lookup.getByRole("button", { name: "Open record history" }).click();
  await expectPath(page, "/audit/timeline");
  await expect(lookup.getByRole("alert")).toHaveText("Choose a table to open record history.");
}

async function expectPath(page: Page, path: string) {
  await expect.poll(() => new URL(page.url()).pathname).toBe(path);
}

test.describe("Phase 183 shell and Timeline browser perception", () => {
  test.beforeEach(async ({ page }) => {
    await login(page);
  });

  for (const width of shellWidths) {
    test(`keeps shell navigation perceivable at ${width}px`, async ({ page }) => {
      await page.setViewportSize({ width, height: 900 });
      await page.goto("/audit");
      await expectLiveViewConnected(page);

      if (width < 768) {
        await expectMobileDisclosureNav(page);
      } else {
        await expectDesktopRailNav(page);
      }

      await expectActiveNavNonColorCue(page, "operator-nav-timeline");
      await expectThemePickerSelected(page, expectedTheme);
    });
  }

  test("keeps Timeline task hierarchy, theme, active state, and record lookup validation explicit", async ({
    page,
  }) => {
    await page.setViewportSize({ width: 1280, height: 900 });
    await page.goto("/audit");
    await expectLiveViewConnected(page);
    await expectTimelineTaskHierarchy(page);
    await expectActiveNavNonColorCue(page, "operator-nav-timeline");
    await expectThemePickerSelected(page, expectedTheme);
    await expectRecordLookupValidation(page);
    await expectNoHorizontalOverflow(page);
  });

  test("redirects the mount to Timeline with its requested filters", async ({ page }) => {
    await page.goto("/audit?table=ticket_replies");
    await expectPath(page, "/audit/timeline");
    await expect(page.locator("#filter-table")).toHaveValue("ticket_replies");
  });

  test("keeps adjacent routes constrained to shell invariants", async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 900 });

    for (const route of adjacentRoutes) {
      await test.step(route.path, async () => {
        await page.goto(route.path);
        await expectPath(page, route.path);
        await expectLiveViewConnected(page);
        await expectDesktopRailNav(page, route.heading);
        await expectActiveNavNonColorCue(page, route.currentTestId);
        await expectThemePickerSelected(page, expectedTheme);
        await expectFocusCue(page.getByTestId(route.currentTestId), page);
        await expectNoHorizontalOverflow(page);
      });
    }
  });
});

test.describe("time display preference", () => {
  test.use({ timezoneId: "America/New_York" });

  test("Local renders browser-zone times and UTC restores the recorded time", async ({ page }) => {
    await login(page);
    await page.goto("/audit/evidence");
    await expectLiveViewConnected(page);

    const recorded = page.locator("#tl-main time[datetime]").first();
    await expect(recorded).toContainText("UTC");

    const iso = await recorded.getAttribute("datetime");
    const expectedLocal = new Intl.DateTimeFormat("en-US", {
      dateStyle: "medium",
      timeStyle: "short",
      timeZone: "America/New_York",
    }).format(new Date(iso!));

    const toggle = page.locator(".tl-shell-nav__toggle");
    if (await toggle.isVisible()) await toggle.click();
    await page.getByRole("button", { name: "Local", exact: true }).click();
    await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
    await expect(page.locator(".threadline-ui").first()).toHaveAttribute("data-tl-time", "local");
    await expect(page.locator("#tl-main time[datetime]").first()).toContainText(expectedLocal);
    await expect(page.locator("#tl-main time[datetime]").first()).not.toContainText("UTC");

    if (await toggle.isVisible()) await toggle.click();
    await page.getByRole("button", { name: "UTC", exact: true }).click();
    await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
    await expect(page.locator("#tl-main time[datetime]").first()).toContainText("UTC");
  });
});
