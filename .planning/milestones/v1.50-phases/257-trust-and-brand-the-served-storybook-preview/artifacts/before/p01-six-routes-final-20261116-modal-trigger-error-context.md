# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: operator-storybook.spec.ts >> operator Storybook maintainer lane >> renders the representative overlay story
- Location: tests/operator-storybook.spec.ts:1115:5

# Error details

```
Error: expect(locator).toBeVisible() failed

Locator: locator('.tl-modal__panel')
Expected: visible
Timeout: 15000ms
Error: element(s) not found

Call log:
  - Expect "toBeVisible" with timeout 15000ms
  - waiting for locator('.tl-modal__panel')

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
      - text:  Storybook
      - list:
        - listitem:  Data display
        - listitem:  Forms
        - listitem:  Foundations
        - listitem:  Groups
        - listitem:  Operations
        - listitem:
          - text:  Overlays
          - list:
            - listitem:
              - link "Disclosures":
                - /url: /dev/storybook/overlays/disclosures
            - listitem:
              - link "Drawer":
                - /url: /dev/storybook/overlays/drawer
            - listitem:
              - link "Modal":
                - /url: /dev/storybook/overlays/modal
        - listitem:  Patterns
        - listitem:  Primitives
        - listitem:  States
- link " - 1.2.0":
  - /url: https://github.com/phenixdigital/phoenix_storybook
- heading "Modal" [level=2]
- navigation:
  - link " Stories":
    - /url: "#"
  - link " Playground":
    - /url: "#"
  - link " Source":
    - /url: "#"
- link "Open the modal to inspect its keyboard and focus behavior.":
  - /url: "#default"
- link "Open in playground ":
  - /url: /dev/storybook/overlays/modal?tab=playground&variation_id=default
- heading "Destructive confirmation modal" [level=2]
- paragraph: An isolated, inert example of the permanent retention-prune confirmation.
- button "Review prune confirmation"
- dialog "Prune retention window permanently?":
  - heading "Prune retention window permanently?" [level=2]
  - paragraph: Type default exactly. This static preview documents focus and keyboard expectations only.
  - term: Audit Transaction
  - definition:
    - code: chg_00000000-00...ine-threadline-
    - button "Copy inert modal reference": Copy
    - group: Show full inert modal reference
  - term: Consequence
  - definition: Permanently deletes audit records older than the retention window.
  - text: Confirmation text
  - textbox "Confirmation text": default
  - button "Cancel"
  - button "Prune records permanently"
- text: "<.threadline_preview theme=\"dark\"> <.preview_section title=\"Destructive confirmation modal\" description=\"An isolated, inert example of the permanent retention-prune confirmation.\" > <button type=\"button\" class=\"tl-button tl-button--primary\" phx-click={JS.push(\"psb-assign\", value: %{show: true})} > Review prune confirmation </button> </.preview_section> <%= if @psb_variation_attrs[0][:show] do %> <.modal id=\"modal-story-single-default\" value=\"\" on_cancel={%JS{ops: [[\"push\", %{value: %{show: false, variation_id: :default}, event: \"psb-assign\"}]]}} show > <UI.Display.stack> <h2 id=\"modal-story-single-default-title\" class=\"tl-detail-header__title\"> Prune retention window permanently? </h2> <p id=\"modal-story-single-default-description\" class=\"tl-page__lede\"> Type default exactly. This static preview documents focus and keyboard expectations only. </p> <UI.Display.kv> <:item key=\"Audit Transaction\"> <UI.Display.ref value=\"chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline-\" kind=\"correlation\" copy_label=\"Copy inert modal reference\" /> </:item> <:item key=\"Consequence\">Permanently deletes audit records older than the retention window.</:item> </UI.Display.kv> <label class=\"tl-label\" for=\"storybook-prune-confirm\">Confirmation text</label> <input id=\"storybook-prune-confirm\" name=\"storybook_prune_confirm\" value=\"default\" class=\"tl-control\" data-tl-initial-focus /> <UI.Display.cluster justify=\"end\"> <button type=\"button\" class=\"tl-button tl-button--secondary\" phx-click={JS.push(\"psb-assign\", value: %{variation_id: :default, show: false})} > Cancel </button> <button type=\"button\" class=\"tl-button tl-button--danger\">Prune records permanently</button> </UI.Display.cluster> </UI.Display.stack> </.modal> <% end %> </.threadline_preview>"
```

# Test source

