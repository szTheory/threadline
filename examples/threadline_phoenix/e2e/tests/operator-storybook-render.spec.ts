import { expect, Page, test } from "@playwright/test";
import { readdirSync } from "node:fs";
import { join, relative, resolve, sep } from "node:path";

// Every story file on disk opens at phone width, in light and in dark, with each
// of its states pressed, without a render error or a sideways scroll (CAT-05),
// and no preview shows a word the glossary keeps from operators (SWP-02).
// Each story as loaded is also resized to the smallest phones and to a wide
// screen, still on the phone profile, and must fit with its preview in view.
// The list is read from disk, so there is nothing to register when a story is
// added. Runs on mobile-chromium only; see playwright.config.ts.

const phone = { width: 390, height: 844 };
const resizedWidths = [320, 375, 1280];

test.use({ viewport: phone });

const storybookRoot = resolve(process.cwd(), "../storybook");
const previewRoot = ".threadline-ui[data-tl-theme]";
const liveRoot = "[data-phx-main][data-phx-session]";
const storyPane = "#psb-live-container";
const storyHeader = "body.psb > [data-phx-main] > header.psb";

// These four render a written guide and no product preview.
const storiesWithoutPreview = new Set([
  "components/guides/actions_display_page",
  "components/guides/data_display",
  "components/guides/forms",
  "components/guides/overlays",
]);

function storyFiles(directory: string): string[] {
  return readdirSync(directory, { withFileTypes: true }).flatMap((entry) => {
    const path = join(directory, entry.name);
    if (entry.isDirectory()) return storyFiles(path);
    return entry.name.endsWith(".story.exs") ? [path] : [];
  });
}

const stories = storyFiles(storybookRoot)
  .map((path) => relative(storybookRoot, path).split(sep).join("/").replace(/\.story\.exs$/, ""))
  .sort();

function collectErrors(page: Page): string[] {
  const errors: string[] = [];
  page.on("pageerror", (error) => errors.push(`page error: ${error.message}`));
  page.on("console", (message) => {
    if (message.type() === "error") errors.push(`console error: ${message.text()}`);
  });
  return errors;
}

async function openStory(page: Page, story: string) {
  const path = `/dev/storybook/${story}`;
  const response = await page.goto(path);
  expect(response?.status(), `${story}: response status`).toBe(200);
  expect(new URL(page.url()).pathname, `${story}: served path`).toBe(path);
  await expect(page.locator(`${liveRoot}.phx-connected`), `${story}: LiveView connected`).toBeAttached();
  if (!storiesWithoutPreview.has(story)) {
    await expect(page.locator(previewRoot).first(), `${story}: preview root`).toBeAttached();
  }
}

