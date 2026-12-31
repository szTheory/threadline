import { chromium, expect, Locator, Page, TestInfo, test } from "@playwright/test";
import { createHash } from "node:crypto";
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { installControlledClipboard, seedPaths } from "../support/operator-browser-evidence.js";
import { fileURLToPath } from "node:url";
import { dirname, resolve } from "node:path";
import {
  captureInvestigationCheckpoint,
  captureInvestigationHalf,
  readInvestigationMaterialization,
} from "../support/operator-investigation-pair.js";
import {
  setAndReadTabZoom,
  withIsolatedZoomContext,
} from "../support/operator-tab-zoom.js";

const password = process.env.DEMO_SEED_PASSWORD ?? "password123456";
const adminEmail = "admin@example.com";
const closeCorrelation = "walk-acme-4521-close";
const rowTable = "ticket_replies";
const investigationTitle = "Acme 4521 whole investigation";
const investigationFrom = "2020-01-01T00:00";
const investigationTo = "2099-01-01T00:00";
const investigationResponsiveWidths = [320, 375, 767, 768, 769] as const;
const demoManifest = readFileSync(resolve(dirname(fileURLToPath(import.meta.url)), "../../DEMO-MANIFEST.md"), "utf8");
const closerId = demoManifest.match(/^\| Acme closer \| `closer@acme\.example\.com` \| `([^`]+)` \|$/m)?.[1];
if (!closerId) throw new Error("DEMO-MANIFEST.md does not declare the Acme closer identity");

function investigationSearch() {
  const params = new URLSearchParams([
    ["from", investigationFrom], ["to", investigationTo], ["table", rowTable], ["correlation_id", closeCorrelation],
  ]);
  return `/audit/timeline?${params.toString()}`;
}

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

async function expectNonObscuredFocused(locator: Locator, page: Page) {
  await expect(locator).toBeFocused();
  await expect(locator).toBeInViewport({ ratio: 1 });
  const focusEvidence = await locator.evaluate((element) => {
    const rect = element.getBoundingClientRect();
    const style = getComputedStyle(element);
    const hit = document.elementFromPoint(
      rect.left + Math.min(rect.width / 2, Math.max(1, rect.width - 1)),
      rect.top + Math.min(rect.height / 2, Math.max(1, rect.height - 1)),
    );

    return {
      focusRing:
        style.boxShadow !== "none" ||
        (style.outlineStyle !== "none" && style.outlineWidth !== "0px"),
      hitTag: hit?.tagName ?? null,
      rect: {
        bottom: rect.bottom,
        height: rect.height,
        left: rect.left,
        right: rect.right,
        top: rect.top,
        width: rect.width,
      },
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

  expect(focusEvidence.focusRing, JSON.stringify(focusEvidence)).toBe(true);
  expect(
    focusEvidence.visible,
    `expected visible, non-obscured focus: ${JSON.stringify(focusEvidence)}`,
  ).toBe(true);
}

async function focusByKeyboard(page: Page, locator: Locator, startFrom?: Locator, maxTabs = 40) {
  await expect(locator).toBeVisible();
  if (startFrom) {
    await expect(startFrom).toBeVisible();
    await startFrom.focus();
    await page.keyboard.press("Tab");
  }
  for (let index = 0; index < maxTabs; index += 1) {
    if (await locator.evaluate((element) => element === document.activeElement)) return;
    await page.keyboard.press("Tab");
  }
  await expect(locator).toBeFocused();
}

async function openTimelineMoreFilters(form: Locator) {
  const more = form.locator(".tl-timeline-more-filters");
  if ((await more.getAttribute("open")) === null) {
    await more.getByText("More filters", { exact: true }).click();
  }
  await expect(more.getByLabel("Request or job ID", { exact: true })).toBeVisible();
  return more;
}

async function openRecordHistoryFromLookup(
  page: Page,
  recordId: string,
  { keyboard = false } = {},
) {
  const summary = page.locator(".tl-timeline-record-lookup summary");
  if (keyboard) {
    await summary.scrollIntoViewIfNeeded();
    await focusByKeyboard(page, summary);
    await expectNonObscuredFocused(summary, page);
    await page.keyboard.press("Enter");
  } else {
    await summary.click();
  }

  const form = page.locator("#tl-record-lookup");
  await expect(form).toBeVisible();
  await form.getByLabel("Table", { exact: true }).selectOption(rowTable);
  const record = form.getByLabel("Record id", { exact: true });
  await record.fill(recordId);
  const submit = form.getByRole("button", { name: "Open record history" });
  if (keyboard) {
    await focusByKeyboard(page, submit, record);
    await expectNonObscuredFocused(submit, page);
    await page.keyboard.press("Enter");
  } else {
    await submit.click();
  }
  await expectPath(page, `/audit/rows/${rowTable}/${recordId}`);
  await expectLiveViewConnected(page);
  return new URL(page.url());
}

async function measureMountedContentAtWidths(
  page: Page,
  owner: Locator,
  selectors: string[],
  label: string,
  testInfo: TestInfo,
) {
  const originalViewport = page.viewportSize();
  expect(originalViewport, `${label} needs a measured viewport`).not.toBeNull();
  await expect(owner).toBeVisible();

  const measurements = [];

  for (const width of investigationResponsiveWidths) {
    await page.setViewportSize({ width, height: 900 });
    const measurement = await owner.evaluate(
      (root, args) => {
        const rect = (element: Element) => {
          const bounds = element.getBoundingClientRect();
          return {
            bottom: bounds.bottom,
            height: bounds.height,
            left: bounds.left,
            right: bounds.right,
            top: bounds.top,
            width: bounds.width,
          };
        };
        const isClipping = (value: string) =>
          ["auto", "clip", "hidden", "scroll"].includes(value);
        const targets = args.selectors.flatMap((selector) =>
          Array.from(root.querySelectorAll<HTMLElement>(selector))
            .filter((element) => element.getClientRects().length > 0)
            .map((element) => {
            const bounds = element.getBoundingClientRect();
            const style = getComputedStyle(element);
            const range = document.createRange();
            range.selectNodeContents(element);
            const textRects = Array.from(range.getClientRects()).map((textRect) => ({
              bottom: textRect.bottom,
              height: textRect.height,
              left: textRect.left,
              right: textRect.right,
              top: textRect.top,
              width: textRect.width,
            }));
            const clippingAncestors = [];

            for (let ancestor: HTMLElement | null = element; ancestor; ancestor = ancestor.parentElement) {
              const ancestorStyle = getComputedStyle(ancestor);
              const clipsX = isClipping(ancestorStyle.overflowX);
              // Vertical scrolling is a supported way to inspect long changes and history.
              // Only non-scrollable vertical clipping is a baseline defect.
              const clipsY = ["clip", "hidden"].includes(ancestorStyle.overflowY);
              if (!clipsX && !clipsY) continue;

              const ancestorRect = ancestor.getBoundingClientRect();
              const contentLeft = ancestorRect.left + ancestor.clientLeft;
              const contentTop = ancestorRect.top + ancestor.clientTop;
              const contentRight = contentLeft + ancestor.clientWidth;
              const contentBottom = contentTop + ancestor.clientHeight;
              const clipped = textRects.some((textRect) =>
                (clipsX && (textRect.left < contentLeft - 1 || textRect.right > contentRight + 1)) ||
                (clipsY && (textRect.top < contentTop - 1 || textRect.bottom > contentBottom + 1)),
              );

              if (clipped) {
                clippingAncestors.push({
                  className: typeof ancestor.className === "string" ? ancestor.className : "",
                  id: ancestor.id || null,
                  overflowX: ancestorStyle.overflowX,
                  overflowY: ancestorStyle.overflowY,
                  rect: rect(ancestor),
                });
              }
            }

            return {
              className: typeof element.className === "string" ? element.className : "",
              clippingAncestors,
              computed: {
                overflowWrap: style.overflowWrap,
                textOverflow: style.textOverflow,
                whiteSpace: style.whiteSpace,
                wordBreak: style.wordBreak,
              },
              rect: rect(element),
              scroll: {
                clientHeight: element.clientHeight,
                clientWidth: element.clientWidth,
                scrollHeight: element.scrollHeight,
                scrollWidth: element.scrollWidth,
              },
              selector: args.selectors.find((selector) => element.matches(selector)),
              text: (element.textContent ?? "").trim().replace(/\\s+/g, " "),
              textRects,
            };
          }),
        );
        const rootStyle = getComputedStyle(root);
        const rootRect = root.getBoundingClientRect();

        return {
          document: {
            clientWidth: document.documentElement.clientWidth,
            horizontalOverflow: document.documentElement.scrollWidth - document.documentElement.clientWidth,
            scrollWidth: document.documentElement.scrollWidth,
          },
          label: args.label,
          owner: {
            rect: rect(root),
            scroll: {
              clientWidth: root.clientWidth,
              scrollWidth: root.scrollWidth,
            },
            withinViewport: rootRect.left >= -1 && rootRect.right <= window.innerWidth + 1,
            xOverflow: rootStyle.overflowX,
          },
          targets,
          viewport: { height: window.innerHeight, width: window.innerWidth },
        };
      },
      { label, selectors },
    );

    expect(measurement.targets.length, `${label} measurement at ${width}px`).toBeGreaterThan(0);
    expect(
      Number.isFinite(measurement.document.horizontalOverflow),
      `${label} document overflow measurement at ${width}px must be finite`,
    ).toBe(true);
    expect.soft(
      measurement.document.horizontalOverflow,
      `VISUAL BASELINE [${label}] document horizontal overflow at ${width}px: ${JSON.stringify(measurement.document)}`,
    ).toBeLessThanOrEqual(1);
    expect.soft(
      measurement.owner.withinViewport,
      `VISUAL BASELINE [${label}] owner bounds at ${width}px: ${JSON.stringify(measurement.owner)}`,
    ).toBe(true);
    for (const selector of selectors) {
      const elements = owner.locator(selector);
      const count = await elements.count();
      let visible = 0;

      for (let index = 0; index < count; index += 1) {
        const element = elements.nth(index);
        if (!(await element.isVisible())) continue;
        visible += 1;
        await expect.soft(
          element,
          `VISUAL BASELINE [${label}] responsive content visibility ${selector} #${index + 1} at ${width}px`,
        ).toBeVisible();
      }

      expect.soft(
        visible,
        `VISUAL BASELINE [${label}] responsive content presence ${selector} at ${width}px`,
      ).toBeGreaterThan(0);
    }
    for (const target of measurement.targets) {
      expect.soft(
        target.text.trim().length,
        `VISUAL BASELINE [${label}] responsive text content ${target.selector} at ${width}px: ${JSON.stringify(target)}`,
      ).toBeGreaterThan(0);
      expect.soft(
        target.textRects.length,
        `VISUAL BASELINE [${label}] responsive text layout ${target.selector} at ${width}px: ${JSON.stringify(target)}`,
      ).toBeGreaterThan(0);
      expect.soft(
        target.clippingAncestors,
        `VISUAL BASELINE [${label}] text clipping at ${width}px: ${JSON.stringify(target)}`,
      ).toEqual([]);
    }
    measurements.push(measurement);
  }

  await testInfo.attach(`${label.toLowerCase().replace(/[^a-z0-9]+/g, "-")}-responsive-geometry`, {
    body: Buffer.from(`${JSON.stringify({ label, measurements }, null, 2)}\n`),
    contentType: "application/json",
  });
  await page.setViewportSize(originalViewport!);
}

