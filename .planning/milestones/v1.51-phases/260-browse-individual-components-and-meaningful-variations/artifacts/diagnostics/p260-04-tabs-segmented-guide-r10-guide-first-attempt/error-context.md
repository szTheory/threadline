# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: operator-storybook.spec.ts >> operator Storybook maintainer lane >> Phase260 focused component guide (primitives/button)
- Location: tests/operator-storybook.spec.ts:3862:1

# Error details

```
Error: expect(locator).toContainText(expected) failed

Locator: locator('#psb-doc-next').first()
Timeout: 15000ms
- Expected substring  -  1
+ Received string     + 10

- Each link opens a focused production component story.
+
+     
+       The former primitive gallery combined unrelated controls and examples. Browse each production
+ component on its own page; meaningful states and labels have separate variation anchors there.
+ Actions: Button · Icon Button · Link
+ Display: Badge · Alert · Divider · Spinner · Avatar · Card · Stack · Cluster · Stat Tile · Reference · Key Value · Code Block
+ Page: Page Header · Pager · Toolbar · Detail Header · Tabs · Segmented Control
+ These are static component previews; they do not establish mounted host routing or behavior.
+     
+   

Call log:
  - Expect "toContainText" with timeout 15000ms
  - waiting for locator('#psb-doc-next').first()
    34 × locator resolved to <div id="psb-doc-next" class="psb:hidden psb:space-y-4 ">…</div>
       - unexpected value "
    
      The former primitive gallery combined unrelated controls and examples. Browse each production
component on its own page; meaningful states and labels have separate variation anchors there.
Actions: Button · Icon Button · Link
Display: Badge · Alert · Divider · Spinner · Avatar · Card · Stack · Cluster · Stat Tile · Reference · Key Value · Code Block
Page: Page Header · Pager · Toolbar · Detail Header · Tabs · Segmented Control
These are static component previews; they do not establish mounted host routing or behavior.
    
  "

```

```yaml
- paragraph: The former primitive gallery combined unrelated controls and examples. Browse each production component on its own page; meaningful states and labels have separate variation anchors there.
- paragraph:
  - text: "Actions:"
  - link "Button":
    - /url: /dev/storybook/components/actions/button
  - text: ·
  - link "Icon Button":
    - /url: /dev/storybook/components/actions/icon_button
  - text: ·
  - link "Link":
    - /url: /dev/storybook/components/actions/link
- paragraph:
  - text: "Display:"
  - link "Badge":
    - /url: /dev/storybook/components/display/badge
  - text: ·
  - link "Alert":
    - /url: /dev/storybook/components/display/alert
  - text: ·
  - link "Divider":
    - /url: /dev/storybook/components/display/divider
  - text: ·
  - link "Spinner":
    - /url: /dev/storybook/components/display/spinner
  - text: ·
  - link "Avatar":
    - /url: /dev/storybook/components/display/avatar
  - text: ·
  - link "Card":
    - /url: /dev/storybook/components/display/card
  - text: ·
  - link "Stack":
    - /url: /dev/storybook/components/display/stack
  - text: ·
  - link "Cluster":
    - /url: /dev/storybook/components/display/cluster
  - text: ·
  - link "Stat Tile":
    - /url: /dev/storybook/components/display/stat_tile
  - text: ·
  - link "Reference":
    - /url: /dev/storybook/components/display/ref
  - text: ·
  - link "Key Value":
    - /url: /dev/storybook/components/display/kv
  - text: ·
  - link "Code Block":
    - /url: /dev/storybook/components/display/code_block
- paragraph:
  - text: "Page:"
  - link "Page Header":
    - /url: /dev/storybook/components/page/page_header
  - text: ·
  - link "Pager":
    - /url: /dev/storybook/components/page/pager
  - text: ·
  - link "Toolbar":
    - /url: /dev/storybook/components/page/toolbar
  - text: ·
  - link "Detail Header":
    - /url: /dev/storybook/components/page/detail_header
  - text: ·
  - link "Tabs":
    - /url: /dev/storybook/components/page/tabs
  - text: ·
  - link "Segmented Control":
    - /url: /dev/storybook/components/page/segmented_control
- paragraph: These are static component previews; they do not establish mounted host routing or behavior.
```

