# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: operator-storybook.spec.ts >> operator Storybook maintainer lane >> Phase261 catalog components/guides/overlays
- Location: tests/operator-storybook.spec.ts:4867:3

# Error details

```
Error: expect(received).toContain(expected) // indexOf

Expected substring: "Storybook documentation only."
Received string:    "defmodule ThreadlinePhoenixWeb.Storybook.Components.Guides.OverlaysStory do
  use PhoenixStorybook.Story, :page·
  def doc do
    \"\"\"
    Overlay component directory·
    Open one production component at a time. Each component story owns its variations, fixture
    notes, and local preview controls:·
    - [Toast](/dev/storybook/components/overlays/toast)
    - [Reconnect Banner](/dev/storybook/components/overlays/reconnect_banner)
    - [Tooltip](/dev/storybook/components/overlays/tooltip)
    - [Popover](/dev/storybook/components/overlays/popover)
    - [Dropdown](/dev/storybook/components/overlays/dropdown)
    - [Accordion](/dev/storybook/components/overlays/accordion)
    - [Modal](#{storybook_route_for_source_ref!(\"storybook-overlay-modal-owner\")})
    - [Drawer](#{storybook_route_for_source_ref!(\"storybook-overlay-drawer-owner\")})·
    Tabs and Segmented Control are page controls with their own focused stories: [Tabs](/dev/storybook/components/page/tabs)
    and [Segmented Control](/dev/storybook/components/page/segmented_control).·
    These static component previews use deterministic Storybook content. They do not establish
    mounted authorization, keyboard focus lifecycle, host routing, refresh, exports, or mutations.
    \"\"\"
  end·
  def render(assigns) do
    ~H\"\"\"
    <div></div>
    \"\"\"
  end·
  defp storybook_route_for_source_ref!(source_ref_id) do
    inventory_path = Path.expand(\"../../../e2e/support/operator-journey-inventory.json\", __DIR__)
    inventory = inventory_path |> File.read!() |> Jason.decode!()·
    route =
      with %{\"sourceRefs\" => source_refs} <-
             Enum.find(inventory[\"resourceDispositions\"], &(&1[\"id\"] == \"resource.storybook\")),
           %{\"path\" => source_path} <- Enum.find(source_refs, &(&1[\"id\"] == source_ref_id)),
           prefix = \"examples/threadline_phoenix/storybook/\",
           true <- String.starts_with?(source_path, prefix),
           true <- String.ends_with?(source_path, \".story.exs\") do
        source_path
        |> String.replace_prefix(prefix, \"\")
        |> String.replace_suffix(\".story.exs\", \"\")
        |> then(&\"/dev/storybook/#{&1}\")
      else
        _ ->
          raise ArgumentError,
                \"missing canonical Storybook route source reference #{source_ref_id}\"
      end·
    route
  end
end
"
```

# Page snapshot