async function measureCorrelationContrastAcrossThemes(page: Page, testInfo: TestInfo) {
  const root = page.locator(".threadline-ui").first();
  const correlation = root.locator(
    ".tl-transaction__detail-header .tl-transaction__correlation .tl-secondary-ref",
  );
  await expect(root).toBeVisible();
  await expect(correlation).toBeVisible();
  await expect(correlation).toHaveText(closeCorrelation);

  const originalTheme = await root.getAttribute("data-tl-theme");
  const originalSystemScheme = await page.evaluate(() =>
    matchMedia("(prefers-color-scheme: light)").matches ? "light" : "dark",
  );
  expect(originalTheme).not.toBeNull();

  const scenarios = [
    { preference: "dark", system: "dark", expected: "dark" },
    { preference: "light", system: "dark", expected: "light" },
    { preference: "system", system: "dark", expected: "dark" },
    { preference: "system", system: "light", expected: "light" },
  ] as const;
  const measurements = [];

  try {
    for (const scenario of scenarios) {
      await page.emulateMedia({ colorScheme: scenario.system });
      await root.evaluate((element, preference) => element.setAttribute("data-tl-theme", preference), scenario.preference);
      await page.evaluate(() => new Promise<void>((resolveFrame) => requestAnimationFrame(() => resolveFrame())));

      const measurement = await correlation.evaluate((element) => {
        type RGB = { r: number; g: number; b: number; a: number };
        const parseColor = (value: string): RGB => {
          const channels = value.match(/[\d.]+/g)?.map(Number);
          if (!channels || channels.length < 3) throw new Error(`Cannot parse computed color: ${value}`);
          return { r: channels[0]!, g: channels[1]!, b: channels[2]!, a: channels[3] ?? 1 };
        };
        const composite = (foreground: RGB, background: RGB): RGB => {
          const alpha = foreground.a + background.a * (1 - foreground.a);
          if (alpha === 0) return { r: 0, g: 0, b: 0, a: 0 };
          return {
            r: (foreground.r * foreground.a + background.r * background.a * (1 - foreground.a)) / alpha,
            g: (foreground.g * foreground.a + background.g * background.a * (1 - foreground.a)) / alpha,
            b: (foreground.b * foreground.a + background.b * background.a * (1 - foreground.a)) / alpha,
            a: alpha,
          };
        };
        const channels = (color: RGB) => [color.r, color.g, color.b].map((channel) => {
          const srgb = channel / 255;
          return srgb <= 0.04045 ? srgb / 12.92 : ((srgb + 0.055) / 1.055) ** 2.4;
        });
        const luminance = (color: RGB) => {
          const [r, g, b] = channels(color);
          return 0.2126 * r! + 0.7152 * g! + 0.0722 * b!;
        };

        const foregroundStyle = getComputedStyle(element);
        const foreground = parseColor(foregroundStyle.color);
        const ancestors: Array<{ element: Element; background: string; opacity: string; image: string }> = [];
        for (let ancestor: Element | null = element; ancestor; ancestor = ancestor.parentElement) {
          const style = getComputedStyle(ancestor);
          ancestors.push({
            element: ancestor,
            background: style.backgroundColor,
            opacity: style.opacity,
            image: style.backgroundImage,
          });
          if (ancestor.classList.contains("threadline-ui")) break;
        }
        const layers = ancestors.map(({ element: ancestor, background, opacity, image }) => ({
          background,
          className: typeof ancestor.className === "string" ? ancestor.className : "",
          id: ancestor.id || null,
          image,
          opacity,
        }));
        if (!ancestors.some(({ element: ancestor }) => ancestor.classList.contains("threadline-ui"))) {
          throw new Error("Correlation contrast measurement did not reach the mounted Threadline surface");
        }
        for (const layer of layers) {
          if (Number(layer.opacity) !== 1) throw new Error(`Unexpected opacity in measured text/background stack: ${JSON.stringify(layer)}`);
          if (layer.image !== "none") throw new Error(`Unexpected background image in measured text/background stack: ${JSON.stringify(layer)}`);
        }

        let background: RGB = { r: 0, g: 0, b: 0, a: 0 };
        for (const layer of [...ancestors].reverse()) background = composite(parseColor(layer.background), background);
        if (background.a < 0.999) throw new Error(`Measured background did not resolve to opaque: ${JSON.stringify(layers)}`);
        const foregroundOnBackground = composite(foreground, background);
        const foregroundLuminance = luminance(foregroundOnBackground);
        const backgroundLuminance = luminance(background);
        const ratio = (Math.max(foregroundLuminance, backgroundLuminance) + 0.05) /
          (Math.min(foregroundLuminance, backgroundLuminance) + 0.05);

        return {
          background: `rgb(${Math.round(background.r)}, ${Math.round(background.g)}, ${Math.round(background.b)})`,
          backgroundLayers: layers,
          colorScheme: getComputedStyle(document.querySelector(".threadline-ui")!).colorScheme,
          foreground: foregroundStyle.color,
          fontSize: foregroundStyle.fontSize,
          fontWeight: foregroundStyle.fontWeight,
          ratio,
          ratioDisplay: Math.round(ratio * 100) / 100,
          text: element.textContent?.trim() ?? "",
        };
      });

      expect(measurement.colorScheme, `${scenario.preference}/${scenario.system} computed color scheme`).toBe(scenario.expected);
      expect(measurement.ratio, `${scenario.preference}/${scenario.system} contrast: ${JSON.stringify(measurement)}`).toBeGreaterThanOrEqual(4.5);
      measurements.push({ ...scenario, ...measurement });
    }
  } finally {
    await page.emulateMedia({ colorScheme: originalSystemScheme });
    await root.evaluate((element, preference) => element.setAttribute("data-tl-theme", preference!), originalTheme);
  }

  const testPath = fileURLToPath(import.meta.url);
  const repoRoot = resolve(dirname(testPath), "../../../../");
  const stylePath = resolve(repoRoot, "lib/threadline/operator_surface/style/08b_feedback_motion.css");
  const result = {
    measuredAt: new Date().toISOString(),
    source: {
      style: { path: "lib/threadline/operator_surface/style/08b_feedback_motion.css", sha256: createHash("sha256").update(readFileSync(stylePath)).digest("hex") },
      test: { path: "examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts", sha256: createHash("sha256").update(readFileSync(testPath)).digest("hex") },
    },
    viewport: page.viewportSize(),
    selector: ".tl-transaction__detail-header .tl-transaction__correlation .tl-secondary-ref",
    measurements,
  };
  const outputDirectory = resolve(dirname(testPath), "../../tmp/phase-256");
  mkdirSync(outputDirectory, { recursive: true });
  const outputPath = resolve(outputDirectory, `correlation-contrast-${Date.now()}.json`);
  writeFileSync(outputPath, `${JSON.stringify(result, null, 2)}\n`, { flag: "wx" });
  await testInfo.attach("mounted-correlation-contrast.json", {
    body: Buffer.from(`${JSON.stringify(result, null, 2)}\n`),
    contentType: "application/json",
  });
  await testInfo.attach("mounted-correlation-contrast-path.txt", {
    body: Buffer.from(`${outputPath}\n`),
    contentType: "text/plain",
  });
}

