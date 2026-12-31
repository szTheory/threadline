import { expect, Page, test } from "@playwright/test";

const password = process.env.DEMO_SEED_PASSWORD ?? "password123456";
const adminEmail = "admin@example.com";

const responsiveCases = [
  { name: "320px", width: 320, height: 800 },
  { name: "375px", width: 375, height: 812 },
  { name: "768px", width: 768, height: 900 },
  { name: "1280px", width: 1280, height: 900 },
  { name: "short 320px", width: 320, height: 420 },
];

async function expectNoHorizontalOverflow(page: Page) {
  const overflow = await page.evaluate(() =>
    document.documentElement.scrollWidth - document.documentElement.clientWidth,
  );
  expect(overflow, "document must not gain horizontal scroll").toBeLessThanOrEqual(1);
}

async function expectInsideViewport(locator: ReturnType<Page["locator"]>, width: number) {
  await expect(locator).toBeVisible();
  const box = await locator.boundingBox();
  expect(box).not.toBeNull();
  expect(box!.x).toBeGreaterThanOrEqual(-1);
  expect(box!.x + box!.width).toBeLessThanOrEqual(width + 1);
}

async function login(page: Page) {
  await page.goto("/users/log_in", { waitUntil: "domcontentloaded" });
  const form = page.locator("#login_form");
  await form.getByLabel("Email").fill(adminEmail);
  await form.getByLabel("Password").fill(password);
  await form.getByRole("button", { name: /log in/i }).click();
  await expect(page).toHaveURL("/", { timeout: 30_000 });
}

test("opens an authorized transaction with separate action and row evidence", async ({ page }) => {
  await login(page);
  const suffix = `${Date.now()}-${Math.random().toString(16).slice(2)}`;
  const correlation = `tl239-transaction-${suffix}`;
  const slug = `transaction-proof-${suffix}`;
  const nextCorrelation = `tl239-next-transaction-${suffix}`;
  const nextSlug = `following-proof-${suffix}`;
  const longTitle = `Unicode café ${"complete-evidence-value-".repeat(4)}${suffix}`;
  const response = await page.request.post("/api/posts", {
    data: { post: { title: longTitle, slug } },
    headers: {
      "content-type": "application/json",
      "x-correlation-id": correlation,
      "x-request-id": `request-${suffix}`,
    },
  });
  expect(response.status()).toBe(201);

  const nextResponse = await page.request.post("/api/posts", {
    data: { post: { title: `Second transaction ${suffix}`, slug: nextSlug } },
    headers: {
      "content-type": "application/json",
      "x-correlation-id": nextCorrelation,
      "x-request-id": `next-request-${suffix}`,
    },
  });
  expect(nextResponse.status()).toBe(201);

  const fromTo = new URLSearchParams({
    from: "2020-01-01T00:00",
    to: "2099-01-01T00:00",
    table: "posts",
    correlation_id: correlation,
  });
  await page.goto(`/audit/timeline?${fromTo.toString()}`);
  await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
  const matchingRow = page.getByTestId("timeline-row");
  await expect(matchingRow).toHaveCount(1);
  await expect(matchingRow).toBeVisible();
  await matchingRow.getByTestId("transaction-link").click();

  await expect(page).toHaveURL(/\/audit\/transactions\/[^/]+$/);
  await expect(page.getByRole("heading", { name: "Transaction", exact: true })).toBeVisible();
  await expect(page.locator("[data-phx-main].phx-connected")).toBeVisible();
  await expect(page.getByText("Action actor", { exact: true })).toBeVisible();
  await expect(page.getByText("Request ID", { exact: true })).toBeVisible();
  await expect(page.getByRole("button", { name: "Copy request or job ID" })).toHaveAttribute(
    "data-tl-copy",
    correlation,
  );
  await expect(
    page.locator(`.tl-secondary-ref[data-tl-copy="request-${suffix}"]`),
  ).toBeVisible();

  const change = page.getByTestId("transaction-change-row").filter({ hasText: "posts" }).first();
  await expect(change).toBeVisible();
  await expect(change).toContainText("Inserted into");
  // An insert has no prior value, so the diff renders no "After" comparison label.
  await expect(change.getByText("After", { exact: true })).toHaveCount(0);
  await expect(change).toContainText("transaction-proof");

  // The disclosure <summary> is the keyboard control that reveals the full value.
  const fullTitle = change.locator("summary").filter({ hasText: "Show full title after value" });
  await fullTitle.focus();
  await page.keyboard.press("Enter");
  await expect(change.getByText(longTitle, { exact: true })).toBeVisible();
  const summary = page.getByRole("region", { name: "Transaction summary" });
  const timestamp = summary.getByRole("button", { name: /^Copy exact captured time/ });
  await page.context().grantPermissions(["clipboard-read", "clipboard-write"]);
  await timestamp.focus();
  const exactTime = await timestamp.locator("time").getAttribute("datetime");
  expect(exactTime).toMatch(/Z$/);
  await expect(summary.getByRole("tooltip")).toHaveText(exactTime!);
  await page.keyboard.press("Enter");
  await expect.poll(() => page.evaluate(() => navigator.clipboard.readText())).toBe(exactTime);

  const transactionId = new URL(page.url()).pathname.split("/").pop();
  await expect(
    summary.locator(`code[data-tl-copy="${transactionId}"]`),
  ).toHaveAttribute("data-tl-copy", transactionId!);

  const nextFilter = new URLSearchParams({
    from: "2020-01-01T00:00",
    to: "2099-01-01T00:00",
    table: "posts",
    correlation_id: nextCorrelation,
  });
  await page.goto(`/audit/timeline?${nextFilter.toString()}`);
  await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
  const nextRow = page.getByTestId("timeline-row");
  await expect(nextRow).toHaveCount(1);
  await expect(nextRow).toBeVisible();
  await nextRow.getByTestId("transaction-link").click();
  await expect(page).toHaveURL(/\/audit\/transactions\/[^/]+$/);
  await expect(page.getByRole("button", { name: "Copy request or job ID" })).toHaveAttribute(
    "data-tl-copy",
    nextCorrelation,
  );
  await expect(page.getByTestId("transaction-change-row")).toContainText(nextSlug);
  await expect(page.getByTestId("transaction-change-row")).not.toContainText(slug);
});