```yaml
- generic:
  - generic:
    - banner [ref=e1]:
      - generic [ref=e2]:
        - link " Live Storybook" [ref=e4] [cursor=pointer]:
          - /url: /dev/storybook
          - generic [ref=e5]: 
          - text: Live Storybook
        - button "" [ref=e7] [cursor=pointer]:
          - generic [ref=e8]:
            - generic [ref=e9]: 
            - text: 
          - text:    
      - text:    
    - generic [ref=e10]:
      - generic [ref=e11] [cursor=pointer]: 
      - button " Quick search... ⌘K" [ref=e13] [cursor=pointer]:
        - generic [ref=e14]: 
        - text: Quick search...
        - generic [ref=e15]: ⌘K
      - navigation [ref=e16]:
        - list [ref=e17]:
          - listitem [ref=e18]:
            - generic [ref=e19] [cursor=pointer]:
              - generic [ref=e20]: 
              - generic [ref=e21]: Threadline
            - list [ref=e22]:
              - listitem [ref=e23]:
                - generic [ref=e24] [cursor=pointer]:
                  - generic [ref=e25]: 
                  - generic [ref=e26]: 
                  - generic [ref=e27]: Foundations
                - list [ref=e28]:
                  - listitem [ref=e29]:
                    - link "Foundation Rules" [ref=e31] [cursor=pointer]:
                      - /url: /dev/storybook/foundations/index
              - listitem [ref=e32]:
                - generic [ref=e33] [cursor=pointer]:
                  - generic [ref=e34]: 
                  - generic [ref=e35]: Components
                - list [ref=e36]:
                  - listitem [ref=e37]:
                    - generic [ref=e38] [cursor=pointer]:
                      - generic [ref=e39]: 
                      - generic [ref=e40]: 
                      - generic [ref=e41]: Actions
                    - list [ref=e42]:
                      - listitem [ref=e43]:
                        - link "Button" [ref=e45] [cursor=pointer]:
                          - /url: /dev/storybook/components/actions/button
                      - listitem [ref=e46]:
                        - link "Icon Button" [ref=e48] [cursor=pointer]:
                          - /url: /dev/storybook/components/actions/icon_button
                      - listitem [ref=e49]:
                        - link "Link" [ref=e51] [cursor=pointer]:
                          - /url: /dev/storybook/components/actions/link
                  - listitem [ref=e52]:
                    - generic [ref=e53] [cursor=pointer]:
                      - generic [ref=e54]: 
                      - generic [ref=e55]: Display
                    - list [ref=e56]:
                      - listitem [ref=e57]:
                        - link "Badge" [ref=e59] [cursor=pointer]:
                          - /url: /dev/storybook/components/display/badge
                      - listitem [ref=e60]:
                        - link "Alert" [ref=e62] [cursor=pointer]:
                          - /url: /dev/storybook/components/display/alert
                      - listitem [ref=e63]:
                        - link "Divider" [ref=e65] [cursor=pointer]:
                          - /url: /dev/storybook/components/display/divider
                      - listitem [ref=e66]:
                        - link "Spinner" [ref=e68] [cursor=pointer]:
                          - /url: /dev/storybook/components/display/spinner
                      - listitem [ref=e69]:
                        - link "Avatar" [ref=e71] [cursor=pointer]:
                          - /url: /dev/storybook/components/display/avatar
                      - listitem [ref=e72]:
                        - link "Card" [ref=e74] [cursor=pointer]:
                          - /url: /dev/storybook/components/display/card
                      - listitem [ref=e75]:
                        - link "Stack" [ref=e77] [cursor=pointer]:
                          - /url: /dev/storybook/components/display/stack
                      - listitem [ref=e78]:
                        - link "Cluster" [ref=e80] [cursor=pointer]:
                          - /url: /dev/storybook/components/display/cluster
                      - listitem [ref=e81]:
                        - link "Stat Tile" [ref=e83] [cursor=pointer]:
                          - /url: /dev/storybook/components/display/stat_tile
                      - listitem [ref=e84]:
                        - link "Reference" [ref=e86] [cursor=pointer]:
                          - /url: /dev/storybook/components/display/ref
                      - listitem [ref=e87]:
                        - link "Key Value" [ref=e89] [cursor=pointer]:
                          - /url: /dev/storybook/components/display/kv
                      - listitem [ref=e90]:
                        - link "Code Block" [ref=e92] [cursor=pointer]:
                          - /url: /dev/storybook/components/display/code_block
                  - listitem [ref=e93]:
                    - generic [ref=e94] [cursor=pointer]:
                      - generic [ref=e95]: 
                      - generic [ref=e96]: Forms
                    - list [ref=e97]:
                      - listitem [ref=e98]:
                        - link "Label" [ref=e100] [cursor=pointer]:
                          - /url: /dev/storybook/components/forms/label
                      - listitem [ref=e101]:
                        - link "Help" [ref=e103] [cursor=pointer]:
                          - /url: /dev/storybook/components/forms/help
                      - listitem [ref=e104]:
                        - link "Error" [ref=e106] [cursor=pointer]:
                          - /url: /dev/storybook/components/forms/error
                      - listitem [ref=e107]:
                        - link "Input" [ref=e109] [cursor=pointer]:
                          - /url: /dev/storybook/components/forms/input
                      - listitem [ref=e110]:
                        - link "Field" [ref=e112] [cursor=pointer]:
                          - /url: /dev/storybook/components/forms/field
                      - listitem [ref=e113]:
                        - link "Error Summary" [ref=e115] [cursor=pointer]:
                          - /url: /dev/storybook/components/forms/error_summary
                      - listitem [ref=e116]:
                        - link "Field Group" [ref=e118] [cursor=pointer]:
                          - /url: /dev/storybook/components/forms/field_group
                      - listitem [ref=e119]:
                        - link "Radio" [ref=e121] [cursor=pointer]:
                          - /url: /dev/storybook/components/forms/radio
                      - listitem [ref=e122]:
                        - link "Combobox" [ref=e124] [cursor=pointer]:
                          - /url: /dev/storybook/components/forms/combobox
                      - listitem [ref=e125]:
                        - link "Switch" [ref=e127] [cursor=pointer]:
                          - /url: /dev/storybook/components/forms/switch
                  - listitem [ref=e128]:
                    - generic [ref=e129] [cursor=pointer]:
                      - generic [ref=e130]: 
                      - generic [ref=e131]: 
                      - generic [ref=e132]: Data
                    - list [ref=e133]:
                      - listitem [ref=e134]:
                        - link "Data Table" [ref=e136] [cursor=pointer]:
                          - /url: /dev/storybook/components/data/data_table
                      - listitem [ref=e137]:
                        - link "Data Panel" [ref=e139] [cursor=pointer]:
                          - /url: /dev/storybook/components/data/data_panel
                      - listitem [ref=e140]:
                        - link "Stale Banner" [ref=e142] [cursor=pointer]:
                          - /url: /dev/storybook/components/data/stale_banner
                      - listitem [ref=e143]:
                        - link "Coverage Verdict" [ref=e145] [cursor=pointer]:
                          - /url: /dev/storybook/components/data/coverage_verdict
                      - listitem [ref=e146]:
                        - link "Empty State" [ref=e148] [cursor=pointer]:
                          - /url: /dev/storybook/components/data/empty_state
                      - listitem [ref=e149]:
                        - link "Error State" [ref=e151] [cursor=pointer]:
                          - /url: /dev/storybook/components/data/error_state
                      - listitem [ref=e152]:
                        - link "Loading State" [ref=e154] [cursor=pointer]:
                          - /url: /dev/storybook/components/data/loading_state
                  - listitem [ref=e155]:
                    - generic [ref=e156] [cursor=pointer]:
                      - generic [ref=e157]: 
                      - generic [ref=e158]: Page
                    - list [ref=e159]:
                      - listitem [ref=e160]:
                        - link "Page Header" [ref=e162] [cursor=pointer]:
                          - /url: /dev/storybook/components/page/page_header
                      - listitem [ref=e163]:
                        - link "Pager" [ref=e165] [cursor=pointer]:
                          - /url: /dev/storybook/components/page/pager
                      - listitem [ref=e166]:
                        - link "Toolbar" [ref=e168] [cursor=pointer]:
                          - /url: /dev/storybook/components/page/toolbar
                      - listitem [ref=e169]:
                        - link "Detail Header" [ref=e171] [cursor=pointer]:
                          - /url: /dev/storybook/components/page/detail_header
                      - listitem [ref=e172]:
                        - link "Tabs" [ref=e174] [cursor=pointer]:
                          - /url: /dev/storybook/components/page/tabs
                      - listitem [ref=e175]:
                        - link "Segmented Control" [ref=e177] [cursor=pointer]:
                          - /url: /dev/storybook/components/page/segmented_control
                  - listitem [ref=e178]:
                    - generic [ref=e179] [cursor=pointer]:
                      - generic [ref=e180]: 
                      - generic [ref=e181]: Overlays
                    - list [ref=e182]:
                      - listitem [ref=e183]:
                        - link "Toast" [ref=e185] [cursor=pointer]:
                          - /url: /dev/storybook/components/overlays/toast
                      - listitem [ref=e186]:
                        - link "Reconnect Banner" [ref=e188] [cursor=pointer]:
                          - /url: /dev/storybook/components/overlays/reconnect_banner
                      - listitem [ref=e189]:
                        - link "Tooltip" [ref=e191] [cursor=pointer]:
                          - /url: /dev/storybook/components/overlays/tooltip
                      - listitem [ref=e192]:
                        - link "Popover" [ref=e194] [cursor=pointer]:
                          - /url: /dev/storybook/components/overlays/popover
                      - listitem [ref=e195]:
                        - link "Dropdown" [ref=e197] [cursor=pointer]:
                          - /url: /dev/storybook/components/overlays/dropdown
                      - listitem [ref=e198]:
                        - link "Accordion" [ref=e200] [cursor=pointer]:
                          - /url: /dev/storybook/components/overlays/accordion
                      - listitem [ref=e201]:
                        - link "Drawer" [ref=e203] [cursor=pointer]:
                          - /url: /dev/storybook/components/overlays/drawer
                      - listitem [ref=e204]:
                        - link "Modal" [ref=e206] [cursor=pointer]:
                          - /url: /dev/storybook/components/overlays/modal
                  - listitem [ref=e207]:
                    - generic [ref=e208] [cursor=pointer]:
                      - generic [ref=e209]: 
                      - generic [ref=e210]: Guides
                    - list [ref=e211]:
                      - listitem [ref=e212]:
                        - link "Actions Display Page" [ref=e214] [cursor=pointer]:
                          - /url: /dev/storybook/components/guides/actions_display_page
                      - listitem [ref=e215]:
                        - link "Data Display" [ref=e217] [cursor=pointer]:
                          - /url: /dev/storybook/components/guides/data_display
                      - listitem [ref=e218]:
                        - link "Forms" [ref=e220] [cursor=pointer]:
                          - /url: /dev/storybook/components/guides/forms
                      - listitem [ref=e221]:
                        - link "Overlays" [active] [ref=e223] [cursor=pointer]:
                          - /url: /dev/storybook/components/guides/overlays
              - listitem [ref=e224]:
                - generic [ref=e225] [cursor=pointer]:
                  - generic [ref=e226]: 
                  - generic [ref=e227]: States
                - list [ref=e228]:
                  - listitem [ref=e229]:
                    - link "Data States" [ref=e231] [cursor=pointer]:
                      - /url: /dev/storybook/states/data_state
                  - listitem [ref=e232]:
                    - link "Loading" [ref=e234] [cursor=pointer]:
                      - /url: /dev/storybook/states/loading
                  - listitem [ref=e235]:
                    - link "No Data" [ref=e237] [cursor=pointer]:
                      - /url: /dev/storybook/states/no_data
                  - listitem [ref=e238]:
                    - link "Permission" [ref=e240] [cursor=pointer]:
                      - /url: /dev/storybook/states/permission
                  - listitem [ref=e241]:
                    - link "Unavailable" [ref=e243] [cursor=pointer]:
                      - /url: /dev/storybook/states/unavailable
                  - listitem [ref=e244]:
                    - link "Redacted" [ref=e246] [cursor=pointer]:
                      - /url: /dev/storybook/states/redacted
                  - listitem [ref=e247]:
                    - link "Pruned" [ref=e249] [cursor=pointer]:
                      - /url: /dev/storybook/states/pruned
                  - listitem [ref=e250]:
                    - link "Fallback Error" [ref=e252] [cursor=pointer]:
                      - /url: /dev/storybook/states/fallback
              - listitem [ref=e253]:
                - generic [ref=e254] [cursor=pointer]:
                  - generic [ref=e255]: 
                  - generic [ref=e256]: Groups
              - listitem [ref=e257]:
                - generic [ref=e258] [cursor=pointer]:
                  - generic [ref=e259]: 
                  - generic [ref=e260]: Operations
              - listitem [ref=e261]:
                - generic [ref=e262] [cursor=pointer]:
                  - generic [ref=e263]: 
                  - generic [ref=e264]: Patterns
      - link " - 1.2.0" [ref=e266] [cursor=pointer]:
        - /url: https://github.com/phenixdigital/phoenix_storybook
        - generic [ref=e267]: 
        - text: "- 1.2.0"
      - text:      
    - text:                                                                                                                    
    - generic [ref=e270]:
      - heading "Overlays" [level=2] [ref=e272]
      - paragraph [ref=e274]: Overlay component directory
      - generic [ref=e275]:
        - generic [ref=e276] [cursor=pointer]:
          - generic [ref=e277]: 
          - text: Read more
        - text: 
```