async function expectPath(page: Page, path: string) {
  await expect.poll(() => new URL(page.url()).pathname).toBe(path);
}

async function expectLiveViewConnected(page: Page) {
  const liveRoot = page.locator("[data-phx-main]").first();
  if ((await liveRoot.count()) > 0) {
    await expect(liveRoot).toHaveClass(/phx-connected/);
  }
}

async function discoverTicketReplyRecordId(page: Page) {
  await page.goto(`/audit/timeline?table=${encodeURIComponent(rowTable)}`);
  await expectLiveViewConnected(page);
  await expect(page.locator("#filter-table")).toHaveValue(rowTable);

  const transactionLink = page
    .getByTestId("timeline-row")
    .filter({ hasText: rowTable })
    .first()
    .getByTestId("transaction-link");

  await expect(transactionLink).toBeVisible();
  const transactionHref = await transactionLink.getAttribute("href");
  expect(transactionHref).not.toBeNull();

  await page.goto(transactionHref!);
  await expect(page).toHaveURL(/\/audit\/transactions\/[^/]+$/);
  await expectLiveViewConnected(page);

  const rowHistoryLink = page
    .getByTestId("transaction-change-row")
    .filter({ hasText: rowTable })
    .getByTestId("row-history-link")
    .first();

  await expect(rowHistoryLink).toBeVisible();
  const href = await rowHistoryLink.getAttribute("href");
  expect(href).not.toBeNull();

  const match = href!.match(new RegExp(`/history/${rowTable}/([^?#/]+)`));
  expect(
    match,
    `expected ${rowTable} row-history href, got ${href}`,
  ).not.toBeNull();
  return decodeURIComponent(match![1]);
}

