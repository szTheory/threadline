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

    await page.setViewportSize({ width: 767, height: 900 });
    await page.goto(storyPath);
    await expect(preview).toBeVisible();
    await expect(preview).toContainText("Acme #4521 Support investigation");

    const measurements = [];

    for (const width of [767, 768, 769]) {
      await page.setViewportSize({ width, height: 900 });

      const measurement = await preview.evaluate((root, viewportWidth) => {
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
          availableContentWidth: contentWidth,
          expectedContentBounds: { left: contentLeft, right: contentRight },
        };
      }, width);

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

      expect(
        Math.abs(measurement.container.rect.width - measurement.availableContentWidth),
        `preview container width must match available content width within 2px at ${measurement.viewportWidth}px: ${context}`,
      ).toBeLessThanOrEqual(2);
      expect(
        measurement.container.rect.left,
        `preview container must remain inside the root content at ${measurement.viewportWidth}px: ${context}`,
      ).toBeGreaterThanOrEqual(measurement.expectedContentBounds.left - 2);
      expect(
        measurement.container.rect.right,
        `preview container must remain inside the root content at ${measurement.viewportWidth}px: ${context}`,
      ).toBeLessThanOrEqual(measurement.expectedContentBounds.right + 2);
      expect(
        measurement.container.scrollWidth,
        `preview contents must fit inside their container at ${measurement.viewportWidth}px: ${context}`,
      ).toBeLessThanOrEqual(measurement.container.clientWidth + 2);
    }
  });
});
