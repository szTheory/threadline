# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: operator-storybook.spec.ts >> operator Storybook maintainer lane >> Phase260 focused component guide (states/data_state)
- Location: tests/operator-storybook.spec.ts:4742:1

# Error details

```
Error: expect(locator).toBeVisible() failed

Locator: getByText('Semantic state owners', { exact: true })
Expected: visible
Error: strict mode violation: getByText('Semantic state owners', { exact: true }) resolved to 2 elements:
    1) <p>Semantic state owners</p> aka getByRole('paragraph').filter({ hasText: 'Semantic state owners' })
    2) <h1>Semantic state owners</h1> aka getByRole('heading', { name: 'Semantic state owners' })

Call log:
  - Expect "toBeVisible" with timeout 15000ms
  - waiting for getByText('Semantic state owners', { exact: true })

```

# Page snapshot

```yaml
- generic [active]:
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
      - text:   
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
              - generic [ref=e21]: Storybook
            - list [ref=e22]:
              - listitem [ref=e23]:
                - generic [ref=e24] [cursor=pointer]:
                  - generic [ref=e25]: 
                  - generic [ref=e26]: Components
              - listitem [ref=e27]:
                - generic [ref=e28] [cursor=pointer]:
                  - generic [ref=e29]: 
                  - generic [ref=e30]: Data display
              - listitem [ref=e31]:
                - generic [ref=e32] [cursor=pointer]:
                  - generic [ref=e33]: 
                  - generic [ref=e34]: Forms
              - listitem [ref=e35]:
                - generic [ref=e36] [cursor=pointer]:
                  - generic [ref=e37]: 
                  - generic [ref=e38]: Foundations
              - listitem [ref=e39]:
                - generic [ref=e40] [cursor=pointer]:
                  - generic [ref=e41]: 
                  - generic [ref=e42]: Groups
              - listitem [ref=e43]:
                - generic [ref=e44] [cursor=pointer]:
                  - generic [ref=e45]: 
                  - generic [ref=e46]: Operations
              - listitem [ref=e47]:
                - generic [ref=e48] [cursor=pointer]:
                  - generic [ref=e49]: 
                  - generic [ref=e50]: Overlays
              - listitem [ref=e51]:
                - generic [ref=e52] [cursor=pointer]:
                  - generic [ref=e53]: 
                  - generic [ref=e54]: Patterns
              - listitem [ref=e55]:
                - generic [ref=e56] [cursor=pointer]:
                  - generic [ref=e57]: 
                  - generic [ref=e58]: Primitives
              - listitem [ref=e59]:
                - generic [ref=e60] [cursor=pointer]:
                  - generic [ref=e61]: 
                  - generic [ref=e62]: States
                - list [ref=e63]:
                  - listitem [ref=e64]:
                    - link "Data State" [ref=e66] [cursor=pointer]:
                      - /url: /dev/storybook/states/data_state
                  - listitem [ref=e67]:
                    - link "Fallback" [ref=e69] [cursor=pointer]:
                      - /url: /dev/storybook/states/fallback
                  - listitem [ref=e70]:
                    - link "Loading" [ref=e72] [cursor=pointer]:
                      - /url: /dev/storybook/states/loading
                  - listitem [ref=e73]:
                    - link "No Data" [ref=e75] [cursor=pointer]:
                      - /url: /dev/storybook/states/no_data
                  - listitem [ref=e76]:
                    - link "Permission" [ref=e78] [cursor=pointer]:
                      - /url: /dev/storybook/states/permission
                  - listitem [ref=e79]:
                    - link "Pruned" [ref=e81] [cursor=pointer]:
                      - /url: /dev/storybook/states/pruned
                  - listitem [ref=e82]:
                    - link "Redacted" [ref=e84] [cursor=pointer]:
                      - /url: /dev/storybook/states/redacted
                  - listitem [ref=e85]:
                    - link "Unavailable" [ref=e87] [cursor=pointer]:
                      - /url: /dev/storybook/states/unavailable
      - link " - 1.2.0" [ref=e89] [cursor=pointer]:
        - /url: https://github.com/phenixdigital/phoenix_storybook
        - generic [ref=e90]: 
        - text: "- 1.2.0"
      - text:   
    - text:                                                                                                      
    - generic [ref=e92]:
      - generic [ref=e93]:
        - heading "Data State" [level=2] [ref=e95]
        - paragraph [ref=e97]: Semantic state owners
        - generic [ref=e98]:
          - text: 
          - generic [ref=e99] [cursor=pointer]:
            - generic [ref=e100]: 
            - text: Read less
          - paragraph [ref=e103]:
            - code [ref=e104]: UI.Data.data_state/1
            - text: dispatches to focused stories so each state can be reviewed and linked independently. These links document static production-renderer examples; they do not exercise mounted authorization, database reads, refresh, or host state.
      - main [ref=e106]:
        - heading "Semantic state owners" [level=1] [ref=e107]
        - paragraph [ref=e108]: Browse each production state separately. This guide contains Storybook documentation only.
        - heading "Data states" [level=2] [ref=e109]
        - list [ref=e110]:
          - listitem [ref=e111]:
            - link "Loading" [ref=e112] [cursor=pointer]:
              - /url: /dev/storybook/states/loading
          - listitem [ref=e113]:
            - link "No Data" [ref=e114] [cursor=pointer]:
              - /url: /dev/storybook/states/no_data
          - listitem [ref=e115]:
            - link "Permission" [ref=e116] [cursor=pointer]:
              - /url: /dev/storybook/states/permission
          - listitem [ref=e117]:
            - link "Unavailable" [ref=e118] [cursor=pointer]:
              - /url: /dev/storybook/states/unavailable
          - listitem [ref=e119]:
            - link "Redacted" [ref=e120] [cursor=pointer]:
              - /url: /dev/storybook/states/redacted
          - listitem [ref=e121]:
            - link "Pruned" [ref=e122] [cursor=pointer]:
              - /url: /dev/storybook/states/pruned
          - listitem [ref=e123]:
            - link "Fallback error" [ref=e124] [cursor=pointer]:
              - /url: /dev/storybook/states/fallback
        - heading "Component owners" [level=2] [ref=e125]
        - list [ref=e126]:
          - listitem [ref=e127]:
            - link "Empty State" [ref=e128] [cursor=pointer]:
              - /url: /dev/storybook/components/data/empty_state
          - listitem [ref=e129]:
            - link "Error State" [ref=e130] [cursor=pointer]:
              - /url: /dev/storybook/components/data/error_state
          - listitem [ref=e131]:
            - link "Stale Banner" [ref=e132] [cursor=pointer]:
              - /url: /dev/storybook/components/data/stale_banner
          - listitem [ref=e133]:
            - 'link "Key Value: null and timezone boundaries" [ref=e134] [cursor=pointer]':
              - /url: /dev/storybook/components/display/kv
          - listitem [ref=e135]:
            - 'link "Pager: zero, one, many, and pagination boundaries" [ref=e136] [cursor=pointer]':
              - /url: /dev/storybook/components/page/pager
          - listitem [ref=e137]:
            - 'link "Data Table: zero and populated rows" [ref=e138] [cursor=pointer]':
              - /url: /dev/storybook/components/data/data_table
```