for (const viewport of responsiveCases) {
  test(`reflows the Timeline landing and complete transaction evidence at ${viewport.name}`, async ({ page }) => {
    await page.setViewportSize({ width: viewport.width, height: viewport.height });
    await login(page);

    const suffix = `${Date.now()}-${Math.random().toString(16).slice(2)}`;
    const correlation = `tl239-responsive-${suffix}`;
    const controlCorrelation = `tl239-boundary-control-${suffix}`;
    const slug = `responsive-proof-${suffix}`;
    const controlSlug = `responsive-control-${suffix}`;
    const longTitle = `café-🧵-${"界μ".repeat(70)}-${suffix}`;

    const created = await page.request.post("/api/posts", {
      data: { post: { title: longTitle, slug } },
      headers: {
        "content-type": "application/json",
        "x-correlation-id": correlation,
        "x-request-id": `request-${suffix}`,
      },
    });
    expect(created.status()).toBe(201);

    const control = await page.request.post("/api/posts", {
      data: { post: { title: `Control ${suffix}`, slug: controlSlug } },
      headers: {
        "content-type": "application/json",
        "x-correlation-id": controlCorrelation,
        "x-request-id": `control-request-${suffix}`,
      },
    });
    expect(control.status()).toBe(201);

    await page.goto("/audit");
    await expect(page.getByRole("heading", { name: "Timeline", exact: true })).toBeVisible();
    const timelineFilters = page.locator("#timeline-filters");
    const applyButton = timelineFilters.getByRole("button", { name: "Apply", exact: true });
    const recordLookup = page.locator(".tl-timeline-record-lookup");
    const recordLookupSummary = recordLookup.locator("summary");
    await expect(timelineFilters).toBeVisible();
    await expect(recordLookupSummary).toHaveText("Look up a record");
    await expect(recordLookup).toBeVisible();

    const paperAndInk = await page.locator(".threadline-ui").evaluate((shell) => {
      const styles = getComputedStyle(shell);
      return {
        paper: styles.getPropertyValue("--tl-color-paper").trim(),
        ink: styles.getPropertyValue("--tl-color-ink").trim(),
      };
    });
    expect(paperAndInk.paper).toMatch(/^#[0-9a-f]{6}$/i);
    expect(paperAndInk.ink).toMatch(/^#[0-9a-f]{6}$/i);
    const applyButtonStyle = await applyButton.evaluate((button) => {
      const styles = getComputedStyle(button);
      return { fontSize: parseFloat(styles.fontSize), minHeight: parseFloat(styles.minHeight) };
    });
    expect(applyButtonStyle.fontSize).toBeGreaterThanOrEqual(14);
    expect(applyButtonStyle.minHeight).toBeGreaterThanOrEqual(40);
    await expectNoHorizontalOverflow(page);
    await expectInsideViewport(applyButton, viewport.width);
    if (viewport.height === 420) {
      await recordLookupSummary.click();
      const recordForm = page.locator("#tl-record-lookup");
      const timelineControls = [
        timelineFilters.getByLabel("Table", { exact: true }),
        timelineFilters.getByLabel("Actor kind", { exact: true }),
        timelineFilters.getByLabel("Actor ID", { exact: true }),
        applyButton,
        recordForm.getByLabel("Table", { exact: true }),
        recordForm.getByLabel("Record id", { exact: true }),
        recordForm.getByRole("button", { name: "Open record history", exact: true }),
      ];
      for (const controlLocator of timelineControls) {
        await controlLocator.focus();
        await expect(controlLocator).toBeInViewport();
      }
      const more = timelineFilters.locator(".tl-timeline-more-filters");
      await more.locator("summary").click();
      for (const controlLocator of [
        more.getByLabel("Request or job ID", { exact: true }),
        more.getByLabel("Schema", { exact: true }),
        applyButton,
      ]) {
        // Wait for the disclosure content to lay out before focusing: a one-shot
        // focus() on a still-hidden control does not scroll it into view.
        await expect(controlLocator).toBeVisible();
        await controlLocator.focus();
        await expect(controlLocator).toBeInViewport();
      }
    }

    const search = new URLSearchParams({
      from: "2020-01-01T00:00",
      to: "2099-01-01T00:00",
      table: "posts",
      correlation_id: correlation,
    });
    await page.goto(`/audit/timeline?${search.toString()}`);
    await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
    const targetRow = page.getByTestId("timeline-row");
    await expect(targetRow).toHaveCount(1);
    await expect(targetRow).toBeVisible();
    await expect(targetRow.locator(".tl-change__table")).toHaveText("posts");
    await expect(targetRow).not.toContainText(correlation);
    await targetRow.getByTestId("transaction-link").click();

    await expect(page.getByRole("heading", { name: "Transaction", exact: true })).toBeVisible();
    await expect(page.locator("[data-phx-main].phx-connected")).toBeVisible();
    const metadata = page.getByRole("region", { name: "Transaction summary" });
    await expect(metadata.locator('[aria-label="Copy request or job ID"]')).toHaveAttribute(
      "data-tl-copy",
      correlation,
    );
    await expect(metadata.locator(`[data-tl-copy="${controlCorrelation}"]`)).toHaveCount(0);
    const change = page.getByTestId("transaction-change-row");
    await expect(change).toHaveCount(1);
    await expect(change).toBeVisible();
    await expect(change.locator(".tl-change__table")).toHaveText("posts");
    await expect(change.getByText(slug, { exact: true })).toBeVisible();

    const titleFieldName = change.locator(".tl-change__field-name").getByText("title", { exact: true });
    await expect(titleFieldName).toHaveCount(1);
    const titleField = titleFieldName.locator("xpath=..");
    const valueCells = titleField.locator(".tl-diff__cell");
    await expect(valueCells).toHaveCount(1);
    const after = valueCells.first();
    await expect(titleField.getByText("Before", { exact: true }), "an INSERT has no prior value axis").toHaveCount(0);
    await expect(after.getByText("After", { exact: true }), "an INSERT needs no comparison label").toHaveCount(0);
    // The keyboard control is the disclosure <summary>, not its label span.
    const fullValue = after.locator("summary").filter({ hasText: "Show full title after value" });
    await fullValue.focus();
    await expect(fullValue).toBeInViewport();
    await expect(fullValue).toBeFocused();
    await fullValue.press("Enter");
    await expect(after.getByText(longTitle, { exact: true })).toBeVisible();
    await expect(change).not.toContainText(controlSlug);
    const compactTargets = await after.getByRole("button", { name: "Copy title after value" }).evaluateAll((controls) =>
      controls.map((control) => {
        const { width, height } = control.getBoundingClientRect();
        return { width, height };
      }),
    );
    expect(compactTargets.length).toBeGreaterThan(0);
    for (const target of compactTargets) {
      expect(target.width, "inline copy target width").toBeGreaterThanOrEqual(24);
      expect(target.height, "inline copy target height").toBeGreaterThanOrEqual(24);
    }
    await expectNoHorizontalOverflow(page);

    const disclosureValue = after.locator("code.tl-value__full");
    const textSelection = await disclosureValue.evaluate((code) => {
      const range = document.createRange();
      range.selectNodeContents(code);
      const selection = window.getSelection();
      selection?.removeAllRanges();
      selection?.addRange(range);
      return selection?.toString();
    });
    expect(textSelection).toBe(longTitle);

    await expectInsideViewport(fullValue, viewport.width);

    // The seeded reply edit captures both axes. An INSERT alone
    // cannot establish the paired-wide / stacked-narrow layout contract.
    const updateQuery = new URLSearchParams({
      from: "2020-01-01T00:00",
      to: "2099-01-01T00:00",
      table: "ticket_replies",
    });
    await page.goto(`/audit/timeline?${updateQuery}`);
    await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
    const updateRow = page.getByTestId("timeline-row").filter({
      has: page.locator(".tl-change__op").filter({ hasText: /^UPDATE$/ }),
    }).first();
    await expect(updateRow).toBeVisible();
    await expect(updateRow.locator(".tl-change__op")).toHaveText("UPDATE");
    const updateHref = await updateRow.getByTestId("transaction-link").getAttribute("href");
    await updateRow.getByTestId("transaction-link").click();
    await expect(page).toHaveURL(new URL(updateHref!, page.url()).toString());
    await expect(page.locator("[data-phx-main].phx-connected")).toBeVisible();
    const ticketChange = page.getByTestId("transaction-change-row").filter({
      has: page.locator(".tl-change__table").filter({ hasText: /^ticket_replies$/ }),
    });
    await expect(ticketChange).toHaveCount(1);
    await expect(ticketChange.locator(".tl-change__heading")).toHaveText("Updated ticket_replies");
    const statusField = ticketChange.locator(".tl-diff__row").filter({
      has: page.locator(".tl-change__field-name").filter({ hasText: /^body$/ }),
    });
    const statusCells = statusField.locator(".tl-diff__cell");
    await expect(statusCells).toHaveCount(2);
    const beforeCell = statusCells.nth(0);
    const afterCell = statusCells.nth(1);
    await expect(beforeCell.getByText("Before", { exact: true })).toBeVisible();
    await expect(beforeCell.getByText("Original reply from Zendesk sync.", { exact: true })).toBeVisible();
    await expect(afterCell.getByText("After", { exact: true })).toBeVisible();
    await expect(afterCell.getByText("Updated reply — issue resolved.", { exact: true })).toBeVisible();
    const beforeBox = (await beforeCell.boundingBox())!;
    const afterBox = (await afterCell.boundingBox())!;
    expect(afterBox.y, "After follows Before vertically").toBeGreaterThanOrEqual(beforeBox.y + beforeBox.height);
    expect(Math.abs(beforeBox.x - afterBox.x), "Before and After align").toBeLessThanOrEqual(1);
    await expectNoHorizontalOverflow(page);
  });
}