```ts
  954  |   }
  955  | }
  956  |
  957  | async function collectReportedStoryScenario(
  958  |   page: Page,
  959  |   story: { category: string; path: string; marker: string },
  960  |   testInfo: TestInfo,
  961  | ) {
  962  |   let scenario: Record<string, unknown>;
  963  |
  964  |   switch (story.path) {
  965  |     case "/dev/storybook/data_display/data_table": {
  966  |       const table = page.locator(".tl-table-wrap table").first();
  967  |       const tableText = (await table.innerText()).trim();
  968  |       const panels = await page
  969  |         .locator("#storybook-data-panel, #storybook-loading-panel, #storybook-empty-panel, #storybook-error-panel")
  970  |         .evaluateAll((elements) =>
  971  |           elements.map((element) => ({
  972  |             id: element.id,
  973  |             className: typeof element.className === "string" ? element.className : "",
  974  |             text: (element.textContent ?? "").trim().replace(/\s+/g, " "),
  975  |           })),
  976  |         );
  977  |
  978  |       scenario = {
  979  |         populatedTableText: tableText,
  980  |         panelProjections: panels,
  981  |         statesInStoryText: await page.locator(".threadline-ui[data-tl-theme]").first().innerText(),
  982  |       };
  983  |       break;
  984  |     }
  985  |     case "/dev/storybook/forms/field": {
  986  |       const manualError = page.locator("#manual-subject-error");
  987  |       await expect(manualError).toBeVisible();
  988  |       await expect(manualError).toHaveText("Error text stays adjacent to the field.");
  989  |       scenario = await page.locator(".threadline-ui[data-tl-theme]").first().evaluate((root) => ({
  990  |         errorSummary: root.querySelector("#storybook-error-summary")?.textContent?.trim() ?? null,
  991  |         errors: Array.from(root.querySelectorAll<HTMLElement>(".tl-error")).map((element) => {
  992  |           const bounds = element.getBoundingClientRect();
  993  |           const parent = element.parentElement;
  994  |           const parentBounds = parent?.getBoundingClientRect();
  995  |           return {
  996  |             id: element.id || null,
  997  |             text: (element.innerText || element.textContent || "").trim(),
  998  |             className: element.className,
  999  |             fieldContainer: parent?.className ?? null,
  1000 |             rect: { x: bounds.x, y: bounds.y, width: bounds.width, height: bounds.height },
  1001 |             fieldRect: parentBounds
  1002 |               ? { x: parentBounds.x, y: parentBounds.y, width: parentBounds.width, height: parentBounds.height }
  1003 |               : null,
  1004 |           };
  1005 |         }),
  1006 |       }));
  1007 |       break;
  1008 |     }
  1009 |     case "/dev/storybook/foundations/index": {
  1010 |       scenario = {
  1011 |         foundationText: await page.locator(".threadline-ui[data-tl-theme='dark']").innerText(),
  1012 |         typographySample: await page.locator(".threadline-ui[data-tl-theme='dark'] .tl-card").filter({
  1013 |           hasText: "Body text stays readable at 16px",
  1014 |         }).innerText(),
  1015 |       };
  1016 |       break;
  1017 |     }
  1018 |     case "/dev/storybook/groups/operator_groups": {
  1019 |       const modalLink = page.getByRole("link", { name: "Review the modal interaction", exact: true });
  1020 |       await expect(modalLink).toHaveAttribute("href", "/dev/storybook/overlays/modal");
  1021 |       const modalCount = await page.locator(".tl-modal__panel").count();
  1022 |       const dialogCount = await page.getByRole("dialog").count();
  1023 |       expect(modalCount, "the Groups route must not open the separate Modal story").toBe(0);
  1024 |       expect(dialogCount, "the Groups route must not block on an unrelated dialog").toBe(0);
  1025 |       scenario = {
  1026 |         modalLink: { text: await modalLink.innerText(), href: await modalLink.getAttribute("href") },
  1027 |         unrelatedModalPanels: modalCount,
  1028 |         unrelatedDialogs: dialogCount,
  1029 |       };
  1030 |       break;
  1031 |     }
  1032 |     case "/dev/storybook/operations/exports": {
  1033 |       const scenes = await page.locator('section[aria-label^="Export "]').evaluateAll((sections) =>
  1034 |         sections.map((section) => ({
  1035 |           label: section.getAttribute("aria-label"),
  1036 |           text: (section.innerText || section.textContent || "").trim().replace(/\s+/g, " "),
  1037 |           statuses: Array.from(section.querySelectorAll<HTMLElement>("[role=status], [role=alert]")).map((element) => ({
  1038 |             role: element.getAttribute("role"),
  1039 |             text: (element.innerText || element.textContent || "").trim().replace(/\s+/g, " "),
  1040 |           })),
  1041 |         })),
  1042 |       );
  1043 |       scenario = { staticExportScenes: scenes };
  1044 |       break;
  1045 |     }
  1046 |     case "/dev/storybook/overlays/modal": {
  1047 |       const panel = page.locator(".tl-modal__panel");
  1048 |       const trigger = page.getByRole("button", { name: "Review prune confirmation", exact: true });
  1049 |       const initiallyOpen = await panel.count();
  1050 |       await expect(trigger).toBeVisible();
  1051 |       expect(initiallyOpen, "the Modal story must enter closed").toBe(0);
  1052 |
  1053 |       await trigger.click();
> 1054 |       await expect(panel).toBeVisible();
       |                           ^ Error: expect(locator).toBeVisible() failed
  1055 |       const openState = {
  1056 |         title: await panel.locator("h2").innerText(),
  1057 |         text: (await panel.innerText()).trim().replace(/\s+/g, " "),
  1058 |         buttons: await panel.getByRole("button").allTextContents(),
  1059 |         url: page.url(),
  1060 |       };
  1061 |       const openScreenshot = await retainEvidence(
  1062 |         testInfo,
  1063 |         "modal-open-before.png",
  1064 |         await page.screenshot({ animations: "disabled" }),
  1065 |         "image/png",
  1066 |       );
  1067 |       const cancel = panel.getByRole("button", { name: "Cancel", exact: true });
  1068 |       await cancel.click();
  1069 |       await expect(panel).toHaveCount(0);
  1070 |       scenario = {
  1071 |         initialState: { openPanels: initiallyOpen, trigger: await trigger.innerText() },
  1072 |         openedState: openState,
  1073 |         cancel: { closedAfterClick: true, actionButtonClicked: false },
  1074 |         openScreenshot,
  1075 |       };
  1076 |       break;
  1077 |     }
  1078 |     default:
  1079 |       scenario = { route: story.path, observed: false };
  1080 |   }
  1081 |
  1082 |   const artifact = await retainEvidence(
  1083 |     testInfo,
  1084 |     `${story.category}-scenario.json`,
  1085 |     `${JSON.stringify({ route: story.path, fixtureMarker: story.marker, ...scenario }, null, 2)}\n`,
  1086 |     "application/json",
  1087 |   );
  1088 |   return { ...scenario, artifact };
  1089 | }
  1090 |
  1091 | test.describe("operator Storybook maintainer lane", () => {
  1092 |   test("light/system Playwright lane includes only the bounded Storybook smoke", () => {
  1093 |     const config = readFileSync(resolve(process.cwd(), "playwright.config.ts"), "utf8");
  1094 |
  1095 |     expect(config).toContain("desktop-chromium-light");
  1096 |     expect(config).toContain("operator-storybook\\.spec\\.ts");
  1097 |     expect(config).not.toContain("operator-.*\\.spec\\.ts");
  1098 |   });
  1099 |
  1100 |   test("renders the Storybook index with local assets and Threadline framing", async ({
  1101 |     page,
  1102 |   }) => {
  1103 |     await page.goto(storybookIndexPath);
  1104 |
  1105 |     await expect(page).toHaveURL(/\/dev\/storybook/);
  1106 |     await expect(page.locator("body")).toContainText(/Storybook|Threadline/i);
  1107 |     await expect(
  1108 |       page.locator(
  1109 |         '[href*="/dev/storybook/assets"], [src*="/dev/storybook/assets"]',
  1110 |       ).first(),
  1111 |     ).toBeAttached();
  1112 |   });
  1113 |
  1114 |   for (const story of representativeStories) {
  1115 |     test(`renders the representative ${story.category} story`, async ({ page }, testInfo) => {
  1116 |       if (reportedStoryPaths.has(story.path)) {
  1117 |         await page.setViewportSize({ width: 1280, height: 900 });
  1118 |         const finishResourceCapture = beginResourceCapture(page);
  1119 |         await page.goto(story.path);
  1120 |         const resources = await finishResourceCapture();
  1121 |         const identity = collectServingIdentity(page, story.path, resources);
  1122 |         const identityArtifact = await retainEvidence(
  1123 |           testInfo,
  1124 |           `${story.category}-process-and-source.json`,
  1125 |           `${JSON.stringify(identity, null, 2)}\n`,
  1126 |           "application/json",
  1127 |         );
  1128 |
  1129 |         console.info(`[phase-257 identity] ${identityArtifact} ${JSON.stringify(identity.listener)}`);
  1130 |         assertServingIdentity(identity);
  1131 |
  1132 |         await page.locator(".threadline-ui[data-tl-theme]").first().waitFor({ state: "visible" });
  1133 |         const inlineAssets = await collectServedInlineAssets(page);
  1134 |         const inlineAssetsArtifact = await retainEvidence(
  1135 |           testInfo,
  1136 |           `${story.category}-inline-assets.json`,
  1137 |           `${JSON.stringify(inlineAssets, null, 2)}\n`,
  1138 |           "application/json",
  1139 |         );
  1140 |         assertServedInlineAssets(inlineAssets);
  1141 |
  1142 |         let foundationProofArtifact: string | null = null;
  1143 |         if (story.path === "/dev/storybook/foundations/index") {
  1144 |           const foundationProof = await collectFoundationProof(page, story.path, resources);
  1145 |           foundationProofArtifact = await retainEvidence(
  1146 |             testInfo,
  1147 |             "foundation-render-and-brand.json",
  1148 |             `${JSON.stringify(foundationProof, null, 2)}\n`,
  1149 |             "application/json",
  1150 |           );
  1151 |           assertFoundationProof(foundationProof);
  1152 |         }
  1153 |
  1154 |         await expect(page.locator(".threadline-ui[data-tl-theme]").first()).toHaveAttribute(
```
