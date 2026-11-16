import { installControlledClipboard } from "../support/operator-browser-evidence.js";
import { expect, Page, test } from "@playwright/test";
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { resolve } from "node:path";

test.beforeEach(async ({ page }) => {
  if (process.env.THREADLINE_PHASE253_CONTROLLED_CLIPBOARD === "1") await installControlledClipboard(page);
});

const storybookIndexPath = "/dev/storybook";
const representativeStories = [
  { category: "foundation", path: "/dev/storybook/foundations/index", marker: "Foundation rules" },
  { category: "primitive", path: "/dev/storybook/primitives/button", marker: "Primitive variation groups" },
  { category: "form", path: "/dev/storybook/forms/field", marker: "Form variation groups" },
  { category: "state", path: "/dev/storybook/states/data_state", marker: "Data-state variation groups" },
  { category: "overlay", path: "/dev/storybook/overlays/modal", marker: "Overlay and disclosure contracts" },
  { category: "data display", path: "/dev/storybook/data_display/data_table", marker: "Data Display contracts" },
  { category: "group", path: "/dev/storybook/groups/operator_groups", marker: "Recurring operator groups" },
  { category: "pattern", path: "/dev/storybook/patterns/operator_patterns", marker: "Small operator patterns" },
  { category: "operations export", path: "/dev/storybook/operations/exports", marker: "Static Operations Export" },
  { category: "operations retention", path: "/dev/storybook/operations/retention", marker: "Static Operations Retention" },
];
const viewportWidths = [320, 375, 768];

async function expectNoHorizontalOverflow(page: Page) {
  const overflow = await page.evaluate(() => {
    const root = document.documentElement;
    return root.scrollWidth - root.clientWidth;
  });

  expect(overflow).toBeLessThanOrEqual(1);
}

async function expectThreadlinePreview(page: Page, marker: string) {
  const preview = page.locator(".threadline-ui[data-tl-theme]").first();

  await expect(preview).toBeVisible();
  await expect(preview).toHaveAttribute("data-tl-theme", /^(dark|light|system)$/);
  await expect(preview).toContainText(marker);
  await expectNoHorizontalOverflow(page);
}

