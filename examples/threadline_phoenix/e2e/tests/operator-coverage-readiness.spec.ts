import { expect, Locator, Page, test } from "@playwright/test";
import { execFileSync } from "node:child_process";
import { randomUUID } from "node:crypto";
import { installControlledClipboard } from "../support/operator-browser-evidence.js";

const password = process.env.DEMO_SEED_PASSWORD ?? "password123456";
const adminEmail = "admin@example.com";

const viewports = [
  { name: "phone-320", width: 320, height: 812, isMobile: true },
  { name: "phone-375", width: 375, height: 812, isMobile: true },
  { name: "tablet", width: 768, height: 900, isMobile: false },
  { name: "desktop-1024", width: 1024, height: 900, isMobile: false },
  { name: "desktop-1440", width: 1440, height: 900, isMobile: false },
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

async function expectBoxWithinViewport(
  locator: Locator,
  viewportWidth: number,
) {
  const edgeTolerance = 4;
  await expect(locator).toBeVisible();
  const rect = await locator.boundingBox();
  expect(rect).not.toBeNull();
  expect(rect!.x).toBeGreaterThanOrEqual(-edgeTolerance);
  expect(rect!.x + rect!.width).toBeLessThanOrEqual(
    viewportWidth + edgeTolerance,
  );
}

async function expectKeyboardFocus(locator: Locator, page: Page, maxTabs = 30) {
  await expect(locator).toBeVisible();

  for (let step = 0; step < maxTabs; step += 1) {
    await page.keyboard.press("Tab");

    try {
      await expect(locator).toBeFocused({ timeout: 100 });
      break;
    } catch {
      if (step === maxTabs - 1) {
        await expect(locator).toBeFocused();
      }
    }
  }

  const focusStyle = await locator.evaluate((element) => {
    const style = window.getComputedStyle(element);

    return {
      boxShadow: style.boxShadow,
      outlineStyle: style.outlineStyle,
      outlineWidth: style.outlineWidth,
    };
  });

  const hasFocusRing =
    focusStyle.boxShadow !== "none" ||
    (focusStyle.outlineStyle !== "none" &&
      focusStyle.outlineWidth !== "0px");

  expect(hasFocusRing).toBe(true);
}

async function connected(page: Page) {
  await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
}

async function openCoverage(page: Page) {
  await login(page);
  await page.goto("/audit/coverage");
  await connected(page);
  await expect(
    page.getByRole("heading", { name: "Audit coverage" }),
  ).toBeVisible();
  await expect(
    page.getByRole("region", { name: "Selected schema readiness" }),
  ).toBeVisible();
}

// The command is itself the copy control, so it has to hold the whole text and
// stay on screen. The button's label replaces its contents for assistive
// technology, so the text is also its description.
async function expectCopyControlHoldsCommand(copy: Locator, viewportWidth: number) {
  await expect(copy).toBeVisible();
  const command = copy.locator(".tl-remediation__command");
  await expect(command).toBeVisible();
  expect(await copy.getAttribute("data-tl-copy")).toBe(await command.textContent());
  await expect(copy).toHaveAccessibleDescription((await command.textContent())!);
  await expectBoxWithinViewport(command, viewportWidth);
}

for (const viewport of viewports) {
  test.describe(`Coverage readiness viewport: ${viewport.name}`, () => {
    test.use({
      viewport: { width: viewport.width, height: viewport.height },
      isMobile: viewport.isMobile,
    });

    test("keeps the selected-schema verdict, picker, row actions, and table readable", async ({
      page,
    }) => {
      await openCoverage(page);

      const verdict = page.getByRole("region", {
        name: "Selected schema readiness",
      });
      const schemaSelect = page.locator("#coverage-schema");
      const table = page.getByRole("table", { name: "Coverage for schema public" });
      const firstUncovered = page.locator(".tl-table__row--uncovered").first();
      const firstCoveredLink = page
        .locator(".tl-table__row--covered")
        .getByRole("link", { name: "View activity" })
        .first();

      // 197-02 (commit 842bd737) intentionally dropped the verdict's
      // self-labeling "selected schema: … · Checked …" meta line — the
      // section is already marked by its aria-label, and the verdict
      // heading itself still names the schema (coverage_live.ex
      // verdict_heading/2). openCoverage() navigates to /audit/coverage with
      // no `schema` param, so the schema defaults to "public"
      // (coverage_live.ex:49) — assert that, not the retired copy.
      await expect(verdict).toContainText("public");
      await expect(schemaSelect).toBeVisible();
      await expect(schemaSelect).toHaveAttribute("name", "schema");
      const optionValues = await schemaSelect.evaluate(
        (select: HTMLSelectElement) =>
          Array.from(select.options).map((option) => option.value),
      );
      expect(optionValues).toContain("public");
      await expect(
        page.getByRole("button", { name: "Check again", exact: true }),
      ).toBeVisible();
      await expect(table).toBeVisible();
      await expect(firstUncovered.getByText("Add capture")).toBeVisible();
      await expect(firstCoveredLink).toBeVisible();

      const uncoveredTable = (
        await firstUncovered.locator('td[data-label="TABLE"] code').textContent()
      )?.trim();
      expect(uncoveredTable).toBeTruthy();
      await firstUncovered.locator(".tl-row-action__summary").click();
      const command = firstUncovered.locator(".tl-remediation__command");
      await expect(command).toHaveText(
        `mix threadline.gen.triggers --tables public.${uncoveredTable}`,
      );
      await expect(
        firstUncovered.getByRole("button", {
          name: `Copy command for public.${uncoveredTable}`,
          exact: true,
        }),
      ).toHaveAttribute(
        "data-tl-copy",
        `mix threadline.gen.triggers --tables public.${uncoveredTable}`,
      );
      await expect(firstUncovered).toContainText(
        "Apply the migration, then select Check again.",
      );

      await expectBoxWithinViewport(verdict, viewport.width);
      await expectBoxWithinViewport(schemaSelect, viewport.width);
      await expectBoxWithinViewport(table, viewport.width);
      await expectNoHorizontalOverflow(page);
    });
  });
}

test.describe("Coverage readiness keyboard and row-action proof", () => {
  test.use({ viewport: { width: 375, height: 812 }, isMobile: true });

  test("keeps focus visible and command/copy controls separated", async ({
    page,
  }) => {
    await openCoverage(page);

    const schemaSelect = page.locator("#coverage-schema");
    const checkAgain = page.getByRole("button", { name: "Check again", exact: true });
    const firstAction = page.locator(".tl-row-action").first();
    const summary = firstAction.locator(".tl-row-action__summary");

    await expectKeyboardFocus(schemaSelect, page);
    await expectKeyboardFocus(checkAgain, page);
    await expectKeyboardFocus(summary, page);

    await summary.press("Enter");
    await expect(firstAction).toHaveAttribute("open", "");

    const copy = firstAction.getByRole("button", { name: /^Copy command for / });
    await expectCopyControlHoldsCommand(copy, 375);
    await expectKeyboardFocus(copy, page);

    const firstCoveredLink = page
      .locator(".tl-table__row--covered")
      .getByRole("link", { name: "View activity" })
      .first();
    await firstCoveredLink.scrollIntoViewIfNeeded();
    await expectKeyboardFocus(firstCoveredLink, page, 80);
    await expectNoHorizontalOverflow(page);
  });
});

test.describe("Coverage readiness link behavior", () => {
  test("keeps public covered-row Timeline links scoped by schema and table", async ({
    page,
  }) => {
    await openCoverage(page);

    const row = page.locator(".tl-table__row--covered").first();
    const table = (await row.locator('td[data-label="TABLE"] code').textContent())?.trim();
    const link = row.getByRole("link", { name: "View activity" });
    await expect(link).toBeVisible();

    const href = await link.getAttribute("href");
    expect(href).not.toBeNull();
    const url = new URL(href!, page.url());
    expect(url.pathname).toBe("/audit/timeline");
    expect(Object.fromEntries(url.searchParams)).toEqual({ table_schema: "public", table });
  });
});


async function withPhase251CoverageFixture(page: Page, run: (fixture: { selected: string; empty: string; sql: (statement: string) => string }) => Promise<void>) {
  const partition = process.env.MIX_TEST_PARTITION ?? "";
  expect(partition).toMatch(/^(?:\d+|p251pair)?$/);
  expect(process.env.THREADLINE_E2E).toBe("1");
  if (partition === "p251pair") {
    expect(new URL(page.url()).origin).toBe("http://127.0.0.1:60152");
    expect(process.env.DB_HOST).toBe("127.0.0.1");
    expect(process.env.DB_PORT).toBe("60025");
  }
  const suffix = randomUUID().replaceAll("-", "").slice(0, 12);
  const selected = `phase251_cov_${suffix}`;
  const empty = `phase251_empty_${suffix}`;
  const sql = (statement: string) => execFileSync("psql", ["-X", "-h", process.env.DB_HOST ?? "localhost", "-p", process.env.DB_PORT ?? "5432", "-U", "postgres", "-d", `threadline_phoenix_test${partition}`, "-v", "ON_ERROR_STOP=1", "--single-transaction", "-At", "-c", statement], { env: { ...process.env, PGPASSWORD: process.env.PGPASSWORD ?? "postgres" }, encoding: "utf8" });
  sql(`CREATE SCHEMA ${selected}; CREATE TABLE ${selected}.invoices (id integer PRIMARY KEY); CREATE TABLE ${selected}.schema_migrations (version bigint PRIMARY KEY); CREATE SCHEMA ${empty}`);
  try { await run({ selected, empty, sql }); }
  finally { sql(`DROP SCHEMA ${selected} CASCADE; DROP SCHEMA ${empty} CASCADE`); }
}


test("Phase251 Coverage selected snapshot", async ({ page }) => {
  await page.setViewportSize({ width: 375, height: 900 });
  await installControlledClipboard(page);
  await login(page);
  await withPhase251CoverageFixture(page, async ({ selected, empty, sql }) => {
    await page.goto(`/audit/coverage?schema=${selected}`);
    await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
    const status = page.getByTestId("coverage-status");
    await expect(status).toContainText(`${selected}: Not ready (1 table)`);
    await expect(status).toHaveAttribute("href", `/audit/coverage?schema=${selected}`);
    await expect(page.locator("tr.tl-table__row--uncovered")).toContainText("Not covered");
    await expect(page.locator("tr.tl-table__row--expected")).toContainText("Expected gap");
    const longTable = "payments_with_a_long_external_reference_for_operations";
    sql(`CREATE TABLE ${selected}.${longTable} (id integer PRIMARY KEY)`);
    await page.getByRole("button", { name: "Check again", exact: true }).click();
    await expect(status).toContainText(`${selected}: Not ready (2 tables)`);
    expect(await page.locator("tr.tl-table__row--uncovered td[data-label=TABLE]").allTextContents()).toEqual(["invoices", longTable]);
    const longRow = page.locator("tr.tl-table__row--uncovered").filter({ hasText: longTable });
    const disclosure = longRow.locator("summary");
    await disclosure.focus();
    await expect(disclosure).toBeFocused();
    await page.keyboard.press("Enter");
    const copy = longRow.getByRole("button", { name: `Copy command for ${selected}.${longTable}`, exact: true });
    await expect(copy).toBeVisible();
    await page.keyboard.press("Tab");
    await expect(copy).toBeFocused();
    await page.keyboard.press("Enter");
    await expect.poll(() => page.evaluate(() => (window as any).__phase251CopyCounter.lastValue)).toBe(`mix threadline.gen.triggers --tables ${selected}.${longTable}`);
    expect(await page.evaluate(() => (window as any).__phase251CopyCounter.count)).toBe(1);
    await expectNoHorizontalOverflow(page);
    await page.reload();
    await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
    await expect(status).toContainText(`${selected}: Not ready (2 tables)`);
    await expect(page.locator('#coverage-schema option[value="public"]')).toHaveCount(1);
    await page.locator("#coverage-schema").selectOption("public");
    await page.getByRole("button", { name: "Apply schema", exact: true }).click();
    await expect.poll(() => new URL(page.url()).searchParams.get("schema")).toBe("public");
    await expect(status).toContainText("public:");
    await page.goto(`/audit/coverage?schema=${empty}`);
    await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
    await expect(status).toContainText(`${empty}: No tables found`);
    await expect(page.getByRole("heading", { name: "No tables found", exact: true })).toBeVisible();
    await expect(page.getByText(`Schema ${empty} has no tables to check. Choose another schema.`, { exact: true })).toBeVisible();
    await expect(page.getByTestId("coverage-table")).toHaveCount(0);
    await expect(page.locator(".tl-coverage-verdict__status")).toHaveCount(0);
    await expect(status).not.toContainText("Ready");
    await expectNoHorizontalOverflow(page);
    expect(await page.evaluate(() => (window as any).__phase251CopyCounter.count)).toBe(0);
  });
});

// A disabled Threadline trigger is present but records nothing. The row, the
// counts, the badge and the header must all say so.
test("a disabled capture trigger reads Needs a fix on the page and the header", async ({ page }) => {
  await login(page);
  await withPhase251CoverageFixture(page, async ({ selected, sql }) => {
    // It calls Threadline's own capture function: a trigger that calls another
    // one is fixed by hand, with nothing to copy. It passes no key columns, as
    // releases before 0.11 did, so capture has to be generated again.
    sql(`CREATE TRIGGER threadline_audit_invoices AFTER INSERT ON ${selected}.invoices FOR EACH ROW EXECUTE FUNCTION threadline.threadline_capture_changes(); ALTER TABLE ${selected}.invoices DISABLE TRIGGER threadline_audit_invoices`);
    await page.goto(`/audit/coverage?schema=${selected}`);
    await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);

    const row = page.locator("tr.tl-table__row--needs-fix");
    await expect(row).toContainText("invoices");
    await expect(row).toContainText("Needs a fix");
    await expect(row).toContainText("Capture is switched off, so changes aren't recorded.");
    // The switched-off trigger has an older name, so the fix generates capture
    // and removes the old trigger in that same migration.
    await expect(row.getByRole("button", { name: `Copy command for ${selected}.invoices`, exact: true })).toBeVisible();
    await expect(row.getByRole("button", { name: `Copy migration code for ${selected}.invoices`, exact: true })).toHaveAccessibleDescription(/^execute [\s\S]*DROP TRIGGER IF EXISTS "threadline_audit_invoices"/);
    await expect(row.getByText("Add capture")).toHaveCount(0);
    await expect(row, "a row that needs a fix carries the same danger stripe as Not covered").not.toHaveCSS("box-shadow", "none");
    await expect(page.locator(".tl-coverage-verdict__status")).toHaveText("Not ready");
    await expect(page.locator(".tl-coverage-verdict__count dt")).toHaveText(["Covered", "Needs a fix", "Not covered", "Expected gaps"]);
    await expect(page.locator(".tl-coverage-verdict__count dd")).toHaveText(["0", "1", "0", "1"]);
    await expect(page.locator(".tl-coverage-verdict__next-step")).toHaveText("Apply each fix outside Threadline, then select Check again.");
    await expect(page.getByTestId("coverage-status")).toContainText(`${selected}: Not ready (1 table)`);
  });
});