# Test source

```ts
  4634 | test.describe("operator Storybook maintainer lane", () => {
  4635 |   test("light/system Playwright lane includes only the bounded Storybook smoke", () => {
  4636 |     const config = readFileSync(resolve(process.cwd(), "playwright.config.ts"), "utf8");
  4637 | 
  4638 |     expect(config).toContain("desktop-chromium-light");
  4639 |     expect(config).toContain("operator-storybook\\.spec\\.ts");
  4640 |     expect(config).not.toContain("operator-.*\\.spec\\.ts");
  4641 |   });
  4642 | 
  4643 |   test("renders the Storybook index with local assets and Threadline framing", async ({
  4644 |     page,
  4645 |   }) => {
  4646 |     await page.goto(storybookIndexPath);
  4647 | 
  4648 |     await expect(page).toHaveURL(/\/dev\/storybook/);
  4649 |     await expect(page.locator("body")).toContainText(/Storybook|Threadline/i);
  4650 |     await expect(
  4651 |       page.locator(
  4652 |         '[href*="/dev/storybook/assets"], [src*="/dev/storybook/assets"]',
  4653 |       ).first(),
  4654 |     ).toBeAttached();
  4655 |   });
  4656 | 
  4657 |   test("Phase258 Coverage mounted verdict evidence", async ({ page }, testInfo) => {
  4658 |     const target = phase258EvidenceTarget();
  4659 |     const finishResourceCapture = beginResourceCapture(page);
  4660 |     await login(page);
  4661 |     await page.goto(coverageMountedPath);
  4662 |     await expect(page).toHaveURL(/\/audit\/coverage\?schema=public$/);
  4663 |     await expect(page.getByRole("heading", { name: "Audit coverage" })).toBeVisible();
  4664 |     await expect(page.getByRole("region", { name: "Selected schema readiness" })).toBeVisible();
  4665 | 
  4666 |     const resources = await finishResourceCapture();
  4667 |     const identity = collectPhase258ServingIdentity(page, coverageMountedPath, resources, target);
  4668 |     const identityArtifact = await retainEvidence(
  4669 |       testInfo,
  4670 |       "coverage-mounted-process-and-source.json",
  4671 |       `${JSON.stringify(identity, null, 2)}\n`,
  4672 |       "application/json",
  4673 |       target,
  4674 |     );
  4675 |     assertPhase258ServingIdentity(identity);
  4676 | 
  4677 |     const inlineAssets = await collectServedInlineAssets(page);
  4678 |     const assetsArtifact = await retainEvidence(
  4679 |       testInfo,
  4680 |       "coverage-mounted-served-assets.json",
  4681 |       `${JSON.stringify(inlineAssets, null, 2)}\n`,
  4682 |       "application/json",
  4683 |       target,
  4684 |     );
  4685 |     assertServedInlineAssets(inlineAssets);
  4686 | 
  4687 |     const observation = await collectCoverageMountedEvidence(page, testInfo, target);
  4688 |     console.info(
  4689 |       `[phase-258 mounted baseline] identity=${identityArtifact} assets=${assetsArtifact} observation=${observation.artifact}`,
  4690 |     );
  4691 |   });
  4692 | 
  4693 | async function exercisePhase261CatalogRoute(
  4694 |   page: Page,
  4695 |   testInfo: TestInfo,
  4696 |   story: (typeof phase261CatalogStories)[number],
  4697 |   expectedContent?: string,
  4698 | ) {
  4699 |   const target = evidenceTargetForStory(testInfo, story.path);
  4700 |   const caseKey = testInfo.title.replace(/[^a-zA-Z0-9-]/g, "-").toLowerCase();
  4701 |   const storySource = readFileSync(resolve(repositoryRoot, story.sourcePath), "utf8");
  4702 |   const hasThreadlinePreview = storySource.includes("threadline_preview");
  4703 |   const finishResourceCapture = beginResourceCapture(page);
  4704 |   await page.setViewportSize({ width: 1280, height: 900 });
  4705 |   const legacyGuideRoutes = new Set([
  4706 |     "/dev/storybook/forms/field",
  4707 |     "/dev/storybook/data_display/data_table",
  4708 |   ]);
  4709 |   const currentBeforeGuideCapture =
  4710 |     process.env.THREADLINE_PHASE261_CAPTURE_STATE === "before" && legacyGuideRoutes.has(story.path);
  4711 | 
  4712 |   // The old guide routes have no visible native sidebar owner before their move.
  4713 |   // Capture those pages by URL; the after-state still requires keyboard discovery.
  4714 |   await page.goto(currentBeforeGuideCapture ? story.path : storybookIndexPath);
  4715 |   if (!currentBeforeGuideCapture) {
  4716 |     const routeLink = page.locator(`a[href="${story.path}"]`).first();
  4717 |     if (story.path.startsWith("/dev/storybook/components/guides/") && !(await routeLink.isVisible())) {
  4718 |       const guideFolder = page.locator("#psb-sidebar nav").getByText("Guides", { exact: true });
  4719 |       await expect(guideFolder, "Components/Guides must be discoverable in the native Storybook sidebar").toBeVisible();
  4720 |       await guideFolder.click();
  4721 |     }
  4722 |     await expect(routeLink, `${story.path} must be a native Storybook link`).toBeVisible();
  4723 |     await routeLink.focus();
  4724 |     await expect(routeLink, "native Storybook links must be keyboard reachable").toBeFocused();
  4725 |     await routeLink.press("Enter");
  4726 |   }
  4727 |   await page.waitForURL((url) => url.pathname === story.path);
  4728 |   await expect(page.locator("#psb-live-container")).toBeVisible();
  4729 |   if (currentBeforeGuideCapture) {
  4730 |     await inspectPageStoryDocumentation(page, story.path as keyof typeof pageStoryDocumentation);
  4731 |   } else if (hasThreadlinePreview) {
  4732 |     await expect(page.locator(".threadline-ui[data-tl-theme]:visible").first()).toBeVisible();
  4733 |   } else {
> 4734 |     expect(storySource).toContain("Storybook documentation only.");
       |                         ^ Error: expect(received).toContain(expected) // indexOf
  4735 |     await inspectPageStoryDocumentation(page, story.path as keyof typeof pageStoryDocumentation);
  4736 |     await expect(page.locator("#psb-doc-next").first()).toBeVisible();
  4737 |     await expect(page.locator(".threadline-ui[data-tl-theme]")).toHaveCount(0);
  4738 |   }
  4739 |   if (expectedContent) {
  4740 |     await expect(page.locator(".threadline-ui[data-tl-theme]:visible").first()).toContainText(expectedContent);
  4741 |   }
  4742 | 
  4743 |   const sourceOwners = story.sourceRefs.map((reference) => {
  4744 |     const source = readFileSync(resolve(repositoryRoot, reference.path), "utf8");
  4745 |     expect(source, `inventory locator ${reference.id} must resolve`).toContain(reference.locator);
  4746 |     return {
  4747 |       id: reference.id,
  4748 |       path: reference.path,
  4749 |       locator: reference.locator,
  4750 |       sha256: sha256(source),
  4751 |     };
  4752 |   });
  4753 |   const resources = await finishResourceCapture();
  4754 |   const servingIdentity = collectServingIdentity(page, story.path, resources);
  4755 |   assertServingIdentity(servingIdentity);
  4756 |   expect(servingIdentity.candidate.sourceDigests[story.sourcePath]).toMatch(/^[a-f0-9]{64}$/);
  4757 | 
  4758 |   const servingIdentityArtifact = await retainEvidence(
  4759 |     testInfo,
  4760 |     `phase261-${caseKey}-serving-identity.json`,
  4761 |     `${JSON.stringify(servingIdentity, null, 2)}\n`,
  4762 |     "application/json",
  4763 |     target,
  4764 |   );
  4765 |   const observations = [];
  4766 |   const screenshots = [];
  4767 |   for (const width of [320, 375, 1280]) {
  4768 |     await page.setViewportSize({ width, height: 900 });
  4769 |     for (const shellMode of ["light", "dark"] as const) {
  4770 |       await setStorybookColorMode(page, shellMode);
  4771 |       const layout = await page.evaluate(() => {
  4772 |         const documentWidth = document.documentElement.clientWidth;
  4773 |         const visiblePreviews = Array.from(
  4774 |           document.querySelectorAll<HTMLElement>(".threadline-ui[data-tl-theme]"),
  4775 |         ).filter((element) => {
  4776 |           const styles = getComputedStyle(element);
  4777 |           const bounds = element.getBoundingClientRect();
  4778 |           return (
  4779 |             styles.display !== "none" &&
  4780 |             styles.visibility !== "hidden" &&
  4781 |             bounds.width > 0 &&
  4782 |             bounds.height > 0
  4783 |           );
  4784 |         });
  4785 |         const previewRects = visiblePreviews.map((element) => {
  4786 |           const bounds = element.getBoundingClientRect();
  4787 |           return { left: bounds.left, right: bounds.right, width: bounds.width };
  4788 |         });
  4789 |         return {
  4790 |           viewportWidth: window.innerWidth,
  4791 |           documentWidth,
  4792 |           documentScrollWidth: document.documentElement.scrollWidth,
  4793 |           previewRects,
  4794 |           productThemes: visiblePreviews.map((element) => element.dataset.tlTheme ?? ""),
  4795 |           cssZoom: getComputedStyle(document.documentElement).zoom,
  4796 |           visualViewportScale: window.visualViewport?.scale ?? null,
  4797 |           devicePixelRatio: window.devicePixelRatio,
  4798 |         };
  4799 |       });
  4800 |       expect(layout.viewportWidth).toBe(width);
  4801 |       expect(layout.documentScrollWidth).toBeLessThanOrEqual(layout.documentWidth);
  4802 |       if (hasThreadlinePreview && !currentBeforeGuideCapture) {
  4803 |         expect(layout.previewRects.length).toBeGreaterThan(0);
  4804 |         expect(
  4805 |           layout.previewRects.every((bounds) => bounds.left >= -1 && bounds.right <= layout.documentWidth + 1),
  4806 |         ).toBe(true);
  4807 |         expect(layout.productThemes.every(Boolean)).toBe(true);
  4808 |       } else {
  4809 |         expect(layout.previewRects).toEqual([]);
  4810 |         expect(layout.productThemes).toEqual([]);
  4811 |       }
  4812 | 
  4813 |       const screenshot = await retainEvidence(
  4814 |         testInfo,
  4815 |         `phase261-${caseKey}-${width}-${shellMode}.png`,
  4816 |         await page.screenshot({ animations: "disabled", fullPage: true }),
  4817 |         "image/png",
  4818 |         target,
  4819 |       );
  4820 |       screenshots.push({ viewport: width, shellMode, path: screenshot });
  4821 |       observations.push({ shellMode, ...layout });
  4822 |     }
  4823 |   }
  4824 | 
  4825 |   const receipt = {
  4826 |     phase: 261,
  4827 |     captureState: target.state,
  4828 |     captureId: target.runId,
  4829 |     route: story.path,
  4830 |     previewBoundary: hasThreadlinePreview ? "threadline-ui" : "native-documentation",
  4831 |     sourceOwners,
  4832 |     servingAppIdentity: servingIdentity,
  4833 |     observations,
  4834 |     screenshots,
```