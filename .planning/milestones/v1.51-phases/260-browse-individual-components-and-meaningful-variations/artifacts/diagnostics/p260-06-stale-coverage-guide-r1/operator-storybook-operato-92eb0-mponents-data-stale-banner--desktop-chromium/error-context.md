# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: operator-storybook.spec.ts >> operator Storybook maintainer lane >> Phase260 focused component Stale Banner (components/data/stale_banner)
- Location: tests/operator-storybook.spec.ts:4174:3

# Error details

```
Error: Phase260 captures must identify a committed clean source revision

expect(received).toEqual(expected) // deep equality

- Expected  - 1
+ Received  + 3

- Array []
+ Array [
+   "M examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts",
+ ]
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
              - generic [ref=e21]: Storybook
            - list [ref=e22]:
              - listitem [ref=e23]:
                - generic [ref=e24] [cursor=pointer]:
                  - generic [ref=e25]: 
                  - generic [ref=e26]: Components
                - list [ref=e27]:
                  - listitem [ref=e28]:
                    - generic [ref=e29] [cursor=pointer]:
                      - generic [ref=e30]: 
                      - generic [ref=e31]: Actions
                  - listitem [ref=e32]:
                    - generic [ref=e33] [cursor=pointer]:
                      - generic [ref=e34]: 
                      - generic [ref=e35]: Data
                    - list [ref=e36]:
                      - listitem [ref=e37]:
                        - link "Coverage Verdict" [ref=e39] [cursor=pointer]:
                          - /url: /dev/storybook/components/data/coverage_verdict
                      - listitem [ref=e40]:
                        - link "Data Panel" [ref=e42] [cursor=pointer]:
                          - /url: /dev/storybook/components/data/data_panel
                      - listitem [ref=e43]:
                        - link "Data Table" [ref=e45] [cursor=pointer]:
                          - /url: /dev/storybook/components/data/data_table
                      - listitem [ref=e46]:
                        - link "Stale Banner" [ref=e48] [cursor=pointer]:
                          - /url: /dev/storybook/components/data/stale_banner
                  - listitem [ref=e49]:
                    - generic [ref=e50] [cursor=pointer]:
                      - generic [ref=e51]: 
                      - generic [ref=e52]: Display
                  - listitem [ref=e53]:
                    - generic [ref=e54] [cursor=pointer]:
                      - generic [ref=e55]: 
                      - generic [ref=e56]: Forms
                  - listitem [ref=e57]:
                    - generic [ref=e58] [cursor=pointer]:
                      - generic [ref=e59]: 
                      - generic [ref=e60]: Page
              - listitem [ref=e61]:
                - generic [ref=e62] [cursor=pointer]:
                  - generic [ref=e63]: 
                  - generic [ref=e64]: Data display
              - listitem [ref=e65]:
                - generic [ref=e66] [cursor=pointer]:
                  - generic [ref=e67]: 
                  - generic [ref=e68]: Forms
              - listitem [ref=e69]:
                - generic [ref=e70] [cursor=pointer]:
                  - generic [ref=e71]: 
                  - generic [ref=e72]: Foundations
              - listitem [ref=e73]:
                - generic [ref=e74] [cursor=pointer]:
                  - generic [ref=e75]: 
                  - generic [ref=e76]: Groups
              - listitem [ref=e77]:
                - generic [ref=e78] [cursor=pointer]:
                  - generic [ref=e79]: 
                  - generic [ref=e80]: Operations
              - listitem [ref=e81]:
                - generic [ref=e82] [cursor=pointer]:
                  - generic [ref=e83]: 
                  - generic [ref=e84]: Overlays
              - listitem [ref=e85]:
                - generic [ref=e86] [cursor=pointer]:
                  - generic [ref=e87]: 
                  - generic [ref=e88]: Patterns
              - listitem [ref=e89]:
                - generic [ref=e90] [cursor=pointer]:
                  - generic [ref=e91]: 
                  - generic [ref=e92]: Primitives
              - listitem [ref=e93]:
                - generic [ref=e94] [cursor=pointer]:
                  - generic [ref=e95]: 
                  - generic [ref=e96]: States
      - link " - 1.2.0" [ref=e98] [cursor=pointer]:
        - /url: https://github.com/phenixdigital/phoenix_storybook
        - generic [ref=e99]: 
        - text: "- 1.2.0"
      - text:   
    - text:                                                                                     
    - generic [ref=e101]:
      - generic [ref=e102]:
        - generic [ref=e103]:
          - heading "Stale Banner" [level=2] [ref=e104]
          - navigation [ref=e106]:
            - link " Stories" [ref=e107] [cursor=pointer]:
              - /url: "#"
              - generic [ref=e108]:
                - generic [ref=e109]: 
                - generic [ref=e110]: Stories
            - link " Playground" [ref=e111] [cursor=pointer]:
              - /url: "#"
              - generic [ref=e112]:
                - generic [ref=e113]: 
                - text: Playground
            - link " Source" [ref=e114] [cursor=pointer]:
              - /url: "#"
              - generic [ref=e115]:
                - generic [ref=e116]: 
                - text: Source
        - paragraph [ref=e118]: Stale Banner component variations
        - generic [ref=e119]:
          - generic [ref=e120] [cursor=pointer]:
            - generic [ref=e121]: 
            - text: Read more
          - text: 
      - generic [ref=e122]:
        - generic [ref=e123]:
          - generic [ref=e124]:
            - link "Last-known Timeline data with the fixed stale timestamp." [ref=e125] [cursor=pointer]:
              - /url: "#ordinary"
              - text:  Last-known Timeline data with the fixed stale timestamp.
            - text: 
          - paragraph [ref=e127]: Uses the existing ordinary stale fixture and its Timeline label.
          - status [ref=e132]:
            - img [ref=e133]
            - text: Could not refresh - showing last known Timeline entries from 2026-06-27 01:12:00Z. Retry.
          - generic [ref=e138]:
            - text: 
            - generic [ref=e139]: <.threadline_preview theme="dark"> <.stale_banner as_of="2026-06-27 01:12:00Z" object_label="Timeline entries"/> </.threadline_preview>
        - generic [ref=e140]:
          - generic [ref=e141]:
            - link "The stale warning wraps a long Audit Transaction summary label." [ref=e142] [cursor=pointer]:
              - /url: "#long-object-label"
              - text:  The stale warning wraps a long Audit Transaction summary label.
            - text: 
          - paragraph [ref=e144]: Keeps the complete long_string fixture visible without implying a live refresh.
          - status [ref=e149]:
            - img [ref=e150]
            - text: Could not refresh - showing last known Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer. from 2026-06-27 01:12:00Z. Retry.
          - generic [ref=e155]:
            - text: 
            - generic [ref=e156]: <.threadline_preview theme="dark"> <.stale_banner as_of="2026-06-27 01:12:00Z" object_label="Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer." /> </.threadline_preview>
```