// Some stories draw a lifecycle class such as phx-error on a sample wrapper, so
// only the real LiveView root (the one with a session) counts as broken.
function pageFindings(page: Page): Promise<string[]> {
  return page.evaluate(
    ({ previewRoot, liveRoot, storyPane, storyHeader }) => {
      const describe = (element: Element) => {
        const classes = [...element.classList].slice(0, 3).join(".");
        return `${element.tagName.toLowerCase()}${element.id ? `#${element.id}` : ""}${classes ? `.${classes}` : ""}`;
      };
      // Content inside its own scroll or clip box does not widen its container.
      const contained = (element: Element, container: Element) => {
        for (let parent = element.parentElement; parent && parent !== container; parent = parent.parentElement) {
          if (getComputedStyle(parent).overflowX !== "visible") return true;
        }
        return false;
      };
      const widestPast = (container: Element, limit: number) => {
        let widest: Element | null = null;
        let right = limit + 1;
        for (const element of container.querySelectorAll("*")) {
          const box = element.getBoundingClientRect();
          if (box.width > 0 && box.right > right && !contained(element, container)) {
            widest = element;
            right = box.right;
          }
        }
        return widest ? `widest: ${describe(widest)} ends ${Math.round(right - limit)}px past the edge` : "widest: none found";
      };

      // The nearest ancestor that hides what sticks out of it. A scroll box is
      // not one: its content can still be reached.
      const clipper = (element: Element) => {
        for (let parent = element.parentElement; parent; parent = parent.parentElement) {
          const overflow = getComputedStyle(parent).overflowX;
          if (overflow === "auto" || overflow === "scroll") return null;
          if (overflow !== "visible") return parent;
        }
        return null;
      };

      const findings: string[] = [];
      if (document.querySelector(`${liveRoot}.phx-error`)) findings.push("the LiveView root carries phx-error");
      // Storybook hides what sticks out of its content pane, and its header is
      // fixed, so the document alone reports neither.
      for (const [name, pane] of [
        ["the document", document.documentElement],
        ["the Storybook content pane", document.querySelector(storyPane)],
        ["the Storybook header", document.querySelector(storyHeader)],
      ] as const) {
        if (!pane) {
          findings.push(`${name} is missing`);
          continue;
        }
        const excess = pane.scrollWidth - pane.clientWidth;
        if (excess > 1) {
          const edge = pane === document.documentElement ? pane.clientWidth : pane.getBoundingClientRect().right;
          const within = pane === document.documentElement ? document.body : pane;
          findings.push(`${name} is ${excess}px wider than the phone; ${widestPast(within, edge)}`);
        }
      }
      // All the text a preview holds that an operator can reach: collapsed and
      // other-width content too, plus the attributes read aloud or shown on
      // hover. Text is taken as written, not as CSS cases it.
      const operatorText = (root: Element) => {
        const walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT);
        const parts: string[] = [];
        for (let node = walker.nextNode(); node; node = walker.nextNode()) {
          if (!node.parentElement?.closest("style, script, template")) parts.push(node.textContent ?? "");
        }
        const labels = [...root.querySelectorAll("[aria-label], [title], [placeholder], [alt]")].flatMap((element) =>
          ["aria-label", "title", "placeholder", "alt"].map((name) => element.getAttribute(name) ?? ""),
        );
        return [parts.join(" "), ...labels].join(" | ").replace(/\s+/g, " ");
      };

      for (const preview of document.querySelectorAll(previewRoot)) {
        const text = operatorText(preview);
        // "Evidence" is matched by case, so lowercase command names in code
        // samples stay legal.
        for (const banned of [/Evidence/, /proof history/i]) {
          const found = banned.exec(text);
          if (found) {
            const around = text.slice(Math.max(0, found.index - 40), found.index + 60).trim();
            findings.push(`preview ${describe(preview)} shows "${found[0]}": ${around}`);
          }
        }
        // A preview pinned to one theme would be checked twice in that theme.
        const theme = preview.getAttribute("data-tl-theme");
        if (theme !== "storybook") {
          findings.push(`preview ${describe(preview)} is pinned to the ${theme} theme`);
        }
        const box = preview.getBoundingClientRect();
        const over = preview.scrollWidth - preview.clientWidth;
        if (over > 1) {
          findings.push(`preview ${describe(preview)} overflows by ${over}px; ${widestPast(preview, box.right)}`);
        }
        const hiddenBy = clipper(preview);
        const cut = hiddenBy ? box.right - hiddenBy.getBoundingClientRect().right : 0;
        if (hiddenBy && cut > 1) {
          findings.push(`preview ${describe(preview)} is cut off by ${Math.round(cut)}px inside ${describe(hiddenBy)}`);
        }
      }
      return findings;
    },
    { previewRoot, liveRoot, storyPane, storyHeader },
  );
}

// What the catalog spec asserts at each width: the layout viewport and the
// document stay as wide as the screen, and each preview in view sits inside it.
// A phone widens its layout viewport to hold what overflows.
function fitFindings(page: Page, expectsPreview: boolean): Promise<string[]> {
  return page.evaluate(
    ({ previewRoot, setWidth, expectsPreview }) => {
      const findings: string[] = [];
      const documentWidth = document.documentElement.clientWidth;
      if (window.innerWidth !== setWidth) {
        findings.push(`the layout viewport is ${window.innerWidth}px wide on a ${setWidth}px screen`);
      }
      const excess = document.documentElement.scrollWidth - documentWidth;
      if (excess > 0) findings.push(`the document is ${excess}px wider than the screen`);
      const shown = [...document.querySelectorAll<HTMLElement>(previewRoot)].filter((preview) => {
        const styles = getComputedStyle(preview);
        const box = preview.getBoundingClientRect();
        return styles.display !== "none" && styles.visibility !== "hidden" && box.width > 0 && box.height > 0;
      });
      if (expectsPreview && shown.length === 0) findings.push("no preview is in view");
      for (const preview of shown) {
        const box = preview.getBoundingClientRect();
        if (box.left < -1 || box.right > documentWidth + 1) {
          findings.push(`a preview reaches from ${Math.round(box.left)}px to ${Math.round(box.right)}px`);
        }
        if (!preview.dataset.tlTheme) findings.push("a preview has no product theme");
      }
      return findings;
    },
    { previewRoot, setWidth: page.viewportSize()!.width, expectsPreview },
  );
}

// The same class switch the Storybook theme menu makes, without a reload.
async function setTheme(page: Page, theme: "light" | "dark") {
  await page.evaluate((next) => {
    document.documentElement.classList.toggle("psb:dark", next === "dark");
    document.querySelector("#psb-colormode-dropdown")?.setAttribute("data-psb-selected-mode", next);
  }, theme);
}

test("the story directory yields stories", () => {
  expect(stories.length, `story files under ${storybookRoot}`).toBeGreaterThan(0);
});