# Test source

```ts
  1029 | 
  1030 |   await expect(preview).toBeVisible();
  1031 |   await expect(preview).toHaveAttribute("data-tl-theme", /^(dark|light|system)$/);
  1032 |   await expect(preview).toContainText(marker);
  1033 |   await expectNoHorizontalOverflow(page);
  1034 | }
  1035 | 
  1036 | async function expectRepresentativeStory(
  1037 |   page: Page,
  1038 |   story: { path: string; marker: string },
  1039 | ) {
  1040 |   if (story.path === "/dev/storybook/data_display/data_table") {
  1041 |     const readMore = page.locator("#psb-read-more");
  1042 |     if (await readMore.isVisible()) await readMore.click();
  1043 |     const docBody = page.locator("#psb-doc-next").first();
  1044 |     await expect(docBody).toContainText(story.marker);
  1045 |     const purpose = page.getByText(story.marker, { exact: true });
  1046 |     expect(await purpose.evaluate((element) => element.closest(".threadline-ui") === null)).toBe(true);
  1047 |     await expect(page.locator(".threadline-ui")).toHaveCount(0);
  1048 |     await expectNoHorizontalOverflow(page);
  1049 |     return;
  1050 |   }
  1051 | 
  1052 |   await expectThreadlinePreview(page, story.marker);
  1053 | }
  1054 | 
  1055 | async function inspectOverlayNativeDocumentation(page: Page, storyPath: keyof typeof overlayNativeDocumentation, requireBoundary: boolean) {
  1056 |   const copy = overlayNativeDocumentation[storyPath];
  1057 |   const purpose = page.getByText(copy.purpose, { exact: true });
  1058 |   const docBody = page.locator("#psb-doc-next .psb-doc").first();
  1059 |   const variationBlock = page.locator(".psb-variation-block").first();
  1060 |   const variation = variationBlock.locator(".psb-variation-anchor-link");
  1061 |   const note = variationBlock.locator(".psb-doc");
  1062 |   const outsideThreadlineTheme = async (locator: Locator) =>
  1063 |     (await locator.count()) === 1 && locator.evaluate((element) => element.closest(".threadline-ui") === null);
  1064 | 
  1065 |   if (requireBoundary) {
  1066 |     const readMore = page.locator("#psb-read-more");
  1067 |     await expect(readMore, "native component docs keep their expandable body in Storybook chrome").toBeVisible();
  1068 |     await readMore.click();
  1069 |     await expect(page.locator("#psb-doc-next")).toBeVisible();
  1070 |     await expect(purpose).toHaveCount(1);
  1071 |     await expect(purpose).toBeVisible();
  1072 |     await expect(docBody).toContainText(copy.provenance);
  1073 |     await expect(docBody).toContainText(copy.limitation);
  1074 |     await expect(variation).toContainText(copy.variation);
  1075 |     await expect(note).toContainText(copy.note);
  1076 | 
  1077 |     for (const { label, locator } of [
  1078 |       { label: "component purpose", locator: purpose },
  1079 |       { label: "component provenance and limitations", locator: docBody },
  1080 |       { label: "variation description", locator: variation },
  1081 |       { label: "variation note", locator: note },
  1082 |     ]) {
  1083 |       expect(await outsideThreadlineTheme(locator), `${label} must remain outside .threadline-ui`).toBe(true);
  1084 |     }
  1085 |   }
  1086 | 
  1087 |   return {
  1088 |     purpose: {
  1089 |       text: (await purpose.count()) === 1 ? await purpose.innerText() : null,
  1090 |       count: await purpose.count(),
  1091 |       outsideThreadlineTheme: await outsideThreadlineTheme(purpose),
  1092 |     },
  1093 |     docBody: {
  1094 |       text: (await docBody.count()) === 1 ? await docBody.innerText() : null,
  1095 |       count: await docBody.count(),
  1096 |       outsideThreadlineTheme: await outsideThreadlineTheme(docBody),
  1097 |     },
  1098 |     variation: {
  1099 |       text: (await variation.count()) === 1 ? await variation.innerText() : null,
  1100 |       count: await variation.count(),
  1101 |       outsideThreadlineTheme: await outsideThreadlineTheme(variation),
  1102 |     },
  1103 |     note: {
  1104 |       text: (await note.count()) === 1 ? await note.innerText() : null,
  1105 |       count: await note.count(),
  1106 |       outsideThreadlineTheme: await outsideThreadlineTheme(note),
  1107 |     },
  1108 |   };
  1109 | }
  1110 | 
  1111 | async function inspectPageStoryDocumentation(page: Page, storyPath: keyof typeof pageStoryDocumentation) {
  1112 |   const copy = pageStoryDocumentation[storyPath];
  1113 |   const openPreviewModal = page.locator(".threadline-ui .tl-modal-container.tl-overlay-visible");
  1114 |   if (await openPreviewModal.count()) {
  1115 |     await page.keyboard.press("Escape");
  1116 |     await expect(openPreviewModal, "close the static preview overlay before reading Storybook chrome").toBeHidden();
  1117 |   }
  1118 | 
  1119 |   const readMore = page.locator("#psb-read-more");
  1120 |   if (await readMore.isVisible()) await readMore.click();
  1121 | 
  1122 |   const docBody = page.locator("#psb-doc-next").first();
  1123 |   const purpose = page.getByText(copy.purpose, { exact: true });
  1124 |   const outsideThreadlineTheme = async (locator: Locator) =>
  1125 |     (await locator.count()) === 1 && locator.evaluate((element) => element.closest(".threadline-ui") === null);
  1126 | 
  1127 |   await expect(docBody).toContainText(copy.provenance);
  1128 |   await expect(docBody).toContainText(copy.limitation);
> 1129 |   await expect(purpose).toBeVisible();
       |                         ^ Error: expect(locator).toBeVisible() failed
  1130 |   expect(await outsideThreadlineTheme(purpose), "story purpose must remain in Storybook documentation").toBe(true);
  1131 |   expect(await outsideThreadlineTheme(docBody), "Storybook documentation must remain outside .threadline-ui").toBe(true);
  1132 |   await expect(page.locator(".threadline-ui").getByText(copy.purpose, { exact: true })).toHaveCount(0);
  1133 | 
  1134 |   return {
  1135 |     purpose: { text: await purpose.innerText(), outsideThreadlineTheme: await outsideThreadlineTheme(purpose) },
  1136 |     docBody: {
  1137 |       text: await docBody.innerText(),
  1138 |       provenance: copy.provenance,
  1139 |       limitation: copy.limitation,
  1140 |       outsideThreadlineTheme: await outsideThreadlineTheme(docBody),
  1141 |     },
  1142 |   };
  1143 | }
  1144 | 
  1145 | async function isNativeStoryDocumentation(locator: Locator) {
  1146 |   return (await locator.count()) === 1 && locator.evaluate((element) => element.closest(".threadline-ui") === null);
  1147 | }
  1148 | 
  1149 | async function runMisplacedDocumentationNegativeControl(page: Page) {
  1150 |   const markerText = "Phase 259 misplaced Storybook documentation control";
  1151 |   const preview = page.locator(".threadline-ui[data-tl-theme]").first();
  1152 | 
  1153 |   await preview.evaluate((root, text) => {
  1154 |     const marker = document.createElement("p");
  1155 |     marker.dataset.phase259BoundaryNegativeControl = "true";
  1156 |     marker.textContent = text;
  1157 |     root.append(marker);
  1158 |   }, markerText);
  1159 | 
  1160 |   const injectedDocumentation = page.getByText(markerText, { exact: true });
  1161 |   const acceptedAsNative = await isNativeStoryDocumentation(injectedDocumentation);
  1162 |   expect(acceptedAsNative, "documentation injected into .threadline-ui must be rejected as native").toBe(false);
  1163 | 
  1164 |   return { markerText, acceptedAsNative, rejectedInsideProductPreview: true };
  1165 | }
  1166 | 
  1167 | async function inspectVisibleStoryText(locator: Locator, expectedText: string) {
  1168 |   const count = await locator.count();
  1169 |   if (count !== 1) {
  1170 |     return { count, textMatches: false, visible: false, renderedText: "", box: null, textRectCount: 0 };
  1171 |   }
  1172 | 
  1173 |   return locator.evaluate((element, expected) => {
  1174 |     const normalize = (value: string) => value.replace(/\s+/g, " ").trim();
  1175 |     const renderedText = normalize((element as HTMLElement).innerText || element.textContent || "");
  1176 |     const bounds = element.getBoundingClientRect();
  1177 |     const range = document.createRange();
  1178 |     range.selectNodeContents(element);
  1179 |     const textRects = Array.from(range.getClientRects()).filter((rect) => rect.width > 0 && rect.height > 0);
  1180 |     let visibleAncestors = true;
  1181 | 
  1182 |     for (let ancestor: Element | null = element; ancestor; ancestor = ancestor.parentElement) {
  1183 |       const style = getComputedStyle(ancestor);
  1184 |       if (style.display === "none" || ["hidden", "collapse"].includes(style.visibility) || Number(style.opacity) <= 0) {
  1185 |         visibleAncestors = false;
  1186 |         break;
  1187 |       }
  1188 |     }
  1189 | 
  1190 |     return {
  1191 |       count: 1,
  1192 |       textMatches: renderedText.includes(normalize(expected)),
  1193 |       visible: visibleAncestors && bounds.width > 0 && bounds.height > 0 && textRects.length > 0,
  1194 |       renderedText,
  1195 |       box: { x: bounds.x, y: bounds.y, width: bounds.width, height: bounds.height },
  1196 |       textRectCount: textRects.length,
  1197 |     };
  1198 |   }, expectedText);
  1199 | }
  1200 | 
  1201 | async function assertRequiredStoryText(locator: Locator, expectedText: string, description: string) {
  1202 |   const observation = await inspectVisibleStoryText(locator, expectedText);
  1203 |   expect.soft(observation.count, `${description} must exist exactly once`).toBe(1);
  1204 |   expect.soft(
  1205 |     observation.textMatches && observation.visible && observation.textRectCount > 0,
  1206 |     `${description} must contain visible rendered text: ${JSON.stringify(observation)}`,
  1207 |   ).toBe(true);
  1208 |   return observation;
  1209 | }
  1210 | 
  1211 | async function runHiddenStoryTextNegativeControl(locator: Locator, expectedText: string) {
  1212 |   if ((await locator.count()) !== 1) return { passed: false, reason: "target count was not one" };
  1213 | 
  1214 |   const previousStyle = await locator.evaluate((element) => ({
  1215 |     display: (element as HTMLElement).style.getPropertyValue("display"),
  1216 |     priority: (element as HTMLElement).style.getPropertyPriority("display"),
  1217 |   }));
  1218 | 
  1219 |   try {
  1220 |     await locator.evaluate((element) => (element as HTMLElement).style.setProperty("display", "none"));
  1221 |     const hiddenObservation = await inspectVisibleStoryText(locator, expectedText);
  1222 |     return { passed: !hiddenObservation.visible, hiddenObservation };
  1223 |   } finally {
  1224 |     await locator.evaluate((element, previous) => {
  1225 |       const style = (element as HTMLElement).style;
  1226 |       if (previous.display) style.setProperty("display", previous.display, previous.priority);
  1227 |       else style.removeProperty("display");
  1228 |     }, previousStyle);
  1229 |   }
```