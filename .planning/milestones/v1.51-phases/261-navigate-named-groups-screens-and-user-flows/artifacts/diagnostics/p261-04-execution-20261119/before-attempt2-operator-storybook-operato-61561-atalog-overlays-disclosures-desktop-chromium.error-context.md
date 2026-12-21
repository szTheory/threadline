# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: operator-storybook.spec.ts >> operator Storybook maintainer lane >> Phase261 catalog overlays/disclosures
- Location: tests/operator-storybook.spec.ts:4863:3

# Error details

```
Error: /dev/storybook/overlays/disclosures must be a native Storybook link

expect(locator).toBeVisible() failed

Locator:  locator('a[href="/dev/storybook/overlays/disclosures"]').first()
Expected: visible
Received: hidden
Timeout:  15000ms

Call log:
  - /dev/storybook/overlays/disclosures must be a native Storybook link with timeout 15000ms
  - waiting for locator('a[href="/dev/storybook/overlays/disclosures"]').first()
    - locator resolved to <a data-phx-link="patch" data-phx-link-state="push" href="/dev/storybook/overlays/disclosures" class="psb psb:flex psb:justify-between psb:px-4 psb:py-4 psb:space-x-4">…</a>
    32 × unexpected value "hidden"
       - locator resolved to <a data-phx-link="patch" data-phx-link-state="push" data-phx-id="m272-phx-GOlKWnTnSO3zCQHN" href="/dev/storybook/overlays/disclosures" class="psb psb:flex psb:justify-between psb:px-4 psb:py-4 psb:space-x-4">…</a>
    - unexpected value "hidden"

```