test("the copied SQL turns capture back on, and Check again shows Ready", async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await installControlledClipboard(page);
  await login(page);
  await withPhase251CoverageFixture(page, async ({ selected, sql }) => {
    sql(`CREATE TRIGGER threadline_audit_invoices AFTER INSERT OR UPDATE OR DELETE ON ${selected}.invoices FOR EACH ROW EXECUTE FUNCTION threadline.threadline_capture_changes('id'); ALTER TABLE ${selected}.invoices DISABLE TRIGGER threadline_audit_invoices`);
    await page.goto(`/audit/coverage?schema=${selected}`);
    await connected(page);

    const row = page.locator("tr.tl-table__row--needs-fix");
    await expect(row).toContainText("Capture is switched off");
    await expectNoHorizontalOverflow(page);
    const enable = row.getByRole("button", { name: `Copy SQL for ${selected}.invoices`, exact: true });
    await expect(enable).toHaveAccessibleDescription(/ENABLE TRIGGER/);
    await enable.click();
    await expect.poll(() => page.evaluate(() => (window as any).__phase251CopyCounter.lastValue)).toContain("ENABLE TRIGGER");
    const copied: string = await page.evaluate(() => (window as any).__phase251CopyCounter.lastValue);

    // Run exactly what was copied, as an operator would.
    sql(copied);
    await page.getByRole("button", { name: "Check again", exact: true }).click();

    await expect(page.getByTestId("coverage-announcement")).toHaveText(`${selected}: Ready`);
    await expect(row).toHaveCount(0);
    const covered = page.locator("tr.tl-table__row--covered").filter({ hasText: "invoices" });
    await expect(covered).toContainText("Covered");
    await expect(covered.getByRole("link", { name: "View activity" })).toBeVisible();
    await expect(page.getByTestId("coverage-status")).toContainText(`${selected}: Ready`);
    await expect(page.locator(".tl-coverage-verdict__status")).toHaveText("Ready");
    await expectNoHorizontalOverflow(page);
  });
});