# Test source

```ts
  4086 |         initialState: { openPanels: initiallyOpen, trigger: await trigger.innerText() },
  4087 |         nativeDocumentation,
  4088 |         openedState: {
  4089 |           title: "Audit filter drawer",
  4090 |           action: "ticket.reopened",
  4091 |           visibleLayers,
  4092 |           route: initialRoute,
  4093 |         },
  4094 |         closePaths: { applyFilters: { closed: true, routeUnchanged: true } },
  4095 |         shellScreenshot,
  4096 |         openScreenshot,
  4097 |       };
  4098 |       break;
  4099 |     }
  4100 |     default:
  4101 |       scenario = { route: story.path, observed: false };
  4102 |   }
  4103 | 
  4104 |   const artifact = await retainEvidence(
  4105 |     testInfo,
  4106 |     `${story.category}-scenario.json`,
  4107 |     `${JSON.stringify({ route: story.path, fixtureMarker: story.marker, ...scenario }, null, 2)}\n`,
  4108 |     "application/json",
  4109 |     evidenceTarget,
  4110 |   );
  4111 |   return { ...scenario, artifact };
  4112 | }
  4113 | 
  4114 | test.describe("operator Storybook maintainer lane", () => {
  4115 |   test("light/system Playwright lane includes only the bounded Storybook smoke", () => {
  4116 |     const config = readFileSync(resolve(process.cwd(), "playwright.config.ts"), "utf8");
  4117 | 
  4118 |     expect(config).toContain("desktop-chromium-light");
  4119 |     expect(config).toContain("operator-storybook\\.spec\\.ts");
  4120 |     expect(config).not.toContain("operator-.*\\.spec\\.ts");
  4121 |   });
  4122 | 
  4123 |   test("renders the Storybook index with local assets and Threadline framing", async ({
  4124 |     page,
  4125 |   }) => {
  4126 |     await page.goto(storybookIndexPath);
  4127 | 
  4128 |     await expect(page).toHaveURL(/\/dev\/storybook/);
  4129 |     await expect(page.locator("body")).toContainText(/Storybook|Threadline/i);
  4130 |     await expect(
  4131 |       page.locator(
  4132 |         '[href*="/dev/storybook/assets"], [src*="/dev/storybook/assets"]',
  4133 |       ).first(),
  4134 |     ).toBeAttached();
  4135 |   });
  4136 | 
  4137 |   test("Phase258 Coverage mounted verdict evidence", async ({ page }, testInfo) => {
  4138 |     const target = phase258EvidenceTarget();
  4139 |     const finishResourceCapture = beginResourceCapture(page);
  4140 |     await login(page);
  4141 |     await page.goto(coverageMountedPath);
  4142 |     await expect(page).toHaveURL(/\/audit\/coverage\?schema=public$/);
  4143 |     await expect(page.getByRole("heading", { name: "Audit coverage" })).toBeVisible();
  4144 |     await expect(page.getByRole("region", { name: "Selected schema readiness" })).toBeVisible();
  4145 | 
  4146 |     const resources = await finishResourceCapture();
  4147 |     const identity = collectPhase258ServingIdentity(page, coverageMountedPath, resources, target);
  4148 |     const identityArtifact = await retainEvidence(
  4149 |       testInfo,
  4150 |       "coverage-mounted-process-and-source.json",
  4151 |       `${JSON.stringify(identity, null, 2)}\n`,
  4152 |       "application/json",
  4153 |       target,
  4154 |     );
  4155 |     assertPhase258ServingIdentity(identity);
  4156 | 
  4157 |     const inlineAssets = await collectServedInlineAssets(page);
  4158 |     const assetsArtifact = await retainEvidence(
  4159 |       testInfo,
  4160 |       "coverage-mounted-served-assets.json",
  4161 |       `${JSON.stringify(inlineAssets, null, 2)}\n`,
  4162 |       "application/json",
  4163 |       target,
  4164 |     );
  4165 |     assertServedInlineAssets(inlineAssets);
  4166 | 
  4167 |     const observation = await collectCoverageMountedEvidence(page, testInfo, target);
  4168 |     console.info(
  4169 |       `[phase-258 mounted baseline] identity=${identityArtifact} assets=${assetsArtifact} observation=${observation.artifact}`,
  4170 |     );
  4171 |   });
  4172 | 
  4173 | for (const story of phase260FocusedStories) {
  4174 |   test(`Phase260 focused component ${story.name} (${story.routeKey})`, async ({ page }, testInfo) => {
  4175 |     const evidenceTarget = evidenceTargetForStory(testInfo, story.path);
  4176 |     const route = `${story.path}`;
  4177 |     await page.setViewportSize({ width: 1280, height: 900 });
  4178 |     const finishResourceCapture = beginResourceCapture(page);
  4179 |     await page.goto(route);
  4180 |     const resources = await finishResourceCapture();
  4181 |     const servingIdentity = collectServingIdentity(page, story.path, resources);
  4182 |     assertServingIdentity(servingIdentity);
  4183 | 
  4184 |     if (evidenceTarget.phase === "260") {
  4185 |       expect(evidenceTarget.state).toBe("after");
> 4186 |       expect(servingIdentity.candidate.dirtyPaths, "Phase260 captures must identify a committed clean source revision").toEqual([]);
       |                                                                                                                         ^ Error: Phase260 captures must identify a committed clean source revision
  4187 |       expect(servingIdentity.candidate.revision).toMatch(/^[a-f0-9]{40}$/);
  4188 |       expect(servingIdentity.candidate.sourceDigests[story.sourcePath]).toMatch(/^[a-f0-9]{64}$/);
  4189 |       expect(servingIdentity.candidate.sourceDigests[story.productionSourcePath]).toMatch(/^[a-f0-9]{64}$/);
  4190 |     }
  4191 | 
  4192 |     const servingIdentityArtifact = await retainEvidence(
  4193 |       testInfo,
  4194 |       `${story.routeKey}-serving-identity.json`,
  4195 |       `${JSON.stringify(servingIdentity, null, 2)}\n`,
  4196 |       "application/json",
  4197 |       evidenceTarget,
  4198 |     );
  4199 |     const documentation = await inspectPhase260VariationDocumentation(page, story);
  4200 |     const firstAnchor = documentation.variations[0];
  4201 |     await page.goto(`${story.path}${firstAnchor.href}`);
  4202 |     await expect(page.locator(`[id="${firstAnchor.targetId}"]`), "the first native variation link opens directly").toBeInViewport();
  4203 |     expect(page.url().endsWith(firstAnchor.href), "the direct variation link remains in the Storybook route").toBe(true);
  4204 | 
  4205 |     const observations = [];
  4206 |     const screenshots = [];
  4207 |     for (const width of [320, 375, 1280]) {
  4208 |       for (const shellMode of ["light", "dark"] as const) {
  4209 |         await setStorybookColorMode(page, shellMode);
  4210 |         await page.evaluate(() => {
  4211 |           const scroller = document.querySelector<HTMLElement>("#psb-live-container");
  4212 |           if (scroller) scroller.scrollTop = 0;
  4213 |           window.scrollTo(0, 0);
  4214 |         });
  4215 |         const observation = await inspectPhase260Viewport(page, story, width);
  4216 |         const screenshot = await retainEvidence(
  4217 |           testInfo,
  4218 |           `${story.routeKey}-${width}-${shellMode}.png`,
  4219 |           await page.screenshot({ animations: "disabled", fullPage: true }),
  4220 |           "image/png",
  4221 |           evidenceTarget,
  4222 |         );
  4223 |         screenshots.push({ viewport: width, shellMode, path: screenshot });
  4224 |         observations.push({ shellMode, ...observation });
  4225 |       }
  4226 |     }
  4227 | 
  4228 |     const receipt = {
  4229 |       phase: 260,
  4230 |       captureState: evidenceTarget.state,
  4231 |       captureId: evidenceTarget.runId,
  4232 |       route: story.path,
  4233 |       productionFunction: story.productionFunction,
  4234 |       fixtureProvenance: story.fixture,
  4235 |       fixtureDetails: story.fixtureDetails,
  4236 |       authoredProductTheme: "dark",
  4237 |       nativeDocumentation: documentation,
  4238 |       servingAppIdentity: servingIdentity,
  4239 |       observations,
  4240 |       screenshots,
  4241 |       comparisonLimits: [
  4242 |         "This is an after capture for the focused static Storybook route; no matched before image is claimed.",
  4243 |         "The Storybook shell mode is recorded separately from the authored Threadline product theme.",
  4244 |         "Managed browser chrome zoom is not observable; device scale, visualViewport scale and CSS zoom are recorded.",
  4245 |         "Static button previews do not prove mounted authorization, submissions, route transitions or mutations.",
  4246 |       ],
  4247 |     };
  4248 |     const receiptArtifact = await retainEvidence(
  4249 |       testInfo,
  4250 |       `${story.routeKey}-responsive-variations.json`,
  4251 |       `${JSON.stringify(receipt, null, 2)}\n`,
  4252 |       "application/json",
  4253 |       evidenceTarget,
  4254 |     );
  4255 |     expect(receiptArtifact.startsWith(`${evidenceTarget.artifactPrefix}/${evidenceTarget.runId}-`)).toBe(true);
  4256 |     console.info(`[phase-260 focused component] route=${story.path} identity=${servingIdentityArtifact} receipt=${receiptArtifact}`);
  4257 |   });
  4258 | }
  4259 | 
  4260 | test("Phase260 focused foundation page (foundations/index)", async ({ page }, testInfo) => {
  4261 |   const storyPath = "/dev/storybook/foundations/index";
  4262 |   const evidenceTarget = evidenceTargetForStory(testInfo, storyPath);
  4263 |   await page.setViewportSize({ width: 1280, height: 900 });
  4264 |   const finishResourceCapture = beginResourceCapture(page);
  4265 |   await page.goto(storyPath);
  4266 |   const resources = await finishResourceCapture();
  4267 |   const servingIdentity = collectServingIdentity(page, storyPath, resources);
  4268 |   assertServingIdentity(servingIdentity);
  4269 | 
  4270 |   if (evidenceTarget.phase === "260") {
  4271 |     expect(evidenceTarget.state).toBe("after");
  4272 |     expect(servingIdentity.candidate.dirtyPaths, "Phase260 captures must identify a committed clean source revision").toEqual([]);
  4273 |     expect(servingIdentity.candidate.sourceDigests["examples/threadline_phoenix/storybook/foundations/index.story.exs"]).toMatch(/^[a-f0-9]{64}$/);
  4274 |     expect(servingIdentity.candidate.sourceDigests["examples/threadline_phoenix/storybook/components/display/code_block.story.exs"]).toMatch(/^[a-f0-9]{64}$/);
  4275 |   }
  4276 | 
  4277 |   const identityArtifact = await retainEvidence(
  4278 |     testInfo,
  4279 |     "foundation-page-serving-identity.json",
  4280 |     `${JSON.stringify(servingIdentity, null, 2)}\n`,
  4281 |     "application/json",
  4282 |     evidenceTarget,
  4283 |   );
  4284 |   const documentation = await inspectPageStoryDocumentation(page, storyPath);
  4285 |   const docBody = page.locator("#psb-doc-next").first();
  4286 |   for (const href of [
```