```yaml
- banner:
  - link " Live Storybook":
    - /url: /dev/storybook
  - button ""
- text: 
- button " Quick search... ⌘K"
- navigation:
  - list:
    - listitem:
      - text:  Threadline
      - list:
        - listitem:
          - text:   Foundations
          - list:
            - listitem:
              - link "Foundation Rules":
                - /url: /dev/storybook/foundations/index
        - listitem:
          - text:  Components
          - list:
            - listitem:
              - text:   Actions
              - list:
                - listitem:
                  - link "Button":
                    - /url: /dev/storybook/components/actions/button
                - listitem:
                  - link "Icon Button":
                    - /url: /dev/storybook/components/actions/icon_button
                - listitem:
                  - link "Link":
                    - /url: /dev/storybook/components/actions/link
            - listitem:
              - text:  Display
              - list:
                - listitem:
                  - link "Badge":
                    - /url: /dev/storybook/components/display/badge
                - listitem:
                  - link "Alert":
                    - /url: /dev/storybook/components/display/alert
                - listitem:
                  - link "Divider":
                    - /url: /dev/storybook/components/display/divider
                - listitem:
                  - link "Spinner":
                    - /url: /dev/storybook/components/display/spinner
                - listitem:
                  - link "Avatar":
                    - /url: /dev/storybook/components/display/avatar
                - listitem:
                  - link "Card":
                    - /url: /dev/storybook/components/display/card
                - listitem:
                  - link "Stack":
                    - /url: /dev/storybook/components/display/stack
                - listitem:
                  - link "Cluster":
                    - /url: /dev/storybook/components/display/cluster
                - listitem:
                  - link "Stat Tile":
                    - /url: /dev/storybook/components/display/stat_tile
                - listitem:
                  - link "Reference":
                    - /url: /dev/storybook/components/display/ref
                - listitem:
                  - link "Key Value":
                    - /url: /dev/storybook/components/display/kv
                - listitem:
                  - link "Code Block":
                    - /url: /dev/storybook/components/display/code_block
            - listitem:
              - text:  Forms
              - list:
                - listitem:
                  - link "Label":
                    - /url: /dev/storybook/components/forms/label
                - listitem:
                  - link "Help":
                    - /url: /dev/storybook/components/forms/help
                - listitem:
                  - link "Error":
                    - /url: /dev/storybook/components/forms/error
                - listitem:
                  - link "Input":
                    - /url: /dev/storybook/components/forms/input
                - listitem:
                  - link "Field":
                    - /url: /dev/storybook/components/forms/field
                - listitem:
                  - link "Error Summary":
                    - /url: /dev/storybook/components/forms/error_summary
                - listitem:
                  - link "Field Group":
                    - /url: /dev/storybook/components/forms/field_group
                - listitem:
                  - link "Radio":
                    - /url: /dev/storybook/components/forms/radio
                - listitem:
                  - link "Combobox":
                    - /url: /dev/storybook/components/forms/combobox
                - listitem:
                  - link "Switch":
                    - /url: /dev/storybook/components/forms/switch
            - listitem:
              - text:   Data
              - list:
                - listitem:
                  - link "Data Table":
                    - /url: /dev/storybook/components/data/data_table
                - listitem:
                  - link "Data Panel":
                    - /url: /dev/storybook/components/data/data_panel
                - listitem:
                  - link "Stale Banner":
                    - /url: /dev/storybook/components/data/stale_banner
                - listitem:
                  - link "Coverage Verdict":
                    - /url: /dev/storybook/components/data/coverage_verdict
                - listitem:
                  - link "Empty State":
                    - /url: /dev/storybook/components/data/empty_state
                - listitem:
                  - link "Error State":
                    - /url: /dev/storybook/components/data/error_state
                - listitem:
                  - link "Loading State":
                    - /url: /dev/storybook/components/data/loading_state
            - listitem:
              - text:  Page
              - list:
                - listitem:
                  - link "Page Header":
                    - /url: /dev/storybook/components/page/page_header
                - listitem:
                  - link "Pager":
                    - /url: /dev/storybook/components/page/pager
                - listitem:
                  - link "Toolbar":
                    - /url: /dev/storybook/components/page/toolbar
                - listitem:
                  - link "Detail Header":
                    - /url: /dev/storybook/components/page/detail_header
                - listitem:
                  - link "Tabs":
                    - /url: /dev/storybook/components/page/tabs
                - listitem:
                  - link "Segmented Control":
                    - /url: /dev/storybook/components/page/segmented_control
            - listitem:
              - text:  Overlays
              - list:
                - listitem:
                  - link "Toast":
                    - /url: /dev/storybook/components/overlays/toast
                - listitem:
                  - link "Reconnect Banner":
                    - /url: /dev/storybook/components/overlays/reconnect_banner
                - listitem:
                  - link "Tooltip":
                    - /url: /dev/storybook/components/overlays/tooltip
                - listitem:
                  - link "Popover":
                    - /url: /dev/storybook/components/overlays/popover
                - listitem:
                  - link "Dropdown":
                    - /url: /dev/storybook/components/overlays/dropdown
                - listitem:
                  - link "Accordion":
                    - /url: /dev/storybook/components/overlays/accordion
            - listitem:  Guides
        - listitem:
          - text:  States
          - list:
            - listitem:
              - link "Data States":
                - /url: /dev/storybook/states/data_state
            - listitem:
              - link "Loading":
                - /url: /dev/storybook/states/loading
            - listitem:
              - link "No Data":
                - /url: /dev/storybook/states/no_data
            - listitem:
              - link "Permission":
                - /url: /dev/storybook/states/permission
            - listitem:
              - link "Unavailable":
                - /url: /dev/storybook/states/unavailable
            - listitem:
              - link "Redacted":
                - /url: /dev/storybook/states/redacted
            - listitem:
              - link "Pruned":
                - /url: /dev/storybook/states/pruned
            - listitem:
              - link "Fallback Error":
                - /url: /dev/storybook/states/fallback
        - listitem:  Groups
        - listitem:  Operations
        - listitem:  Overlays
        - listitem:  Patterns
- link " - 1.2.0":
  - /url: https://github.com/phenixdigital/phoenix_storybook
- heading "Button" [level=2]
- navigation:
  - link " Stories":
    - /url: "#"
  - link " Playground":
    - /url: "#"
  - link " Source":
    - /url: "#"
- paragraph: Button component variations
- text:  Read more
- link "Primary button for opening an audit transaction.":
  - /url: "#primary"
- paragraph: Uses the existing primary_label fixture. The preview has no host mutation attached.
- button "Open Audit Transaction"
- text: <.threadline_preview theme="dark"> <.button variant="primary"> Open Audit Transaction </.button> </.threadline_preview>
- link "Secondary button for refreshing a timeline.":
  - /url: "#secondary"
- paragraph: Uses a stable operator-facing label; no refresh request is issued from this preview.
- button "Refresh Timeline"
- text: <.threadline_preview theme="dark"> <.button variant="secondary"> Refresh Timeline </.button> </.threadline_preview>
- link "Quiet primary action for reviewing an audit action.":
  - /url: "#quiet-primary"
- paragraph: Uses the production quiet-primary variant without adding a host action.
- button "Review Audit Action"
- text: <.threadline_preview theme="dark"> <.button variant="quiet-primary"> Review Audit Action </.button> </.threadline_preview>
- link "Danger action shown beside a destructive operation.":
  - /url: "#danger"
- paragraph: The preview button is inert and does not invoke retention or deletion.
- button "Prune old Audit Changes"
- text: <.threadline_preview theme="dark"> <.button variant="danger"> Prune old Audit Changes </.button> </.threadline_preview>
- link "Low-emphasis ghost action for dismissing a local choice.":
  - /url: "#ghost"
- paragraph: The label is illustrative; this static button does not dismiss a host workflow.
- button "Cancel"
- text: <.threadline_preview theme="dark"> <.button variant="ghost"> Cancel </.button> </.threadline_preview>
- link "Compact icon action with an explicit accessible name.":
  - /url: "#icon"
- paragraph: The icon is decorative; the accessible name is supplied by the host as More actions.
- button "More actions"
- text: <.threadline_preview theme="dark"> <.button aria-label="More actions" variant="icon"> <svg aria-hidden="true" class="tl-icon" viewBox="0 0 24 24"><circle cx="5" cy="12" r="1.5"/><circle cx="12" cy="12" r="1.5"/><circle cx="19" cy="12" r="1.5"/></svg> </.button> </.threadline_preview>
- link "Compact-spacing button that retains the standard hit area.":
  - /url: "#compact"
- paragraph: Uses the production compact modifier without changing the component contract.
- button "Quick filters"
- text: <.threadline_preview theme="dark"> <.button compact> Quick filters </.button> </.threadline_preview>
- link "Disabled refresh button while its source is unavailable.":
  - /url: "#disabled"
- paragraph: Uses the existing disabled_label fixture; disabled state is a real native attribute, not a simulated request failure.
- button "Refresh disabled" [disabled]
- text: <.threadline_preview theme="dark"> <.button disabled variant="secondary"> Refresh disabled </.button> </.threadline_preview>
- link "Primary button with a long audit transaction label.":
  - /url: "#long-label"
- paragraph: Uses the long_string fixture to check wrapping at narrow widths; it remains an inert static preview.
- button "Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer."
- text: <.threadline_preview theme="dark"> <.button variant="primary"> Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer. </.button> </.threadline_preview>
```