// The open state is the server's, so neither a manual check nor the 30 s poll
// may close a fix someone is reading.
test("a fix opened by keyboard stays open through Check again and a poll", async ({ page }) => {
  test.setTimeout(180_000);
  await login(page);
  await withPhase251CoverageFixture(page, async ({ selected, sql }) => {
    await page.goto(`/audit/coverage?schema=${selected}`);
    await connected(page);

    const row = page.locator("tr.tl-table__row--uncovered").filter({ hasText: "invoices" });
    const disclosure = row.locator("details");
    await row.locator("summary").focus();
    await page.keyboard.press("Enter");
    await expect(disclosure).toHaveAttribute("open", "");
    const copy = row.getByRole("button", { name: `Copy command for ${selected}.invoices`, exact: true });
    await expectKeyboardFocus(copy, page, 1);

    await page.getByRole("button", { name: "Check again", exact: true }).click();
    await expect(page.getByTestId("coverage-announcement")).toHaveText(`${selected}: Not ready (1 table)`);
    await expect(disclosure).toHaveAttribute("open", "");

    // A new table sorts above the open row. Only the poll can bring it in.
    sql(`CREATE TABLE ${selected}.accounts (id integer PRIMARY KEY)`);
    const added = page.locator("tr.tl-table__row--uncovered").filter({ hasText: "accounts" });
    await expect(added).toBeVisible({ timeout: 60_000 });
    await expect(disclosure).toHaveAttribute("open", "");
    await expect(copy).toBeVisible();
    await expect(added.locator("details")).not.toHaveAttribute("open", "");
  });
});