test.describe("operator earned-flow browser UAT", () => {
  test.beforeEach(async ({ page }, info) => {
    if (info.title === investigationTitle) {
      await page.context().addInitScript(() => {
        const probe = {
          calls: [] as Array<{ value: string; trustedActivation: boolean }>,
          pending: [] as Array<() => void>,
          fallbackCalls: 0,
          resolveNext() { this.pending.shift()?.(); },
        };
        (window as any).__threadlinePhase250Clipboard = probe;
        Object.defineProperty(navigator, "clipboard", {
          configurable: true,
          value: {
            writeText(value: string) {
              probe.calls.push({ value, trustedActivation: navigator.userActivation?.isActive === true });
              return new Promise<void>((resolve) => probe.pending.push(resolve));
            },
          },
        });
        document.execCommand = (() => {
          probe.fallbackCalls += 1;
          return false;
        }) as typeof document.execCommand;
      });
    }
    await login(page);
  });

  test(investigationTitle, async ({ page, browser }, info) => {
    const pairHalf = process.env.THREADLINE_PHASE250_PAIR_HALF;
    if (pairHalf !== undefined && pairHalf !== "before" && pairHalf !== "after") {
      throw new Error("Selected paired capture requires an explicit before/after half");
    }
    const currentPair = process.env.THREADLINE_INVESTIGATION_PAIR_CONTRACT === "mounted-256";
    if (currentPair && pairHalf) test.setTimeout(300_000);
    // Ordinary CI exercises the seeded job; historical capture custody is opt-in.
    const half = pairHalf ?? "after";
    const currentJourney = pairHalf === undefined || currentPair;
    const snapshot = pairHalf ? readInvestigationMaterialization().snapshot : undefined;
    if (snapshot) {
      const [action] = snapshot.actions as Array<Record<string, any>>;
      const [transaction] = snapshot.transactions as Array<Record<string, any>>;
      const replyChange = snapshot.changes.find((change: any) => change.table_name === rowTable) as any;
      const ticketChange = snapshot.changes.find((change: any) => change.table_name === "tickets") as any;
      expect(transaction.occurred_at).not.toBe(action.inserted_at);
      expect(replyChange.data_after.body).toBe("Thanks — we're closing this out.");
      expect(replyChange.data_after.internal_note_body).toBe("[REDACTED]");
      expect(ticketChange.data_after.status).toBe("closed");
      expect(ticketChange.data_after.closed_at).toBe("2026-05-26T14:30:00");
    }

    const timelineUrl = investigationSearch();
    if (currentJourney) {
      await page.goto("/audit");
      await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
      // The compatibility root now lands directly on the Timeline query.
      // Keep the historical `home` checkpoint name so paired evidence remains comparable.
      await expectPath(page, "/audit/timeline");
      await expectLiveViewConnected(page);
      if (pairHalf) await captureInvestigationCheckpoint(page, browser, info, "home", "home-start");

      const filters = page.locator("#timeline-filters");
      await expect(filters).toBeVisible();
      await filters.locator("#filter-from").fill(investigationFrom);
      await filters.locator("#filter-to").fill(investigationTo);
      await filters.locator("#filter-table").fill(rowTable);
      const more = await openTimelineMoreFilters(filters);
      await more.getByLabel("Request or job ID", { exact: true }).fill(closeCorrelation);
      await filters.getByRole("button", { name: "Apply", exact: true }).click();
      await expect(page).toHaveURL(new URL(timelineUrl, page.url()).toString());
      await expectLiveViewConnected(page);
    } else {
      await page.goto(timelineUrl);
      await expectLiveViewConnected(page);
    }
    const actualUrl = new URL(page.url());
    expect(actualUrl.pathname + actualUrl.search).toBe(timelineUrl);
    await expect(page.locator("#filter-from")).toHaveValue(investigationFrom);
    await expect(page.locator("#filter-to")).toHaveValue(investigationTo);
    await expect(page.locator("#filter-table")).toHaveValue(rowTable);
    await expect(page.locator("#filter-correlation-id")).toHaveValue(closeCorrelation);

    const selectedRow = page.getByTestId("timeline-row")
      .filter({ hasText: rowTable });
    await expect(selectedRow).toHaveCount(1);
    await expect(selectedRow).toContainText("INSERT");
    const eventTime = await selectedRow.locator("time").getAttribute("datetime");
    expect(eventTime).not.toBeNull();
    expect(new Date(eventTime!).toISOString()).toBe("2026-05-26T14:30:00.000Z");
    const actorControl = selectedRow.locator(`[data-tl-copy="user/${closerId}"]`).first();
    await expect(actorControl).toBeVisible();
    await expect(actorControl).toHaveAttribute("data-tl-copy", `user/${closerId}`);

    const transactionLink = selectedRow.getByTestId("transaction-link");
    const transactionHref = await transactionLink.getAttribute("href");
    expect(transactionHref).not.toBeNull();
    const transactionUrl = new URL(transactionHref!, page.url());
    const transactionMatch = transactionUrl.pathname.match(/^\/audit\/transactions\/([^/]+)$/);
    expect(transactionMatch).not.toBeNull();
    const transaction = snapshot?.transactions[0] as Record<string, any> | undefined ?? {
      id: transactionMatch![1], occurred_at: eventTime!,
    };
    expect(transactionUrl.pathname).toBe(`/audit/transactions/${transaction.id}`);
    await transactionLink.click();
    await expect(page).toHaveURL(transactionUrl.toString());
    await expectLiveViewConnected(page);

    const transactionRows = page.getByTestId("transaction-change-row");
    await expect(transactionRows).toHaveCount(2);
    await expect(page.getByText("ticket_replied_and_closed", { exact: true })).toBeVisible();
    await expect(page.getByText("2 tables", { exact: true })).toBeVisible();
    await expect(page.getByText("2 audit changes", { exact: true })).toBeVisible();
    const actualChangeIds = await transactionRows.evaluateAll((rows) => rows.map((row) => row.id.replace(/^change-/, "")).sort());
    if (snapshot) expect(actualChangeIds).toEqual(snapshot.changes.map((change: any) => change.id).sort());
    expect(new Set(actualChangeIds).size).toBe(2);
    const changeIdentity = async (table: string) => {
      const row = transactionRows.filter({ hasText: table });
      await expect(row).toHaveCount(1);
      const href = await row.getByTestId("row-history-link").getAttribute("href");
      expect(href).not.toBeNull();
      const path = new URL(href!, page.url()).pathname;
      const prefix = `/audit/transactions/${transaction.id}/history/${table}/`;
      expect(path.startsWith(prefix)).toBe(true);
      const id = decodeURIComponent(path.slice(prefix.length));
      expect(id).toMatch(/^[^/?#]+$/);
      return { table_pk: { id } };
    };
    const replyChange = snapshot?.changes.find((change: any) => change.table_name === rowTable) as any ?? await changeIdentity(rowTable);
    const ticketChange = snapshot?.changes.find((change: any) => change.table_name === "tickets") as any ?? await changeIdentity("tickets");
    if (pairHalf) await captureInvestigationCheckpoint(page, browser, info, "transaction", "transaction-detail");
    if (currentJourney) {
      await measureMountedContentAtWidths(
        page,
        page.locator("#tl-main"),
        [
          ".tl-page__title",
          ".tl-transaction-summary__facts dt",
          ".tl-change__heading",
          ".tl-change__table",
          ".tl-value",
        ],
        "Transaction",
        info,
      );
      if (!pairHalf) await measureCorrelationContrastAcrossThemes(page, info);
    }

    const replyRow = transactionRows.filter({ hasText: rowTable });
    await expect(replyRow).toContainText("Thanks — we're closing this out.");
    await expect(replyRow).toContainText("[REDACTED]");
    const ticketRow = transactionRows.filter({ hasText: "tickets" });
    const statusField = ticketRow.locator(".tl-change__field").filter({ has: page.getByText("status", { exact: true }) });
    await expect(statusField.locator(".tl-diff__cell").last()).toContainText("closed");
    const closedAtField = ticketRow.locator(".tl-change__field").filter({ has: page.getByText("closed_at", { exact: true }) });
    await expect(closedAtField.locator(".tl-diff__cell").last()).toContainText("2026-05-26T14:30:00");
    const transactionRendered = await page.locator(".threadline-ui").evaluate((element) => {
      const values = [element.textContent ?? ""];
      for (const node of [element, ...Array.from(element.querySelectorAll("*"))]) {
        for (const attribute of Array.from(node.attributes)) values.push(attribute.value);
      }
      return values.join("\n");
    });
    expect(transactionRendered).not.toContain("synthetic-secret-canary-239-6f71");

    // The ticket's earlier state is reconstructed through its existing row-history route.
    const ticketHistoryLink = ticketRow.getByTestId("row-history-link");
    const ticketHistoryHref = await ticketHistoryLink.getAttribute("href");
    expect(ticketHistoryHref).not.toBeNull();
    const ticketHistoryUrl = new URL(ticketHistoryHref!, page.url());
    expect(ticketHistoryUrl.pathname).toBe(`/audit/transactions/${transaction.id}/history/tickets/${ticketChange.table_pk.id}`);
    await ticketHistoryLink.click();
    await expectPath(page, ticketHistoryUrl.pathname);
    await expectLiveViewConnected(page);
    const ticketDrawer = page.getByTestId("row-history-drawer");
    await expect(ticketDrawer).toBeVisible();
    const ticketHistoryTimes = await ticketDrawer.locator(".tl-subview__timeline li time").evaluateAll((nodes) => nodes.map((node) => (node as HTMLTimeElement).dateTime));
    const priorEventIndex = ticketHistoryTimes.findIndex((time) => new Date(time).getTime() < new Date(transaction.occurred_at).getTime());
    expect(priorEventIndex, "The seeded ticket must retain an earlier captured state for the before side of its close").toBeGreaterThanOrEqual(0);
    await ticketDrawer.locator(".tl-subview__timeline li").nth(priorEventIndex).getByRole("link").click();
    await expect.poll(() => new URL(page.url()).searchParams.get("as_of")).not.toBeNull();
    await expectLiveViewConnected(page);
    await expect(ticketDrawer.getByText("status", { exact: true })).toBeVisible();
    await expect(ticketDrawer.getByText("open", { exact: true })).toBeVisible();
    await expect(ticketDrawer.getByText("closed_at", { exact: true })).toBeVisible();
    await expect(ticketDrawer.getByText("null", { exact: true })).toBeVisible();
    if (pairHalf) await captureInvestigationCheckpoint(page, browser, info, "ticket-prior", "prior-ticket-history-snapshot");
    await ticketDrawer.getByRole("link", { name: "Close", exact: true }).click();
    await expectPath(page, `/audit/transactions/${transaction.id}`);
    await expectLiveViewConnected(page);

    if (half === "after" || currentPair) {
      const transactionReplyRow = page.getByTestId("transaction-change-row").filter({ hasText: rowTable });
      const transactionReplyHistoryLink = transactionReplyRow.getByTestId("row-history-link");
      const transactionReplyHistoryHref = await transactionReplyHistoryLink.getAttribute("href");
      expect(transactionReplyHistoryHref).not.toBeNull();
      const transactionReplyHistoryUrl = new URL(transactionReplyHistoryHref!, page.url());
      expect(transactionReplyHistoryUrl.pathname).toBe(`/audit/transactions/${transaction.id}/history/${rowTable}/${replyChange.table_pk.id}`);
      if (currentJourney) {
        expect(transactionReplyHistoryUrl.searchParams.get("origin")).toBe("timeline");
        for (const key of ["from", "to", "table", "correlation_id"] as const) {
          expect(transactionReplyHistoryUrl.searchParams.get(key)).toBe(
            new URL(timelineUrl, page.url()).searchParams.get(key),
          );
        }
        await transactionReplyHistoryLink.scrollIntoViewIfNeeded();
        await focusByKeyboard(page, transactionReplyHistoryLink);
        await expectNonObscuredFocused(transactionReplyHistoryLink, page);
        await page.keyboard.press("Enter");
      } else {
        await transactionReplyHistoryLink.click();
      }
      await expectPath(page, transactionReplyHistoryUrl.pathname);
      await expect(page).toHaveURL(transactionReplyHistoryUrl.toString());
      await expectLiveViewConnected(page);
      const strictHistory = page.getByTestId("row-history-drawer");
      await expect(strictHistory).toBeVisible();
      const transactionHistoryDialog = strictHistory.getByRole("dialog", { name: /Row history/ });
      await expect(transactionHistoryDialog).toBeVisible();
      await expect(transactionHistoryDialog).toHaveAttribute("aria-modal", "true");
      const transactionHistoryClose = transactionHistoryDialog.getByRole("link", { name: "Close", exact: true });
      await expectNonObscuredFocused(transactionHistoryClose, page);
      await expect(strictHistory).toContainText("Row timeline");
      await expect(strictHistory).toContainText("Thanks — we're closing this out.");
      await expect(strictHistory).toContainText("[REDACTED]");
      if (pairHalf) await captureInvestigationCheckpoint(page, browser, info, "reply-history", "transaction-origin-reply-history");
      if (currentJourney) {
        await measureMountedContentAtWidths(
          page,
          strictHistory,
          [
            ".tl-subview__title",
            ".tl-subview__timeline li",
            ".tl-subview__timeline time",
            "label",
            ".tl-kv__key",
            ".tl-value",
          ],
          "Transaction history drawer",
          info,
        );
      }

      const transactionHistorySnapshot = transactionHistoryDialog.getByLabel("View snapshot at");
      if (currentJourney) {
        await focusByKeyboard(page, transactionHistorySnapshot);
        await expectNonObscuredFocused(transactionHistorySnapshot, page);
        await transactionHistorySnapshot.fill("2026-05-26T14:31");
        await expect
          .poll(() => new URL(page.url()).searchParams.get("as_of"))
          .toBe("2026-05-26T14:31:00Z");
        await expectLiveViewConnected(page);
        await expectNonObscuredFocused(transactionHistorySnapshot, page);
        const patchedHistoryUrl = new URL(page.url());
        expect(patchedHistoryUrl.pathname).toBe(transactionReplyHistoryUrl.pathname);
        expect(patchedHistoryUrl.searchParams.get("origin")).toBe("timeline");
        for (const key of ["from", "to", "table", "correlation_id"] as const) {
          expect(patchedHistoryUrl.searchParams.get(key)).toBe(
            new URL(timelineUrl, page.url()).searchParams.get(key),
          );
        }
      }

      const historyCopy = strictHistory.locator(`button[data-tl-copy="${replyChange.table_pk.id}"]`).first();
      await expect(historyCopy).toBeVisible();
      await historyCopy.focus();
      await page.keyboard.press("Enter");
      await expect(historyCopy).toBeFocused();
      const historyCalls = await page.evaluate(() => (window as any).__threadlinePhase250Clipboard.calls);
      expect(historyCalls).toEqual([{ value: replyChange.table_pk.id, trustedActivation: true }]);
      await page.evaluate(() => (window as any).__threadlinePhase250Clipboard.resolveNext());
      await expect(page.locator(".tl-copy-toast").first()).toContainText("Copied to clipboard");
      await expect(historyCopy).toBeFocused();
      expect(await page.evaluate(() => (window as any).__threadlinePhase250Clipboard.fallbackCalls)).toBe(0);

      if (currentJourney) await transactionHistoryClose.press("Enter");
      else await transactionHistoryClose.click();
      await expectPath(page, transactionUrl.pathname);
      await expect(page).toHaveURL(transactionUrl.toString());
      await expectLiveViewConnected(page);
      if (currentJourney) await expectNonObscuredFocused(transactionReplyHistoryLink, page);
      const openTimeline = page.getByRole("link", { name: "Open timeline", exact: true }).first();
      await expect(openTimeline).toBeVisible();
      await openTimeline.click();
      await expectPath(page, "/audit/timeline");
      await expectLiveViewConnected(page);
      const expectedTimelineUrl = new URL(timelineUrl, page.url()).toString();
      await expect(page).toHaveURL(expectedTimelineUrl);
      for (const [selector, expected] of [["#filter-from", investigationFrom], ["#filter-to", investigationTo], ["#filter-table", rowTable], ["#filter-correlation-id", closeCorrelation]] as const) {
        await expect(page.locator(selector)).toHaveValue(expected);
      }
      const restoredRow = page.getByTestId("timeline-row")
        .filter({ hasText: rowTable });
      await expect(restoredRow).toHaveCount(1);

      if (currentJourney) {
        const rowHistoryUrl = await openRecordHistoryFromLookup(page, replyChange.table_pk.id, {
          keyboard: true,
        });
        expect(rowHistoryUrl.searchParams.get("origin")).toBe("timeline");
        for (const key of ["from", "to", "table", "correlation_id"] as const) {
          expect(rowHistoryUrl.searchParams.get(key)).toBe(
            new URL(timelineUrl, page.url()).searchParams.get(key),
          );
        }
        const rowHistoryDrawer = page.getByTestId("row-history-drawer");
        const rowHistoryDialog = rowHistoryDrawer.getByRole("dialog", { name: /Row history/ });
        await expect(rowHistoryDrawer).toBeVisible();
        await expect(rowHistoryDialog).toBeVisible();
        await expect(rowHistoryDialog).toHaveAttribute("aria-modal", "true");
        const rowHistoryClose = rowHistoryDialog.getByRole("link", { name: "Close", exact: true });
        await expect(rowHistoryClose).toBeFocused();
        await expect(rowHistoryDrawer).toContainText("Thanks — we're closing this out.");
        await expect(rowHistoryDrawer).toContainText("[REDACTED]");
        await expect(rowHistoryDrawer.locator("h3")).toContainText(`Row history: ${rowTable}`);
        if (pairHalf) await captureInvestigationCheckpoint(page, browser, info, "row-history", "first-class-row-history");

        await measureMountedContentAtWidths(
          page,
          rowHistoryDrawer,
          [
            ".tl-subview__title",
            ".tl-subview__timeline li",
            ".tl-subview__timeline time",
            "label",
            ".tl-kv__key",
            ".tl-value",
          ],
          "First-class row history drawer",
          info,
        );
        const rowHistorySnapshot = rowHistoryDialog.getByLabel("View snapshot at");
        await focusByKeyboard(page, rowHistorySnapshot);
        await expectNonObscuredFocused(rowHistorySnapshot, page);
        await rowHistorySnapshot.fill("2026-05-26T14:31");
        await expect
          .poll(() => new URL(page.url()).searchParams.get("as_of"))
          .toBe("2026-05-26T14:31:00Z");
        await expectLiveViewConnected(page);
        await expectNonObscuredFocused(rowHistorySnapshot, page);
        const selectedRowHistoryUrl = new URL(page.url());
        expect(selectedRowHistoryUrl.pathname).toBe(rowHistoryUrl.pathname);
        expect(selectedRowHistoryUrl.searchParams.get("origin")).toBe("timeline");
        for (const key of ["from", "to", "table", "correlation_id"] as const) {
          expect(selectedRowHistoryUrl.searchParams.get(key)).toBe(
            new URL(timelineUrl, page.url()).searchParams.get(key),
          );
        }

        await rowHistoryClose.press("Enter");
        await expectPath(page, "/audit/timeline");
        await expect(page).toHaveURL(expectedTimelineUrl);
        await expectLiveViewConnected(page);
        const returnedTimelineUrl = new URL(page.url());
        expect(returnedTimelineUrl.searchParams.has("origin")).toBe(false);
        expect(returnedTimelineUrl.searchParams.has("as_of")).toBe(false);
        for (const [selector, expected] of [["#filter-from", investigationFrom], ["#filter-to", investigationTo], ["#filter-table", rowTable], ["#filter-correlation-id", closeCorrelation]] as const) {
          await expect(page.locator(selector)).toHaveValue(expected);
        }
      }
    } else {

      // Legacy before evidence records the routes the current UI actually supports.
      // It is intentionally weaker than the required transaction-origin after route.
      const expectedTimelineUrl = new URL(timelineUrl, page.url()).toString();
      for (let step = 0; step < 8 && page.url() !== expectedTimelineUrl; step += 1) {
        await page.goBack();
        await expectLiveViewConnected(page);
      }
      await expect(page).toHaveURL(expectedTimelineUrl);
      await expect(page.locator("#filter-from")).toHaveValue(investigationFrom);
      await expect(page.locator("#filter-to")).toHaveValue(investigationTo);
      await expect(page.locator("#filter-table")).toHaveValue(rowTable);
      await expect(page.locator("#filter-correlation-id")).toHaveValue(closeCorrelation);

      const restoredRow = page.getByTestId("timeline-row")
        .filter({ hasText: closeCorrelation })
        .filter({ hasText: rowTable });
      // The historical capture half runs against the archived Timeline shortcut.
      const historyLink = restoredRow.getByTestId("timeline-row-history-link");
      const historyHref = await historyLink.getAttribute("href");
      expect(historyHref).not.toBeNull();
      const historyUrl = new URL(historyHref!, page.url());
      expect(historyUrl.pathname).toBe(`/audit/rows/${rowTable}/${replyChange.table_pk.id}`);
      expect(historyUrl.searchParams.get("origin")).toBe("timeline");
      for (const key of ["from", "to", "table", "correlation_id"] as const) {
        expect(historyUrl.searchParams.get(key)).toBe(new URL(timelineUrl, page.url()).searchParams.get(key));
      }
      await historyLink.click();
      await expectPath(page, historyUrl.pathname);
      await expectLiveViewConnected(page);
      const drawer = page.getByTestId("row-history-drawer");
      await expect(drawer).toBeVisible();
      await expect(drawer).toContainText("Row timeline");
      await expect(drawer).toContainText("Thanks — we're closing this out.");
      await expect(drawer).toContainText("[REDACTED]");
      await expect(drawer.locator("h3")).toHaveAttribute("title", `${rowTable} / ${replyChange.table_pk.id}`);
      const drawerEventTime = await drawer.locator("time").first().getAttribute("datetime");
      expect(drawerEventTime).not.toBeNull();
      expect(new Date(drawerEventTime!).toISOString()).toBe("2026-05-26T14:30:00.000Z");
      const drawerRendered = await drawer.evaluate((element) => {
        const values = [element.textContent ?? ""];
        for (const node of [element, ...Array.from(element.querySelectorAll("*"))]) {
          for (const attribute of Array.from(node.attributes)) values.push(attribute.value);
        }
        return values.join("\n");
      });
      expect(drawerRendered).not.toContain("synthetic-secret-canary-239-6f71");
      if (pairHalf) await captureInvestigationCheckpoint(page, browser, info, "reply-history", "timeline-origin-reply-history");

      await drawer.getByRole("link", { name: "Close", exact: true }).click();
      await expectPath(page, "/audit/timeline");
      await expectLiveViewConnected(page);
      expect(new URL(page.url()).search).toBe(new URL(timelineUrl, page.url()).search);
      await expect(page.locator("#filter-from")).toHaveValue(investigationFrom);
      await expect(page.locator("#filter-to")).toHaveValue(investigationTo);
      await expect(page.locator("#filter-table")).toHaveValue(rowTable);
      await expect(page.locator("#filter-correlation-id")).toHaveValue(closeCorrelation);
    }

    if (half === "before" && !currentPair) {
      const copy = page.locator(`.tl-ref button[data-tl-copy="${replyChange.table_pk.id}"]`).first();
      await expect(copy).toBeVisible();
      await copy.focus();
      await page.keyboard.press("Enter");
      const status = copy.locator("xpath=..").locator("[data-tl-copy-status]");
      await expect(status).toHaveText("Copying…");
      await expect(copy).toBeFocused();
      await expect(copy).not.toHaveClass(/is-copied/);
      const calls = await page.evaluate(() => (window as any).__threadlinePhase250Clipboard.calls);
      expect(calls).toEqual([{ value: replyChange.table_pk.id, trustedActivation: true }]);
      await page.evaluate(() => (window as any).__threadlinePhase250Clipboard.resolveNext());
      await expect(status).toHaveText("Copied.");
      await expect(copy).toBeFocused();
      expect(await page.evaluate(() => (window as any).__threadlinePhase250Clipboard.fallbackCalls)).toBe(0);
    }

    const currentUrl = new URL(page.url());
    const filtersRestored = currentUrl.pathname === "/audit/timeline" &&
      currentUrl.searchParams.get("from") === investigationFrom && currentUrl.searchParams.get("to") === investigationTo &&
      currentUrl.searchParams.get("table") === rowTable && currentUrl.searchParams.get("correlation_id") === closeCorrelation;
    expect(filtersRestored).toBe(true);
    if (snapshot) {
      const [action] = snapshot.actions as Array<Record<string, any>>;
      const journey = {
        timelineUrl: currentUrl.pathname + currentUrl.search,
        actionId: action.id,
        transactionId: transaction.id,
        changeIds: actualChangeIds,
        replyId: replyChange.table_pk.id,
        ticketId: ticketChange.table_pk.id,
        actorId: action.actor_ref.id,
        eventTime: transaction.occurred_at,
        actionInsertedAt: action.inserted_at,
        copyValue: replyChange.table_pk.id,
        copyStatus: "Copied.",
        keyboardActivation: true,
        filtersRestored,
        navigationMode: currentPair || half === "after" ? "strict-after" : "legacy-before",
        copyContext: currentPair || half === "after" ? "transaction-history" : "timeline",
        returnMode: currentPair || half === "after" ? "ui-links" : "browser-back",
      };
      await captureInvestigationHalf(page, browser, info, journey);
    }
  });

  test("Timeline record lookup reaches row history and returns to its query", async ({
    page,
  }) => {
    const ticketReplyRecordId = await discoverTicketReplyRecordId(page);

    await page.goto("/audit");
    await expectPath(page, "/audit/timeline");
    await expectLiveViewConnected(page);

    const rowHistoryUrl = await openRecordHistoryFromLookup(page, ticketReplyRecordId);
    expect(rowHistoryUrl.searchParams.get("origin")).toBe("timeline");
    const committedFrom = rowHistoryUrl.searchParams.get("from");
    const committedTo = rowHistoryUrl.searchParams.get("to");
    expect(committedFrom).toBeTruthy();
    expect(committedTo).toBeTruthy();
    const drawer = page.getByTestId("row-history-drawer");
    await expect(drawer).toBeVisible();
    await expect(drawer.getByText("Row history:")).toBeVisible();
    await expectNoHorizontalOverflow(page);

    await drawer.getByRole("link", { name: "Close", exact: true }).click();
    await expectPath(page, "/audit/timeline");
    const returnUrl = new URL(page.url());
    expect(returnUrl.searchParams.get("from")).toBe(committedFrom);
    expect(returnUrl.searchParams.get("to")).toBe(committedTo);
    expect(returnUrl.searchParams.has("origin")).toBe(false);
  });

  test("direct first-class row-history route opens without a transaction first", async ({
    page,
  }) => {
    const ticketReplyRecordId = await discoverTicketReplyRecordId(page);

    await page.goto(`/audit/rows/${rowTable}/${ticketReplyRecordId}`);
    await expectLiveViewConnected(page);

    await expectPath(page, `/audit/rows/${rowTable}/${ticketReplyRecordId}`);
    const drawer = page.getByTestId("row-history-drawer");
    await expect(drawer).toBeVisible();
    await expect(drawer.getByText(`Row history: ${rowTable}`)).toBeVisible();
    await expectNoHorizontalOverflow(page);
  });

  test("Timeline-origin row history preserves committed filters and safe return", async ({
    page,
  }) => {
    const ticketReplyRecordId = await discoverTicketReplyRecordId(page);
    const from = "2020-01-01T00:00";
    const to = "2099-01-01T00:00";
    await page.goto(
      `/audit/timeline?from=${encodeURIComponent(from)}&to=${encodeURIComponent(to)}&table=${encodeURIComponent(rowTable)}`,
    );
    await expectLiveViewConnected(page);

    const rowHistoryUrl = await openRecordHistoryFromLookup(page, ticketReplyRecordId);
    expect(rowHistoryUrl.searchParams.get("origin")).toBe("timeline");
    expect(rowHistoryUrl.searchParams.get("from")).toBe(from);
    expect(rowHistoryUrl.searchParams.get("to")).toBe(to);
    expect(rowHistoryUrl.searchParams.get("table")).toBe(rowTable);

    const drawer = page.getByTestId("row-history-drawer");
    await expect(drawer).toBeVisible();

    const asOf = "2026-10-10T10:00";
    await drawer.locator('input[name="as_of"]').fill(asOf);
    await expect
      .poll(() => new URL(page.url()).searchParams.get("as_of"))
      .toBe("2026-10-10T10:00:00Z");
    const selectedUrl = new URL(page.url());
    expect(selectedUrl.searchParams.get("origin")).toBe("timeline");
    expect(selectedUrl.searchParams.get("from")).toBe(from);
    expect(selectedUrl.searchParams.get("to")).toBe(to);
    expect(selectedUrl.searchParams.get("table")).toBe(rowTable);

    await drawer.getByRole("link", { name: "Close", exact: true }).click();
    await expectPath(page, "/audit/timeline");
    const returnUrl = new URL(page.url());
    expect(returnUrl.searchParams.get("from")).toBe(from);
    expect(returnUrl.searchParams.get("to")).toBe(to);
    expect(returnUrl.searchParams.get("table")).toBe(rowTable);
    expect(returnUrl.searchParams.has("origin")).toBe(false);
    await expect(page.locator("#filter-table")).toHaveValue(rowTable);
    await expectNoHorizontalOverflow(page);
  });

  test("Timeline-origin row history stays reachable at actual 200% zoom", async ({}, testInfo) => {
    test.skip(
      testInfo.project.name !== "desktop-chromium",
      "The real tab-zoom extension runs only in desktop-chromium",
    );

    await withIsolatedZoomContext(chromium, async (context, page) => {
      const baseURL = testInfo.project.use.baseURL ?? "http://127.0.0.1:4002";
      await page.goto(new URL("/users/log_in", String(baseURL)).toString());
      const form = page.locator("#login_form");
      await form.getByLabel("Email").fill(adminEmail);
      await form.getByLabel("Password").fill(password);
      await form.getByRole("button", { name: /log in/i }).click();
      await expect(page).toHaveURL(new URL("/", String(baseURL)).toString(), {
        timeout: 30_000,
      });

      const ticketReplyRecordId = await discoverTicketReplyRecordId(page);
      await page.goto(
        new URL(
          `/audit/timeline?table=${encodeURIComponent(rowTable)}&correlation_id=${encodeURIComponent(closeCorrelation)}`,
          String(baseURL),
        ).toString(),
      );
      await expect(page.locator("[data-phx-main].phx-connected")).toBeVisible();
      const zoom = await setAndReadTabZoom(context, page);
      expect(zoom.zoomFactor).toBe(2);

      await openRecordHistoryFromLookup(page, ticketReplyRecordId);
      await expect(page.getByTestId("row-history-drawer")).toBeVisible();
      const drawerZoom = await setAndReadTabZoom(context, page);
      expect(drawerZoom.tabId).toBe(zoom.tabId);
      expect(drawerZoom.zoomFactor).toBe(2);
      await expect(
        page.getByTestId("row-history-drawer").getByRole("link", {
          name: "Close",
          exact: true,
        }),
      ).toBeVisible();
      await expect(
        page.getByTestId("row-history-drawer").locator('input[name="as_of"]'),
      ).toBeVisible();
      await expectNoHorizontalOverflow(page);
    });
  });

  test("transaction-origin row history returns to the same transaction", async ({
    page,
  }) => {
    await page.goto(`/audit/timeline?table=${encodeURIComponent(rowTable)}`);
    await expectLiveViewConnected(page);
    const transactionLink = page
      .getByTestId("timeline-row")
      .filter({ hasText: rowTable })
      .first()
      .getByTestId("transaction-link");
    await expect(transactionLink).toBeVisible();
    const transactionHref = await transactionLink.getAttribute("href");
    expect(transactionHref).not.toBeNull();
    const transactionUrl = new URL(transactionHref!, page.url());
    const transactionId = transactionUrl.pathname.split("/").at(-1)!;

    await page.goto(transactionUrl.toString());
    await expect(page).toHaveURL(transactionUrl.toString());
    await expectLiveViewConnected(page);
    const rowHistoryLink = page
      .getByTestId("transaction-change-row")
      .filter({ hasText: rowTable })
      .first()
      .getByTestId("row-history-link");
    await expect(rowHistoryLink).toBeVisible();
    const href = await rowHistoryLink.getAttribute("href");
    expect(href).not.toBeNull();
    const rowHistoryUrl = new URL(href!, page.url());
    expect(rowHistoryUrl.pathname).toContain(
      `/audit/transactions/${transactionId}/history/`,
    );

    await rowHistoryLink.click();
    await expectPath(page, rowHistoryUrl.pathname);
    await expectLiveViewConnected(page);
    const drawer = page.getByTestId("row-history-drawer");
    await expect(drawer).toBeVisible();
    await drawer.locator('input[name="as_of"]').fill("2026-10-10T10:00");
    await expect
      .poll(() => new URL(page.url()).searchParams.get("as_of"))
      .toBe("2026-10-10T10:00:00Z");

    await drawer.getByRole("link", { name: "Close", exact: true }).click();
    await expectPath(page, `/audit/transactions/${transactionId}`);
    await expect(page.getByTestId("transaction-change-row").first()).toBeVisible();
    await expectNoHorizontalOverflow(page);
  });

  test("Timeline correlation filter applies within the selected time window", async ({
    page,
  }) => {
    await page.goto("/audit");
    await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
    await expectPath(page, "/audit/timeline");
    await expectLiveViewConnected(page);

    const form = page.locator("#timeline-filters");
    await form.getByLabel("From (UTC)", { exact: true }).fill("2020-01-01T00:00");
    await form.getByLabel("To (UTC)", { exact: true }).fill("2099-01-01T00:00");
    const more = await openTimelineMoreFilters(form);
    const requestId = more.locator("#filter-correlation-id");
    await requestId.fill(closeCorrelation);
    await form.getByRole("button", { name: "Apply", exact: true }).click();

    await expect
      .poll(() => new URL(page.url()).searchParams.get("from"))
      .toBe("2020-01-01T00:00");
    await expect
      .poll(() => new URL(page.url()).searchParams.get("to"))
      .toBe("2099-01-01T00:00");
    await expect
      .poll(() => new URL(page.url()).searchParams.get("correlation_id"))
      .toBe(closeCorrelation);
    await expect(requestId).toHaveValue(closeCorrelation);
    await expect(requestId).toBeVisible();
    await expect(page.locator(".tl-filter-summary")).toContainText(closeCorrelation);
    await expect(page.getByTestId("timeline-row").filter({ hasText: rowTable }).first()).toBeVisible();

    // Correlation-only URLs span all dates, which matters when a request and
    // its async work are separated in time. Keep that distinct from the
    // explicit date window applied above.
    await page.goto(`/audit?correlation_id=${encodeURIComponent(closeCorrelation)}`);
    await expect(page).toHaveURL(/\/audit\/timeline\?correlation_id=/);
    await expectLiveViewConnected(page);
    const allDatesUrl = new URL(page.url());
    expect(allDatesUrl.searchParams.get("correlation_id")).toBe(closeCorrelation);
    expect(allDatesUrl.searchParams.has("from")).toBe(false);
    expect(allDatesUrl.searchParams.has("to")).toBe(false);
    await expect(page.locator(".tl-filter-summary")).toContainText("Active filters");
    await expect(page.locator(".tl-filter-summary")).toContainText(closeCorrelation);
    await expect(page.getByTestId("timeline-row").filter({ hasText: rowTable }).first()).toBeVisible();
    await expectNoHorizontalOverflow(page);
  });

  test("filtered Timeline context carries into Exports", async ({
    page,
  }) => {
    await page.goto(
      `/audit/timeline?table=${encodeURIComponent(rowTable)}&correlation_id=${encodeURIComponent(
        closeCorrelation,
      )}`,
    );
    await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
    await expectLiveViewConnected(page);

    const more = page.locator("#timeline-filters .tl-timeline-more-filters");
    await expect(more.getByLabel("Request or job ID", { exact: true })).toHaveValue(closeCorrelation);
    await expect(more.getByLabel("Request or job ID", { exact: true })).toBeVisible();

    await page.getByRole("button", { name: "Search tools", exact: true }).click();
    const tools = page.getByRole("dialog", { name: "Search tools" });
    await expect(tools).toBeVisible();

    const carry = tools.getByRole("link", { name: "Carry to Exports" });
    await expect(carry).toBeVisible();
    await expect(carry).toHaveAttribute("href", /\/audit\/exports\?/);
    await carry.click();

    await expectPath(page, "/audit/exports");
    const url = new URL(page.url());
    expect(url.searchParams.get("table")).toBe(rowTable);
    expect(url.searchParams.get("correlation_id")).toBe(closeCorrelation);

    const context = page.getByTestId("timeline-export-context");
    await expect(context).toBeVisible();
    await expect(context.getByText("Timeline export context")).toBeVisible();
    await expect(context.locator("dt", { hasText: "table" })).toBeVisible();
    await expect(
      context.locator("dd", { hasText: rowTable }).locator(".tl-secondary-ref"),
    ).toHaveAttribute("data-tl-copy", rowTable);
    await expect(context.locator("dt", { hasText: "correlation_id" })).toBeVisible();
    await expect(
      context.locator("dd", { hasText: closeCorrelation }).locator(".tl-secondary-ref"),
    ).toHaveAttribute("data-tl-copy", closeCorrelation);
    await expect(context.locator("dt", { hasText: "source" })).toHaveCount(0);
    await expect(context.locator("dt", { hasText: "subject_ref_json" })).toHaveCount(0);
    await expectNoHorizontalOverflow(page);
  });

  test("filtered Evidence context carries into Exports", async ({
    page,
  }) => {
    await page.goto("/audit/evidence");
    await expectLiveViewConnected(page);

    const historyUrl = new URL("/audit/evidence", page.url());
    historyUrl.searchParams.set("subject", "export_delivery");
    historyUrl.searchParams.set("subject_ref_json", JSON.stringify({ export_id: "acme-4521-close", format: "csv" }));
    historyUrl.searchParams.set("mode", "history");
    await page.goto(historyUrl.toString());
    await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
    expect(historyUrl.searchParams.get("mode")).toBe("history");
    expect(historyUrl.searchParams.get("subject")).toBe("export_delivery");
    expect(historyUrl.searchParams.get("subject_ref_json")).toBe(
      JSON.stringify({ export_id: "acme-4521-close", format: "csv" }),
    );

    const historyResponse = await page.context().request.get(historyUrl.toString());
    expect(historyResponse.status()).toBe(200);
    const historyHtml = await historyResponse.text();
    expect(historyHtml).toContain("All results");
    const carryLink = historyHtml.match(
      /<a\b[^>]*href="([^"]*\/audit\/exports\?[^"]+)"[^>]*>[\s\S]*?Carry to Exports[\s\S]*?<\/a>/,
    );
    expect(carryLink).not.toBeNull();
    const carryUrl = new URL(carryLink![1]!.replaceAll("&amp;", "&"), historyUrl);
    expect(carryUrl.pathname).toBe("/audit/exports");
    expect(carryUrl.searchParams.get("source")).toBe("evidence");
    expect(carryUrl.searchParams.get("mode")).toBe("history");
    expect(carryUrl.searchParams.get("subject")).toBe("export_delivery");
    expect(carryUrl.searchParams.get("subject_ref_json")).toBe(
      JSON.stringify({ export_id: "acme-4521-close", format: "csv" }),
    );

    const exportResponse = await page.context().request.get(carryUrl.toString());
    expect(exportResponse.status()).toBe(200);
    const exportHtml = await exportResponse.text();
    expect(exportHtml).toContain('data-testid="evidence-export-context"');
    expect(exportHtml).toContain("From Results");
    expect(exportHtml).toContain("acme-4521-close");
  });
});


test("Phase251 retained-context recovery", async ({ page }) => {
  await installControlledClipboard(page);
  await login(page);
  const seeded = await seedPaths(page);
  const message = "Some Timeline filters could not be restored. Return to Timeline to choose filters before continuing.";
  const transactionPath = new URL(seeded.transaction, page.url()).pathname;
  const drawerPath = new URL(seeded.drawer, page.url()).pathname;
  for (const path of [transactionPath, seeded.row, drawerPath]) {
    await page.goto(`${path}?origin=timeline&unsupported_only=private-value`);
    await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
    await expectLiveViewConnected(page);
    const notice = page.getByTestId("timeline-context-loss");
    await expect(notice).toBeVisible();
    await expect(notice).toHaveText(message);
    const drawer = page.getByTestId("row-history-drawer");
    if (await drawer.isVisible()) {
      const close = drawer.getByRole("link", { name: "Close", exact: true });
      await close.focus();
      await page.evaluate("new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve)))");
      await expect(close).toBeFocused();
      expect(await page.evaluate(() => (window as any).__phase251CopyCounter.installed)).toBe(true);
      await page.keyboard.press("Enter");
    } else {
      await page.getByRole("navigation", { name: "Breadcrumb", exact: true }).getByRole("link", { name: "Timeline", exact: true }).click();
    }
    const recoveryPath = path === drawerPath ? transactionPath : "/audit/timeline";
    await expect.poll(() => new URL(page.url()).pathname).toBe(recoveryPath);
    expect(new URL(page.url()).searchParams.has("unsupported_only")).toBe(false);
    if (recoveryPath === transactionPath) {
      await page.getByRole("navigation", { name: "Breadcrumb", exact: true }).getByRole("link", { name: "Timeline", exact: true }).click();
      await expect.poll(() => new URL(page.url()).pathname).toBe("/audit/timeline");
    }
  }

  await page.goto(investigationSearch());
  await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
  await expectLiveViewConnected(page);
  const expected = [...new URL(page.url()).searchParams.entries()];
  await page.getByTestId("timeline-row").first().getByTestId("transaction-link").click();
  // Wait for the transaction view to join before the Row history patch link. A click
  // after the socket opens but before the join makes LiveView reload this page.
  await expect(page.getByTestId("transaction-change-row").first()).toBeVisible();
  await expectLiveViewConnected(page);
  await expect(page.getByTestId("timeline-context-loss")).toHaveCount(0);
  await page.getByTestId("transaction-change-row").filter({ hasText: rowTable }).getByTestId("row-history-link").first().click();
  await expect(page.getByTestId("row-history-drawer")).toBeVisible();
  await expect(page.getByTestId("timeline-context-loss")).toHaveCount(0);
  await page.getByTestId("row-history-drawer").getByRole("link", { name: "Close", exact: true }).click();
  const timelineReturn = page.getByRole("navigation", { name: "Breadcrumb", exact: true }).getByRole("link", { name: "Timeline", exact: true });
  const returnHref = await timelineReturn.getAttribute("href");
  expect(returnHref).toBeTruthy();
  expect([...new URL(returnHref!, page.url()).searchParams.entries()]).toEqual(expected);
  await timelineReturn.click();
  await expect.poll(() => new URL(page.url()).pathname).toBe("/audit/timeline");
  expect([...new URL(page.url()).searchParams.entries()]).toEqual(expected);
  await expectNoHorizontalOverflow(page);
  expect(await page.evaluate(() => (window as any).__phase251CopyCounter.count)).toBe(0);
});


test("Phase251 standalone snapshot intent", async ({ page }) => {
  await installControlledClipboard(page);
  await login(page);
  const seeded = await seedPaths(page);
  const path = new URL(seeded.row, page.url()).pathname;
  const retained = "origin=timeline&from=&table=tickets";
  for (const value of ["not-a-date", "2026-02-30T12:00:00Z"]) {
    await page.goto(`${path}?${retained}&as_of=${encodeURIComponent(value)}`);
    await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
    await expectLiveViewConnected(page);
    const drawer = page.getByTestId("row-history-drawer");
    await expect(drawer.getByRole("alert")).toContainText("This snapshot time is invalid. Enter a valid date and time, or clear the field to view the latest snapshot.");
    await expect(drawer.getByRole("heading", { name: /^Snapshot as of/ })).toHaveCount(0);
    await expect(drawer.getByRole("link", { name: "Close", exact: true })).toBeFocused();
    const latest = drawer.getByRole("link", { name: "View latest snapshot", exact: true });
    expect(new URL((await latest.getAttribute("href"))!, page.url()).searchParams.get("from")).toBe("");
    await latest.click();
    await expect.poll(() => new URL(page.url()).searchParams.has("as_of")).toBe(false);
    await expect(drawer.getByRole("heading", { name: /^Snapshot as of/ })).toBeVisible();
  }
  await page.goto(`${path}?${retained}&as_of=2026-05-26T16%3A30%3A00%2B02%3A00`);
  await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
  await expectLiveViewConnected(page);
  let drawer = page.getByTestId("row-history-drawer");
  await expect(drawer.getByRole("heading", { name: /^Snapshot as of/ }).locator("time")).toHaveAttribute("datetime", "2026-05-26T14:30:00Z");
  await page.reload();
  await expectLiveViewConnected(page);
  drawer = page.getByTestId("row-history-drawer");
  await drawer.getByLabel("View snapshot at", { exact: true }).fill("");
  await expect.poll(() => new URL(page.url()).searchParams.has("as_of")).toBe(false);
  expect(new URL(page.url()).searchParams.get("from")).toBe("");
  expect(new URL(page.url()).searchParams.get("table")).toBe("tickets");
  await expect(drawer.getByRole("heading", { name: /^Snapshot as of/ })).toBeVisible();
  await expectNoHorizontalOverflow(page);
  expect(await page.evaluate(() => (window as any).__phase251CopyCounter.count)).toBe(0);
});


test("Phase251 transaction snapshot intent", async ({ page }) => {
  await installControlledClipboard(page);
  await login(page);
  const seeded = await seedPaths(page);
  const path = new URL(seeded.drawer, page.url()).pathname;
  const transaction = new URL(seeded.transaction, page.url()).pathname;
  await page.goto(`${path}?origin=timeline&from=&table=tickets&as_of=not-a-date`);
  await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
  await expectLiveViewConnected(page);
  const drawer = page.getByTestId("row-history-drawer");
  await expect(drawer.getByRole("alert")).toContainText("This snapshot time is invalid.");
  await expect(drawer.getByRole("heading", { name: /^Snapshot as of/ })).toHaveCount(0);
  await drawer.getByRole("link", { name: "View latest snapshot", exact: true }).click();
  await expect.poll(() => new URL(page.url()).searchParams.has("as_of")).toBe(false);
  await drawer.getByLabel("View snapshot at", { exact: true }).fill("2026-05-26T14:30");
  await expect.poll(() => new URL(page.url()).searchParams.get("as_of")).toBe("2026-05-26T14:30:00Z");
  const close = drawer.getByRole("link", { name: "Close", exact: true });
  await close.focus();
  await page.evaluate("new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve)))");
  await expect(close).toBeFocused();
  await page.keyboard.press("Enter");
  await expect.poll(() => new URL(page.url()).pathname).toBe(transaction);
  expect(new URL(page.url()).searchParams.get("from")).toBe("");
  expect(new URL(page.url()).searchParams.get("table")).toBe("tickets");
  expect(new URL(page.url()).searchParams.has("as_of")).toBe(false);
  await page.getByRole("navigation", { name: "Breadcrumb", exact: true }).getByRole("link", { name: "Timeline", exact: true }).click();
  await expect.poll(() => new URL(page.url()).pathname).toBe("/audit/timeline");
  expect(new URL(page.url()).searchParams.get("from")).toBe("");
  expect(new URL(page.url()).searchParams.get("table")).toBe("tickets");
  await expectNoHorizontalOverflow(page);
  expect(await page.evaluate(() => (window as any).__phase251CopyCounter.count)).toBe(0);
});


test("Phase251 narrow history close control", async ({ page }) => {
  await page.setViewportSize({ width: 375, height: 900 });
  await installControlledClipboard(page);
  await login(page);
  const seeded = await seedPaths(page);
  await page.goto(seeded.row + "?as_of=not-a-date");
  await expectLiveViewConnected(page);
  await page.evaluate(() => document.fonts.ready);
  const close = page.getByTestId("row-history-drawer").getByRole("link", { name: "Close", exact: true });
  const textLines = await close.evaluate((element) => {
    const text = Array.from(element.childNodes).find((node) => node.nodeType === Node.TEXT_NODE && node.textContent?.trim() === "Close");
    if (!text) throw new Error("Close label text is missing");
    const range = document.createRange();
    range.selectNodeContents(text);
    return Array.from(range.getClientRects()).filter((rect) => rect.width > 0 && rect.height > 0).length;
  });
  expect(textLines).toBe(1);
  await close.focus();
  await page.evaluate("new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve)))");
  await expect(close).toBeFocused();
  await page.keyboard.press("Enter");
  await expectPath(page, "/audit/timeline");
  expect(await page.evaluate(() => (window as any).__phase251CopyCounter.count)).toBe(0);
});