# Test source

```ts
  4618 |   }
  4619 | 
  4620 |   const artifact = await retainEvidence(
  4621 |     testInfo,
  4622 |     `${story.category}-scenario.json`,
  4623 |     `${JSON.stringify({ route: story.path, fixtureMarker: story.marker, ...scenario }, null, 2)}\n`,
  4624 |     "application/json",
  4625 |     evidenceTarget,
  4626 |   );
  4627 |   return { ...scenario, artifact };
  4628 | }
  4629 | 
  4630 | test.describe("operator Storybook maintainer lane", () => {
  4631 |   test("light/system Playwright lane includes only the bounded Storybook smoke", () => {
  4632 |     const config = readFileSync(resolve(process.cwd(), "playwright.config.ts"), "utf8");
  4633 | 
  4634 |     expect(config).toContain("desktop-chromium-light");
  4635 |     expect(config).toContain("operator-storybook\\.spec\\.ts");
  4636 |     expect(config).not.toContain("operator-.*\\.spec\\.ts");
  4637 |   });
  4638 | 
  4639 |   test("renders the Storybook index with local assets and Threadline framing", async ({
  4640 |     page,
  4641 |   }) => {
  4642 |     await page.goto(storybookIndexPath);
  4643 | 
  4644 |     await expect(page).toHaveURL(/\/dev\/storybook/);
  4645 |     await expect(page.locator("body")).toContainText(/Storybook|Threadline/i);
  4646 |     await expect(
  4647 |       page.locator(
  4648 |         '[href*="/dev/storybook/assets"], [src*="/dev/storybook/assets"]',
  4649 |       ).first(),
  4650 |     ).toBeAttached();
  4651 |   });
  4652 | 
  4653 |   test("Phase258 Coverage mounted verdict evidence", async ({ page }, testInfo) => {
  4654 |     const target = phase258EvidenceTarget();
  4655 |     const finishResourceCapture = beginResourceCapture(page);
  4656 |     await login(page);
  4657 |     await page.goto(coverageMountedPath);
  4658 |     await expect(page).toHaveURL(/\/audit\/coverage\?schema=public$/);
  4659 |     await expect(page.getByRole("heading", { name: "Audit coverage" })).toBeVisible();
  4660 |     await expect(page.getByRole("region", { name: "Selected schema readiness" })).toBeVisible();
  4661 | 
  4662 |     const resources = await finishResourceCapture();
  4663 |     const identity = collectPhase258ServingIdentity(page, coverageMountedPath, resources, target);
  4664 |     const identityArtifact = await retainEvidence(
  4665 |       testInfo,
  4666 |       "coverage-mounted-process-and-source.json",
  4667 |       `${JSON.stringify(identity, null, 2)}\n`,
  4668 |       "application/json",
  4669 |       target,
  4670 |     );
  4671 |     assertPhase258ServingIdentity(identity);
  4672 | 
  4673 |     const inlineAssets = await collectServedInlineAssets(page);
  4674 |     const assetsArtifact = await retainEvidence(
  4675 |       testInfo,
  4676 |       "coverage-mounted-served-assets.json",
  4677 |       `${JSON.stringify(inlineAssets, null, 2)}\n`,
  4678 |       "application/json",
  4679 |       target,
  4680 |     );
  4681 |     assertServedInlineAssets(inlineAssets);
  4682 | 
  4683 |     const observation = await collectCoverageMountedEvidence(page, testInfo, target);
  4684 |     console.info(
  4685 |       `[phase-258 mounted baseline] identity=${identityArtifact} assets=${assetsArtifact} observation=${observation.artifact}`,
  4686 |     );
  4687 |   });
  4688 | 
  4689 | async function exercisePhase261CatalogRoute(
  4690 |   page: Page,
  4691 |   testInfo: TestInfo,
  4692 |   story: (typeof phase261CatalogStories)[number],
  4693 |   expectedContent?: string,
  4694 | ) {
  4695 |   const target = evidenceTargetForStory(testInfo, story.path);
  4696 |   const caseKey = testInfo.title.replace(/[^a-zA-Z0-9-]/g, "-").toLowerCase();
  4697 |   const storySource = readFileSync(resolve(repositoryRoot, story.sourcePath), "utf8");
  4698 |   const hasThreadlinePreview = storySource.includes("threadline_preview");
  4699 |   const finishResourceCapture = beginResourceCapture(page);
  4700 |   await page.setViewportSize({ width: 1280, height: 900 });
  4701 |   const legacyGuideRoutes = new Set([
  4702 |     "/dev/storybook/forms/field",
  4703 |     "/dev/storybook/data_display/data_table",
  4704 |   ]);
  4705 |   const currentBeforeGuideCapture =
  4706 |     process.env.THREADLINE_PHASE261_CAPTURE_STATE === "before" && legacyGuideRoutes.has(story.path);
  4707 | 
  4708 |   // The old guide routes have no visible native sidebar owner before their move.
  4709 |   // Capture those pages by URL; the after-state still requires keyboard discovery.
  4710 |   await page.goto(currentBeforeGuideCapture ? story.path : storybookIndexPath);
  4711 |   if (!currentBeforeGuideCapture) {
  4712 |     const routeLink = page.locator(`a[href="${story.path}"]`).first();
  4713 |     if (story.path.startsWith("/dev/storybook/components/guides/") && !(await routeLink.isVisible())) {
  4714 |       const guideFolder = page.locator("#psb-sidebar nav").getByText("Guides", { exact: true });
  4715 |       await expect(guideFolder, "Components/Guides must be discoverable in the native Storybook sidebar").toBeVisible();
  4716 |       await guideFolder.click();
  4717 |     }
> 4718 |     await expect(routeLink, `${story.path} must be a native Storybook link`).toBeVisible();
       |                                                                              ^ Error: /dev/storybook/overlays/disclosures must be a native Storybook link
  4719 |     await routeLink.focus();
  4720 |     await expect(routeLink, "native Storybook links must be keyboard reachable").toBeFocused();
  4721 |     await routeLink.press("Enter");
  4722 |   }
  4723 |   await page.waitForURL((url) => url.pathname === story.path);
  4724 |   await expect(page.locator("#psb-live-container")).toBeVisible();
  4725 |   if (currentBeforeGuideCapture) {
  4726 |     await inspectPageStoryDocumentation(page, story.path as keyof typeof pageStoryDocumentation);
  4727 |   } else if (hasThreadlinePreview) {
  4728 |     await expect(page.locator(".threadline-ui[data-tl-theme]:visible").first()).toBeVisible();
  4729 |   } else {
  4730 |     expect(storySource).toContain("Storybook documentation only.");
  4731 |     await inspectPageStoryDocumentation(page, story.path as keyof typeof pageStoryDocumentation);
  4732 |     await expect(page.locator("#psb-doc-next").first()).toBeVisible();
  4733 |     await expect(page.locator(".threadline-ui[data-tl-theme]")).toHaveCount(0);
  4734 |   }
  4735 |   if (expectedContent) {
  4736 |     await expect(page.locator(".threadline-ui[data-tl-theme]:visible").first()).toContainText(expectedContent);
  4737 |   }
  4738 | 
  4739 |   const sourceOwners = story.sourceRefs.map((reference) => {
  4740 |     const source = readFileSync(resolve(repositoryRoot, reference.path), "utf8");
  4741 |     expect(source, `inventory locator ${reference.id} must resolve`).toContain(reference.locator);
  4742 |     return {
  4743 |       id: reference.id,
  4744 |       path: reference.path,
  4745 |       locator: reference.locator,
  4746 |       sha256: sha256(source),
  4747 |     };
  4748 |   });
  4749 |   const resources = await finishResourceCapture();
  4750 |   const servingIdentity = collectServingIdentity(page, story.path, resources);
  4751 |   assertServingIdentity(servingIdentity);
  4752 |   expect(servingIdentity.candidate.sourceDigests[story.sourcePath]).toMatch(/^[a-f0-9]{64}$/);
  4753 | 
  4754 |   const servingIdentityArtifact = await retainEvidence(
  4755 |     testInfo,
  4756 |     `phase261-${caseKey}-serving-identity.json`,
  4757 |     `${JSON.stringify(servingIdentity, null, 2)}\n`,
  4758 |     "application/json",
  4759 |     target,
  4760 |   );
  4761 |   const observations = [];
  4762 |   const screenshots = [];
  4763 |   for (const width of [320, 375, 1280]) {
  4764 |     await page.setViewportSize({ width, height: 900 });
  4765 |     for (const shellMode of ["light", "dark"] as const) {
  4766 |       await setStorybookColorMode(page, shellMode);
  4767 |       const layout = await page.evaluate(() => {
  4768 |         const documentWidth = document.documentElement.clientWidth;
  4769 |         const visiblePreviews = Array.from(
  4770 |           document.querySelectorAll<HTMLElement>(".threadline-ui[data-tl-theme]"),
  4771 |         ).filter((element) => {
  4772 |           const styles = getComputedStyle(element);
  4773 |           const bounds = element.getBoundingClientRect();
  4774 |           return (
  4775 |             styles.display !== "none" &&
  4776 |             styles.visibility !== "hidden" &&
  4777 |             bounds.width > 0 &&
  4778 |             bounds.height > 0
  4779 |           );
  4780 |         });
  4781 |         const previewRects = visiblePreviews.map((element) => {
  4782 |           const bounds = element.getBoundingClientRect();
  4783 |           return { left: bounds.left, right: bounds.right, width: bounds.width };
  4784 |         });
  4785 |         return {
  4786 |           viewportWidth: window.innerWidth,
  4787 |           documentWidth,
  4788 |           documentScrollWidth: document.documentElement.scrollWidth,
  4789 |           previewRects,
  4790 |           productThemes: visiblePreviews.map((element) => element.dataset.tlTheme ?? ""),
  4791 |           cssZoom: getComputedStyle(document.documentElement).zoom,
  4792 |           visualViewportScale: window.visualViewport?.scale ?? null,
  4793 |           devicePixelRatio: window.devicePixelRatio,
  4794 |         };
  4795 |       });
  4796 |       expect(layout.viewportWidth).toBe(width);
  4797 |       expect(layout.documentScrollWidth).toBeLessThanOrEqual(layout.documentWidth);
  4798 |       if (hasThreadlinePreview && !currentBeforeGuideCapture) {
  4799 |         expect(layout.previewRects.length).toBeGreaterThan(0);
  4800 |         expect(
  4801 |           layout.previewRects.every((bounds) => bounds.left >= -1 && bounds.right <= layout.documentWidth + 1),
  4802 |         ).toBe(true);
  4803 |         expect(layout.productThemes.every(Boolean)).toBe(true);
  4804 |       } else {
  4805 |         expect(layout.previewRects).toEqual([]);
  4806 |         expect(layout.productThemes).toEqual([]);
  4807 |       }
  4808 | 
  4809 |       const screenshot = await retainEvidence(
  4810 |         testInfo,
  4811 |         `phase261-${caseKey}-${width}-${shellMode}.png`,
  4812 |         await page.screenshot({ animations: "disabled", fullPage: true }),
  4813 |         "image/png",
  4814 |         target,
  4815 |       );
  4816 |       screenshots.push({ viewport: width, shellMode, path: screenshot });
  4817 |       observations.push({ shellMode, ...layout });
  4818 |     }
```