test("the probes report an over-wide element and a console error", async ({ page }) => {
  const errors = collectErrors(page);
  await openStory(page, "components/actions/button");

  await page.evaluate((selector) => {
    const wide = document.createElement("div");
    wide.id = "render-check-probe";
    wide.style.width = "900px";
    wide.style.height = "1px";
    document.querySelector(selector)?.append(wide);
    console.error("render check probe");
  }, previewRoot);

  const inside = (await pageFindings(page)).join("\n");
  expect(inside).toMatch(/the Storybook content pane is .* wider than the phone/);
  expect(inside).toMatch(/preview .* overflows by .*render-check-probe/);
  await expect.poll(() => errors).toContain("console error: render check probe");

  // A preview that grows with its content is cut off instead of overflowing,
  // and anything outside the pane widens the document.
  await page.evaluate((selector) => {
    document.querySelector<HTMLElement>(selector)?.style.setProperty("min-width", "900px", "important");
    const wide = document.createElement("div");
    wide.style.width = "900px";
    wide.style.height = "1px";
    document.body.append(wide);
  }, previewRoot);

  const outside = (await pageFindings(page)).join("\n");
  expect(outside).toMatch(/preview .* is cut off by /);
  expect(outside).toMatch(/the document is .* wider than the phone/);

  const resized = (await fitFindings(page, true)).join("\n");
  expect(resized).toMatch(/the document is .* wider than the screen/);
  expect(resized).toMatch(/a preview reaches from /);
  await page.addStyleTag({ content: `${previewRoot} { display: none !important; }` });
  expect(await fitFindings(page, true)).toContain("no preview is in view");

  await page.evaluate((selector) => {
    const wide = document.createElement("div");
    wide.style.width = "900px";
    wide.style.height = "1px";
    document.querySelector(selector)?.append(wide);
  }, storyHeader);

  expect((await pageFindings(page)).join("\n")).toMatch(/the Storybook header is .* wider than the phone/);
});

test("the word probe reports banned words wherever a preview holds them", async ({ page }) => {
  await openStory(page, "components/actions/button");
  const findings = async (markup: string) => {
    await page.evaluate(
      ({ selector, markup }) => {
        const probe = document.createElement("div");
        probe.id = "word-check-probe";
        probe.innerHTML = markup;
        document.querySelector("#word-check-probe")?.remove();
        document.querySelector(selector)?.append(probe);
      },
      { selector: previewRoot, markup },
    );
    return (await pageFindings(page)).join("\n");
  };

  expect(await findings("<p>mix threadline.evidence.show</p><style>/* Evidence */</style>")).not.toMatch(/ shows "/);

  for (const markup of [
    '<p style="text-transform:uppercase">Evidence</p>',
    "<details><summary>More</summary>Evidence</details>",
    "<select><option>Evidence vault</option></select>",
    '<div aria-label="Evidence filters"></div>',
  ]) {
    expect(await findings(markup), markup).toMatch(/preview .* shows "Evidence"/);
  }

  expect(await findings("<p>Proof <strong>History</strong></p>")).toMatch(/preview .* shows "Proof History"/);
});

test("the theme switch changes a preview and a pinned preview is reported", async ({ page }) => {
  await openStory(page, "components/actions/button");
  const preview = page.locator(previewRoot).first();
  const colors = () => preview.evaluate((root) => `${getComputedStyle(root).color} ${getComputedStyle(root).backgroundColor}`);

  await setTheme(page, "light");
  const light = await colors();
  await setTheme(page, "dark");
  expect(await colors()).not.toBe(light);

  await preview.evaluate((root) => root.setAttribute("data-tl-theme", "dark"));
  expect((await pageFindings(page)).join("\n")).toMatch(/preview .* is pinned to the dark theme/);
});

for (const story of stories) {
  test(`${story} renders and fits a phone`, async ({ page }) => {
    const errors = collectErrors(page);
    const findings: string[] = [];
    await openStory(page, story);

    // Before any state is pressed, so each width sees the story as it loads.
    for (const theme of ["light", "dark"] as const) {
      await setTheme(page, theme);
      for (const width of resizedWidths) {
        await page.setViewportSize({ width, height: phone.height });
        const problems = [...errors.splice(0), ...(await fitFindings(page, !storiesWithoutPreview.has(story)))];
        findings.push(...problems.map((problem) => `${story} [${theme}, at ${width}px] ${problem}`));
      }
    }
    await page.setViewportSize(phone);

    for (const theme of ["light", "dark"] as const) {
      const inspect = async (state: string) => {
        const problems = [...errors.splice(0), ...(await pageFindings(page))];
        findings.push(...problems.map((problem) => `${story} [${theme}, ${state}] ${problem}`));
      };

      await setTheme(page, theme);
      await inspect("on load");

      const states = page.locator(".psb-state-nav button");
      for (let index = 0; index < (await states.count()); index += 1) {
        const state = states.nth(index);
        const label = (await state.innerText()).trim();
        await state.click();
        await expect(state).toHaveAttribute("aria-current", "true");
        await inspect(label);
      }
    }

    expect(findings, findings.join("\n")).toEqual([]);
  });
}