test.describe("operator Storybook maintainer lane", () => {
  test("light/system Playwright lane includes only the bounded Storybook smoke", () => {
    const config = readFileSync(resolve(process.cwd(), "playwright.config.ts"), "utf8");

    expect(config).toContain("desktop-chromium-light");
    expect(config).toContain("operator-storybook\\.spec\\.ts");
    expect(config).not.toContain("operator-.*\\.spec\\.ts");
  });

  test("renders the Storybook index with local assets and Threadline framing", async ({
    page,
  }) => {
    await page.goto(storybookIndexPath);

    await expect(page).toHaveURL(/\/dev\/storybook/);
    await expect(page.locator("body")).toContainText(/Storybook|Threadline/i);
    await expect(
      page.locator(
        '[href*="/dev/storybook/assets"], [src*="/dev/storybook/assets"]',
      ).first(),
    ).toBeAttached();
  });

  for (const story of representativeStories) {
    test(`renders the representative ${story.category} story`, async ({
      page,
    }) => {
      await page.goto(story.path);

      await expectThreadlinePreview(page, story.marker);
    });
  }

  for (const width of viewportWidths) {
    test(`keeps representative stories within the ${width}px viewport`, async ({
      page,
    }) => {
      await page.setViewportSize({ width, height: 900 });

      for (const story of representativeStories) {
        await page.goto(story.path);
        await expectThreadlinePreview(page, story.marker);
      }
    });
  }

  test("Acme #4521 transaction preview uses full Storybook content width at the shell breakpoint", async ({
    page,
  }, testInfo) => {
    const storyPath = "/dev/storybook/patterns/acme_4521_transaction";
    const preview = page.locator('[data-threadline-storybook-preview="true"]');
    const responsiveContentSelectors = [
      ".tl-page__title",
      ".tl-page__lede",
      ".tl-detail-header__title",
      ".tl-detail-header__meta .tl-kv__row",
      ".tl-change__op",
      ".tl-change__table",
      ".tl-kv__key",
      ".tl-diff__axis-label",
      ".tl-value",
      ".tl-secondary-ref",
    ];

    await page.setViewportSize({ width: 320, height: 900 });
    await page.goto(storyPath);
    await expect(preview).toBeVisible();
    await expect(preview.locator(".tl-page__title")).toHaveText("Acme #4521 Support investigation");
    await expect(preview.locator(".tl-page__lede")).toHaveText("Transaction · populated ordinary fixture");
    await expect(preview.getByRole("heading", { name: "Audit Transaction", exact: true })).toHaveText("Audit Transaction");
    const metadata = preview.locator(".tl-detail-header__meta .tl-kv__row");
    await expect(metadata).toHaveCount(4);
    for (const [label, value] of [
      ["Ticket", "Acme #4521"],
      ["Audit Action", "ticket_replied_and_closed"],
      ["Actor", "closer@acme.example.com"],
      ["Correlation", "walk-acme-4521-close"],
    ] as const) {
      const term = metadata.locator("dt").filter({ hasText: new RegExp(`^${label}$`) });
      await expect(term).toHaveCount(1);
      const row = term.locator("xpath=..");
      await expect(row).toHaveCount(1);
      await expect(row.locator("dt")).toHaveText(label);
      await expect(row.locator("dd")).toContainText(value);
    }
    const replyChange = preview.locator(".tl-change").filter({ hasText: "ticket_replies" });
    const ticketChange = preview.locator(".tl-change").filter({ hasText: "tickets" });
    await expect(preview.locator(".tl-change")).toHaveCount(2);
    await expect(replyChange.locator(".tl-change__op")).toHaveText("INSERT");
    await expect(ticketChange.locator(".tl-change__op")).toHaveText("UPDATE");
    for (const field of ["body", "internal_note_body"]) {
      const key = replyChange.locator(".tl-kv__row dt").filter({ hasText: new RegExp(`^${field}$`) });
      const row = key.locator("xpath=..");
      await expect(row).toHaveCount(1);
      await expect(row).toContainText("Before");
      await expect(row).toContainText("After");
    }
    await expect(replyChange).toContainText("Thanks — we're closing this out.");
    await expect(replyChange).toContainText("[REDACTED]");
    const statusKey = ticketChange.locator(".tl-kv__row dt").filter({ hasText: /^status$/ });
    const statusRow = statusKey.locator("xpath=..");
    await expect(statusRow).toContainText("Before");
    await expect(statusRow).toContainText("After");
    await expect(statusRow).toContainText("open");
    await expect(statusRow).toContainText("closed");

    const measurements = [];

    for (const width of [320, 767, 768, 769]) {
      await page.setViewportSize({ width, height: 900 });

      for (const selector of responsiveContentSelectors) {
        const elements = preview.locator(selector);
        const count = await elements.count();
        expect.soft(
          count,
          `VISUAL BASELINE [storybook 4521 responsive content presence] ${selector} must be represented at ${width}px`,
        ).toBeGreaterThan(0);

        for (let index = 0; index < count; index += 1) {
          await expect.soft(
            elements.nth(index),
            `VISUAL BASELINE [storybook 4521 responsive content visibility] ${selector} #${index + 1} must be visible at ${width}px`,
          ).toBeVisible();
        }
      }

      const measurement = await preview.evaluate((root, { viewportWidth, targetSelectors }) => {
        const rect = (element: Element) => {
          const bounds = element.getBoundingClientRect();
          return {
            x: bounds.x,
            y: bounds.y,
            width: bounds.width,
            height: bounds.height,
            top: bounds.top,
            right: bounds.right,
            bottom: bounds.bottom,
            left: bounds.left,
          };
        };
        const isClipping = (value: string) =>
          ["auto", "clip", "hidden", "scroll"].includes(value);
        const container = root.querySelector<HTMLElement>(
          ':scope > [data-threadline-preview-container="true"]',
        );
        const rootRect = root.getBoundingClientRect();
        const rootStyle = getComputedStyle(root);
        const borderLeft = Number.parseFloat(rootStyle.borderLeftWidth) || 0;
        const borderRight = Number.parseFloat(rootStyle.borderRightWidth) || 0;
        const paddingLeft = Number.parseFloat(rootStyle.paddingLeft) || 0;
        const paddingRight = Number.parseFloat(rootStyle.paddingRight) || 0;
        const contentLeft = rootRect.left + borderLeft + paddingLeft;
        const contentRight = rootRect.right - borderRight - paddingRight;
        const contentWidth = root.clientWidth - paddingLeft - paddingRight;
        const containerRect = container?.getBoundingClientRect();
        const containerStyle = container ? getComputedStyle(container) : null;
        const contentTargets = targetSelectors.flatMap((selector) =>
          Array.from(root.querySelectorAll<HTMLElement>(selector)).map((element) => {
            const style = getComputedStyle(element);
            const range = document.createRange();
            range.selectNodeContents(element);
            const textRects = Array.from(range.getClientRects()).map((textRect) => ({
              x: textRect.x,
              y: textRect.y,
              width: textRect.width,
              height: textRect.height,
              top: textRect.top,
              right: textRect.right,
              bottom: textRect.bottom,
              left: textRect.left,
            }));
            const clippingAncestors = [];

            for (let ancestor: HTMLElement | null = element; ancestor && root.contains(ancestor); ancestor = ancestor.parentElement) {
              const ancestorStyle = getComputedStyle(ancestor);
              const clipsX = isClipping(ancestorStyle.overflowX);
              // The story may scroll vertically; that is not clipped content.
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
              selector: targetSelectors.find((targetSelector) => element.matches(targetSelector)),
              text: (element.textContent ?? "").trim().replace(/\s+/g, " "),
              textRects,
            };
          }),
        );
        const documentRoot = document.documentElement;

        return {
          route: "/dev/storybook/patterns/acme_4521_transaction",
          viewportWidth,
          root: {
            rect: {
              x: rootRect.x,
              y: rootRect.y,
              width: rootRect.width,
              height: rootRect.height,
              left: rootRect.left,
              right: rootRect.right,
            },
            clientWidth: root.clientWidth,
            scrollWidth: root.scrollWidth,
            contentWidth,
            contentLeft,
            contentRight,
            display: rootStyle.display,
            gridTemplateColumns: rootStyle.gridTemplateColumns,
            gridTemplateRows: rootStyle.gridTemplateRows,
          },
          container: container && containerRect && containerStyle
            ? {
                rect: {
                  x: containerRect.x,
                  y: containerRect.y,
                  width: containerRect.width,
                  height: containerRect.height,
                  left: containerRect.left,
                  right: containerRect.right,
                },
                clientWidth: container.clientWidth,
                scrollWidth: container.scrollWidth,
                gridColumn: containerStyle.gridColumn,
                gridRow: containerStyle.gridRow,
                display: containerStyle.display,
              }
            : null,
          document: {
            clientWidth: documentRoot.clientWidth,
            scrollWidth: documentRoot.scrollWidth,
            horizontalOverflow: documentRoot.scrollWidth - documentRoot.clientWidth,
          },
          contentTargets,
          availableContentWidth: contentWidth,
          expectedContentBounds: { left: contentLeft, right: contentRight },
        };
      }, { viewportWidth: width, targetSelectors: responsiveContentSelectors });

      measurements.push(measurement);
    }

    const proofDirectory = resolve(process.cwd(), "../tmp/phase-255");
    const runLabel = process.env.THREADLINE_PHASE255_GEOMETRY_RUN ?? "unlabeled";
    const diagnostics = {
      test: testInfo.title,
      sourceRevision: process.env.THREADLINE_PHASE255_SOURCE_REVISION ?? null,
      route: storyPath,
      measurements,
    };
    const diagnosticsPath = resolve(proofDirectory, `storybook-geometry-${runLabel}.json`);

    mkdirSync(proofDirectory, { recursive: true });
    writeFileSync(diagnosticsPath, `${JSON.stringify(diagnostics, null, 2)}\n`);
    await testInfo.attach(`storybook-geometry-${runLabel}`, {
      body: Buffer.from(`${JSON.stringify(diagnostics, null, 2)}\n`),
      contentType: "application/json",
    });

    for (const measurement of measurements) {
      const context = JSON.stringify(measurement);

      if (!measurement.container) {
        expect(measurement.container, context).not.toBeNull();
        continue;
      }

      expect(Number.isFinite(measurement.container.rect.width), context).toBe(true);
      expect(measurement.contentTargets.length, context).toBeGreaterThan(0);
      expect(Number.isFinite(measurement.document.horizontalOverflow), context).toBe(true);
      expect.soft(
        Math.abs(measurement.container.rect.width - measurement.availableContentWidth),
        `VISUAL BASELINE [storybook 4521 content width] preview container width must match available content width within 2px at ${measurement.viewportWidth}px: ${context}`,
      ).toBeLessThanOrEqual(2);
      expect.soft(
        measurement.container.rect.left,
        `VISUAL BASELINE [storybook 4521 content bounds] preview container must remain inside the root content at ${measurement.viewportWidth}px: ${context}`,
      ).toBeGreaterThanOrEqual(measurement.expectedContentBounds.left - 2);
      expect.soft(
        measurement.container.rect.right,
        `VISUAL BASELINE [storybook 4521 content bounds] preview container must remain inside the root content at ${measurement.viewportWidth}px: ${context}`,
      ).toBeLessThanOrEqual(measurement.expectedContentBounds.right + 2);
      expect.soft(
        measurement.container.scrollWidth,
        `VISUAL BASELINE [storybook 4521 inner content] preview contents must fit inside their container at ${measurement.viewportWidth}px: ${context}`,
      ).toBeLessThanOrEqual(measurement.container.clientWidth + 2);
      expect.soft(
        measurement.document.horizontalOverflow,
        `VISUAL BASELINE [storybook 4521 document overflow] must stay within 1px at ${measurement.viewportWidth}px: ${context}`,
      ).toBeLessThanOrEqual(1);
      for (const target of measurement.contentTargets) {
        expect.soft(
          target.textRects.length,
          `VISUAL BASELINE [storybook 4521 responsive text layout] ${target.selector} text must have a rendered line box at ${measurement.viewportWidth}px: ${JSON.stringify(target)}`,
        ).toBeGreaterThan(0);
        expect.soft(
          target.clippingAncestors,
          `VISUAL BASELINE [storybook 4521 text clipping] at ${measurement.viewportWidth}px: ${JSON.stringify(target)}`,
        ).toEqual([]);
      }
    }
  });
});