// PostgreSQL allows 63-byte schema names. On a phone the header may shorten the
// name, never the result.
test("a long schema name keeps the header result visible at 390px", async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await login(page);
  await withPhase251CoverageFixture(page, async ({ selected, sql }) => {
    const longSchema = `${selected}_${"archive_".repeat(6)}`.slice(0, 63);
    sql(`CREATE SCHEMA ${longSchema}; CREATE TABLE ${longSchema}.invoices (id integer PRIMARY KEY)`);
    try {
      await page.goto(`/audit/coverage?schema=${longSchema}`);
      await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
      const chip = page.getByTestId("coverage-status");
      const result = chip.locator(".tl-topbar__coverage-result");
      await expect(result).toHaveText(": Not ready (1 table)");
      const widths = await chip.evaluate((element) => {
        const measure = (selector: string) => {
          const node = element.querySelector<HTMLElement>(selector)!;
          return { client: node.clientWidth, scroll: node.scrollWidth, right: node.getBoundingClientRect().right };
        };
        return { chipRight: element.getBoundingClientRect().right, schema: measure(".tl-topbar__coverage-schema"), result: measure(".tl-topbar__coverage-result") };
      });
      expect(widths.schema.scroll, "the schema name is what gets shortened").toBeGreaterThan(widths.schema.client);
      expect(widths.result.scroll, "the result is not shortened").toBeLessThanOrEqual(widths.result.client);
      expect(widths.result.right, "the result stays inside the chip").toBeLessThanOrEqual(widths.chipRight + 1);
      await expectBoxWithinViewport(result, 390);
      await expectNoHorizontalOverflow(page);
    } finally {
      sql(`DROP SCHEMA ${longSchema} CASCADE`);
    }
  });
});