# Test source

```ts
  517 |   { name: "empty", jobCount: 0, text: ["No export jobs"] },
  518 |   { name: "loading", jobCount: 0, text: ["Loading"] },
  519 |   { name: "error", jobCount: 0, text: ["Export history could not be loaded"] },
  520 |   { name: "denied", jobCount: 0, text: ["You do not have access to this audit data"] },
  521 |   { name: "partial", jobCount: 1, text: ["Completed", "File unavailable"] },
  522 |   { name: "zero", jobCount: 0, text: ["No export jobs"] },
  523 |   { name: "many", jobCount: 5, text: ["Completed", "Queued", "Running", "Failed"] },
  524 |   { name: "long_text", jobCount: 1, text: ["Failed", "Export failed."] },
  525 | ];
  526 | 
  527 | async function expectNoHorizontalOverflow(page: Page) {
  528 |   const overflow = await page.evaluate(() => {
  529 |     const root = document.documentElement;
  530 |     return root.scrollWidth - root.clientWidth;
  531 |   });
  532 | 
  533 |   expect(overflow).toBeLessThanOrEqual(1);
  534 | }
  535 | 
  536 | async function expectThreadlinePreview(page: Page, marker: string) {
  537 |   const preview = page.locator('[data-threadline-storybook-preview="true"]').first();
  538 | 
  539 |   await expect(preview).toBeVisible();
  540 |   await expect(preview).toHaveAttribute("data-tl-theme", /^(dark|light|system)$/);
  541 |   await expect(preview).toContainText(marker);
  542 |   await expectNoHorizontalOverflow(page);
  543 | }
  544 | 
  545 | async function inspectOverlayNativeDocumentation(page: Page, storyPath: keyof typeof overlayNativeDocumentation, requireBoundary: boolean) {
  546 |   const copy = overlayNativeDocumentation[storyPath];
  547 |   const purpose = page.getByText(copy.purpose, { exact: true });
  548 |   const docBody = page.locator("#psb-doc-next .psb-doc").first();
  549 |   const variationBlock = page.locator(".psb-variation-block").first();
  550 |   const variation = variationBlock.locator(".psb-variation-anchor-link");
  551 |   const note = variationBlock.locator(".psb-doc");
  552 |   const outsideThreadlineTheme = async (locator: Locator) =>
  553 |     (await locator.count()) === 1 && locator.evaluate((element) => element.closest(".threadline-ui") === null);
  554 | 
  555 |   if (requireBoundary) {
  556 |     const readMore = page.locator("#psb-read-more");
  557 |     await expect(readMore, "native component docs keep their expandable body in Storybook chrome").toBeVisible();
  558 |     await readMore.click();
  559 |     await expect(page.locator("#psb-doc-next")).toBeVisible();
  560 |     await expect(purpose).toHaveCount(1);
  561 |     await expect(purpose).toBeVisible();
  562 |     await expect(docBody).toContainText(copy.provenance);
  563 |     await expect(docBody).toContainText(copy.limitation);
  564 |     await expect(variation).toContainText(copy.variation);
  565 |     await expect(note).toContainText(copy.note);
  566 | 
  567 |     for (const { label, locator } of [
  568 |       { label: "component purpose", locator: purpose },
  569 |       { label: "component provenance and limitations", locator: docBody },
  570 |       { label: "variation description", locator: variation },
  571 |       { label: "variation note", locator: note },
  572 |     ]) {
  573 |       expect(await outsideThreadlineTheme(locator), `${label} must remain outside .threadline-ui`).toBe(true);
  574 |     }
  575 |   }
  576 | 
  577 |   return {
  578 |     purpose: {
  579 |       text: (await purpose.count()) === 1 ? await purpose.innerText() : null,
  580 |       count: await purpose.count(),
  581 |       outsideThreadlineTheme: await outsideThreadlineTheme(purpose),
  582 |     },
  583 |     docBody: {
  584 |       text: (await docBody.count()) === 1 ? await docBody.innerText() : null,
  585 |       count: await docBody.count(),
  586 |       outsideThreadlineTheme: await outsideThreadlineTheme(docBody),
  587 |     },
  588 |     variation: {
  589 |       text: (await variation.count()) === 1 ? await variation.innerText() : null,
  590 |       count: await variation.count(),
  591 |       outsideThreadlineTheme: await outsideThreadlineTheme(variation),
  592 |     },
  593 |     note: {
  594 |       text: (await note.count()) === 1 ? await note.innerText() : null,
  595 |       count: await note.count(),
  596 |       outsideThreadlineTheme: await outsideThreadlineTheme(note),
  597 |     },
  598 |   };
  599 | }
  600 | 
  601 | async function inspectPageStoryDocumentation(page: Page, storyPath: keyof typeof pageStoryDocumentation) {
  602 |   const copy = pageStoryDocumentation[storyPath];
  603 |   const openPreviewModal = page.locator(".threadline-ui .tl-modal-container.tl-overlay-visible");
  604 |   if (await openPreviewModal.count()) {
  605 |     await page.keyboard.press("Escape");
  606 |     await expect(openPreviewModal, "close the static preview overlay before reading Storybook chrome").toBeHidden();
  607 |   }
  608 | 
  609 |   const readMore = page.locator("#psb-read-more");
  610 |   if (await readMore.isVisible()) await readMore.click();
  611 | 
  612 |   const docBody = page.locator("#psb-doc-next").first();
  613 |   const purpose = page.getByText(copy.purpose, { exact: true });
  614 |   const outsideThreadlineTheme = async (locator: Locator) =>
  615 |     (await locator.count()) === 1 && locator.evaluate((element) => element.closest(".threadline-ui") === null);
  616 | 
> 617 |   await expect(docBody).toContainText(copy.provenance);
      |                         ^ Error: expect(locator).toContainText(expected) failed
  618 |   await expect(docBody).toContainText(copy.limitation);
  619 |   await expect(purpose).toBeVisible();
  620 |   expect(await outsideThreadlineTheme(purpose), "story purpose must remain in Storybook documentation").toBe(true);
  621 |   expect(await outsideThreadlineTheme(docBody), "Storybook documentation must remain outside .threadline-ui").toBe(true);
  622 |   await expect(page.locator(".threadline-ui").getByText(copy.purpose, { exact: true })).toHaveCount(0);
  623 | 
  624 |   return {
  625 |     purpose: { text: await purpose.innerText(), outsideThreadlineTheme: await outsideThreadlineTheme(purpose) },
  626 |     docBody: {
  627 |       text: await docBody.innerText(),
  628 |       provenance: copy.provenance,
  629 |       limitation: copy.limitation,
  630 |       outsideThreadlineTheme: await outsideThreadlineTheme(docBody),
  631 |     },
  632 |   };
  633 | }
  634 | 
  635 | async function isNativeStoryDocumentation(locator: Locator) {
  636 |   return (await locator.count()) === 1 && locator.evaluate((element) => element.closest(".threadline-ui") === null);
  637 | }
  638 | 
  639 | async function runMisplacedDocumentationNegativeControl(page: Page) {
  640 |   const markerText = "Phase 259 misplaced Storybook documentation control";
  641 |   const preview = page.locator(".threadline-ui[data-tl-theme]").first();
  642 | 
  643 |   await preview.evaluate((root, text) => {
  644 |     const marker = document.createElement("p");
  645 |     marker.dataset.phase259BoundaryNegativeControl = "true";
  646 |     marker.textContent = text;
  647 |     root.append(marker);
  648 |   }, markerText);
  649 | 
  650 |   const injectedDocumentation = page.getByText(markerText, { exact: true });
  651 |   const acceptedAsNative = await isNativeStoryDocumentation(injectedDocumentation);
  652 |   expect(acceptedAsNative, "documentation injected into .threadline-ui must be rejected as native").toBe(false);
  653 | 
  654 |   return { markerText, acceptedAsNative, rejectedInsideProductPreview: true };
  655 | }
  656 | 
  657 | async function inspectVisibleStoryText(locator: Locator, expectedText: string) {
  658 |   const count = await locator.count();
  659 |   if (count !== 1) {
  660 |     return { count, textMatches: false, visible: false, renderedText: "", box: null, textRectCount: 0 };
  661 |   }
  662 | 
  663 |   return locator.evaluate((element, expected) => {
  664 |     const normalize = (value: string) => value.replace(/\s+/g, " ").trim();
  665 |     const renderedText = normalize((element as HTMLElement).innerText || element.textContent || "");
  666 |     const bounds = element.getBoundingClientRect();
  667 |     const range = document.createRange();
  668 |     range.selectNodeContents(element);
  669 |     const textRects = Array.from(range.getClientRects()).filter((rect) => rect.width > 0 && rect.height > 0);
  670 |     let visibleAncestors = true;
  671 | 
  672 |     for (let ancestor: Element | null = element; ancestor; ancestor = ancestor.parentElement) {
  673 |       const style = getComputedStyle(ancestor);
  674 |       if (style.display === "none" || ["hidden", "collapse"].includes(style.visibility) || Number(style.opacity) <= 0) {
  675 |         visibleAncestors = false;
  676 |         break;
  677 |       }
  678 |     }
  679 | 
  680 |     return {
  681 |       count: 1,
  682 |       textMatches: renderedText.includes(normalize(expected)),
  683 |       visible: visibleAncestors && bounds.width > 0 && bounds.height > 0 && textRects.length > 0,
  684 |       renderedText,
  685 |       box: { x: bounds.x, y: bounds.y, width: bounds.width, height: bounds.height },
  686 |       textRectCount: textRects.length,
  687 |     };
  688 |   }, expectedText);
  689 | }
  690 | 
  691 | async function assertRequiredStoryText(locator: Locator, expectedText: string, description: string) {
  692 |   const observation = await inspectVisibleStoryText(locator, expectedText);
  693 |   expect.soft(observation.count, `${description} must exist exactly once`).toBe(1);
  694 |   expect.soft(
  695 |     observation.textMatches && observation.visible && observation.textRectCount > 0,
  696 |     `${description} must contain visible rendered text: ${JSON.stringify(observation)}`,
  697 |   ).toBe(true);
  698 |   return observation;
  699 | }
  700 | 
  701 | async function runHiddenStoryTextNegativeControl(locator: Locator, expectedText: string) {
  702 |   if ((await locator.count()) !== 1) return { passed: false, reason: "target count was not one" };
  703 | 
  704 |   const previousStyle = await locator.evaluate((element) => ({
  705 |     display: (element as HTMLElement).style.getPropertyValue("display"),
  706 |     priority: (element as HTMLElement).style.getPropertyPriority("display"),
  707 |   }));
  708 | 
  709 |   try {
  710 |     await locator.evaluate((element) => (element as HTMLElement).style.setProperty("display", "none"));
  711 |     const hiddenObservation = await inspectVisibleStoryText(locator, expectedText);
  712 |     return { passed: !hiddenObservation.visible, hiddenObservation };
  713 |   } finally {
  714 |     await locator.evaluate((element, previous) => {
  715 |       const style = (element as HTMLElement).style;
  716 |       if (previous.display) style.setProperty("display", previous.display, previous.priority);
  717 |       else style.removeProperty("display");
```