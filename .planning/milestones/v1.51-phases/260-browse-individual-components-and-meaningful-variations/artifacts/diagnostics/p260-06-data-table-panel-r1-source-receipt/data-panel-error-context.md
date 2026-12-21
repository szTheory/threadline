# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: operator-storybook.spec.ts >> operator Storybook maintainer lane >> Phase260 focused component Data Panel (components/data/data_panel)
- Location: tests/operator-storybook.spec.ts:4084:3

# Error details

```
TypeError: expect(received).toMatch(expected)

Matcher error: received value must be a string

Received has value: undefined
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
                        - link "Data Panel" [ref=e39] [cursor=pointer]:
                          - /url: /dev/storybook/components/data/data_panel
                      - listitem [ref=e40]:
                        - link "Data Table" [ref=e42] [cursor=pointer]:
                          - /url: /dev/storybook/components/data/data_table
                  - listitem [ref=e43]:
                    - generic [ref=e44] [cursor=pointer]:
                      - generic [ref=e45]: 
                      - generic [ref=e46]: Display
                  - listitem [ref=e47]:
                    - generic [ref=e48] [cursor=pointer]:
                      - generic [ref=e49]: 
                      - generic [ref=e50]: Forms
                  - listitem [ref=e51]:
                    - generic [ref=e52] [cursor=pointer]:
                      - generic [ref=e53]: 
                      - generic [ref=e54]: Page
              - listitem [ref=e55]:
                - generic [ref=e56] [cursor=pointer]:
                  - generic [ref=e57]: 
                  - generic [ref=e58]: Data display
              - listitem [ref=e59]:
                - generic [ref=e60] [cursor=pointer]:
                  - generic [ref=e61]: 
                  - generic [ref=e62]: Forms
              - listitem [ref=e63]:
                - generic [ref=e64] [cursor=pointer]:
                  - generic [ref=e65]: 
                  - generic [ref=e66]: Foundations
              - listitem [ref=e67]:
                - generic [ref=e68] [cursor=pointer]:
                  - generic [ref=e69]: 
                  - generic [ref=e70]: Groups
              - listitem [ref=e71]:
                - generic [ref=e72] [cursor=pointer]:
                  - generic [ref=e73]: 
                  - generic [ref=e74]: Operations
              - listitem [ref=e75]:
                - generic [ref=e76] [cursor=pointer]:
                  - generic [ref=e77]: 
                  - generic [ref=e78]: Overlays
              - listitem [ref=e79]:
                - generic [ref=e80] [cursor=pointer]:
                  - generic [ref=e81]: 
                  - generic [ref=e82]: Patterns
              - listitem [ref=e83]:
                - generic [ref=e84] [cursor=pointer]:
                  - generic [ref=e85]: 
                  - generic [ref=e86]: Primitives
              - listitem [ref=e87]:
                - generic [ref=e88] [cursor=pointer]:
                  - generic [ref=e89]: 
                  - generic [ref=e90]: States
      - link " - 1.2.0" [ref=e92] [cursor=pointer]:
        - /url: https://github.com/phenixdigital/phoenix_storybook
        - generic [ref=e93]: 
        - text: "- 1.2.0"
      - text:   
    - text:                                                                                 
    - generic [ref=e95]:
      - generic [ref=e96]:
        - generic [ref=e97]:
          - heading "Data Panel" [level=2] [ref=e98]
          - navigation [ref=e100]:
            - link " Stories" [ref=e101] [cursor=pointer]:
              - /url: "#"
              - generic [ref=e102]:
                - generic [ref=e103]: 
                - generic [ref=e104]: Stories
            - link " Playground" [ref=e105] [cursor=pointer]:
              - /url: "#"
              - generic [ref=e106]:
                - generic [ref=e107]: 
                - text: Playground
            - link " Source" [ref=e108] [cursor=pointer]:
              - /url: "#"
              - generic [ref=e109]:
                - generic [ref=e110]: 
                - text: Source
        - paragraph [ref=e112]: Data Panel component variations
        - generic [ref=e113]:
          - generic [ref=e114] [cursor=pointer]:
            - generic [ref=e115]: 
            - text: Read more
          - text: 
      - generic [ref=e116]:
        - generic [ref=e117]:
          - generic [ref=e118]:
            - link "Populated data region with its data content and matching pager." [ref=e119] [cursor=pointer]:
              - /url: "#populated"
              - text:  Populated data region with its data content and matching pager.
            - text: 
          - paragraph [ref=e121]: The data and page range are fixed examples, not a mounted query result.
          - generic [ref=e126]:
            - generic [ref=e128]:
              - generic [ref=e129]:
                - term [ref=e130]: Audit Action
                - definition [ref=e131]: ticket.reopened
              - generic [ref=e132]:
                - term [ref=e133]: Actor
                - definition [ref=e134]: support.operator@example.invalid
            - navigation "Data panel pagination" [ref=e136]:
              - button "Newer" [disabled] [ref=e137]
              - status [ref=e138]: Showing 50 of 10,000+ matching changes
              - button "Older" [ref=e139] [cursor=pointer]
          - generic [ref=e140]:
            - text: 
            - generic [ref=e141]: "<.threadline_preview theme=\"dark\"> <.data_panel id=\"data-panel-story-single-populated\" state={:ok}> <:data> <Threadline.OperatorSurface.UI.Display.kv> <:item key=\"Audit Action\">ticket.reopened</:item> <:item key=\"Actor\">support.operator@example.invalid</:item> </Threadline.OperatorSurface.UI.Display.kv> </:data> <:pager> <Threadline.OperatorSurface.UI.Page.pager shown={50} match_count={10001} has_older={true} has_newer={false} label=\"Data panel pagination\" /> </:pager> </.data_panel> </.threadline_preview>"
        - generic [ref=e142]:
          - generic [ref=e143]:
            - link "Loading region retains the production status and busy indicators." [ref=e144] [cursor=pointer]:
              - /url: "#loading"
              - text:  Loading region retains the production status and busy indicators.
            - text: 
          - paragraph [ref=e146]: The data slot is supplied to prove the loading state hides it.
          - status [ref=e153]:
            - img [ref=e154]
            - paragraph [ref=e157]: Loading audit changes…
          - generic [ref=e158]:
            - text: 
            - generic [ref=e159]: "<.threadline_preview theme=\"dark\"> <.data_panel id=\"data-panel-story-single-loading\" state={:loading}> <:data> <Threadline.OperatorSurface.UI.Display.kv> <:item key=\"Audit Action\">ticket.reopened</:item> <:item key=\"Actor\">support.operator@example.invalid</:item> </Threadline.OperatorSurface.UI.Display.kv> </:data> </.data_panel> </.threadline_preview>"
        - generic [ref=e160]:
          - generic [ref=e161]:
            - link "First-run empty region before any Audit Changes are captured." [ref=e162] [cursor=pointer]:
              - /url: "#empty"
              - text:  First-run empty region before any Audit Changes are captured.
            - text: 
          - paragraph [ref=e164]: The data slot is supplied to prove the empty state hides it.
          - status [ref=e171]:
            - heading "No audit changes yet" [level=3] [ref=e172]
            - generic [ref=e173]: Audit changes appear after captured database transactions.
          - generic [ref=e174]:
            - text: 
            - generic [ref=e175]: "<.threadline_preview theme=\"dark\"> <.data_panel id=\"data-panel-story-single-empty\" state={:empty}> <:data> <Threadline.OperatorSurface.UI.Display.kv> <:item key=\"Audit Action\">ticket.reopened</:item> <:item key=\"Actor\">support.operator@example.invalid</:item> </Threadline.OperatorSurface.UI.Display.kv> </:data> </.data_panel> </.threadline_preview>"
        - generic [ref=e176]:
          - generic [ref=e177]:
            - link "Failed data load retains the production alert state." [ref=e178] [cursor=pointer]:
              - /url: "#error"
              - text:  Failed data load retains the production alert state.
            - text: 
          - paragraph [ref=e180]: The data slot is supplied to prove the error state hides it.
          - alert [ref=e187]:
            - img [ref=e188]
            - heading "Could not load audit data" [active] [level=3] [ref=e190]
            - generic [ref=e191]: Retry, then check logs.
          - generic [ref=e192]:
            - text: 
            - generic [ref=e193]: "<.threadline_preview theme=\"dark\"> <.data_panel id=\"data-panel-story-single-error\" state={:error}> <:data> <Threadline.OperatorSurface.UI.Display.kv> <:item key=\"Audit Action\">ticket.reopened</:item> <:item key=\"Actor\">support.operator@example.invalid</:item> </Threadline.OperatorSurface.UI.Display.kv> </:data> </.data_panel> </.threadline_preview>"
        - generic [ref=e194]:
          - generic [ref=e195]:
            - link "Last-known data remains visible with its stale timestamp and pager." [ref=e196] [cursor=pointer]:
              - /url: "#stale"
              - text:  Last-known data remains visible with its stale timestamp and pager.
            - text: 
          - paragraph [ref=e198]: The exact timestamp comes from the stale fixture; no refresh is attempted.
          - generic [ref=e203]:
            - status [ref=e204]:
              - img [ref=e205]
              - text: Could not refresh - showing last known audit data from 2026-06-27 01:12:00Z. Retry.
            - generic [ref=e211]:
              - generic [ref=e212]:
                - term [ref=e213]: Audit Action
                - definition [ref=e214]: ticket.reopened
              - generic [ref=e215]:
                - term [ref=e216]: Actor
                - definition [ref=e217]: support.operator@example.invalid
            - navigation "Data panel pagination" [ref=e219]:
              - button "Newer" [disabled] [ref=e220]
              - status [ref=e221]: Showing 50 of 10,000+ matching changes
              - button "Older" [ref=e222] [cursor=pointer]
          - generic [ref=e223]:
            - text: 
            - generic [ref=e224]: "<.threadline_preview theme=\"dark\"> <.data_panel id=\"data-panel-story-single-stale\" state={:ok} as_of=\"2026-06-27 01:12:00Z\"> <:data> <Threadline.OperatorSurface.UI.Display.kv> <:item key=\"Audit Action\">ticket.reopened</:item> <:item key=\"Actor\">support.operator@example.invalid</:item> </Threadline.OperatorSurface.UI.Display.kv> </:data> <:pager> <Threadline.OperatorSurface.UI.Page.pager shown={50} match_count={10001} has_older={true} has_newer={false} label=\"Data panel pagination\" /> </:pager> </.data_panel> </.threadline_preview>"
```

# Test source

```ts
  3999 |           title: "Audit filter drawer",
  4000 |           action: "ticket.reopened",
  4001 |           visibleLayers,
  4002 |           route: initialRoute,
  4003 |         },
  4004 |         closePaths: { applyFilters: { closed: true, routeUnchanged: true } },
  4005 |         shellScreenshot,
  4006 |         openScreenshot,
  4007 |       };
  4008 |       break;
  4009 |     }
  4010 |     default:
  4011 |       scenario = { route: story.path, observed: false };
  4012 |   }
  4013 | 
  4014 |   const artifact = await retainEvidence(
  4015 |     testInfo,
  4016 |     `${story.category}-scenario.json`,
  4017 |     `${JSON.stringify({ route: story.path, fixtureMarker: story.marker, ...scenario }, null, 2)}\n`,
  4018 |     "application/json",
  4019 |     evidenceTarget,
  4020 |   );
  4021 |   return { ...scenario, artifact };
  4022 | }
  4023 | 
  4024 | test.describe("operator Storybook maintainer lane", () => {
  4025 |   test("light/system Playwright lane includes only the bounded Storybook smoke", () => {
  4026 |     const config = readFileSync(resolve(process.cwd(), "playwright.config.ts"), "utf8");
  4027 | 
  4028 |     expect(config).toContain("desktop-chromium-light");
  4029 |     expect(config).toContain("operator-storybook\\.spec\\.ts");
  4030 |     expect(config).not.toContain("operator-.*\\.spec\\.ts");
  4031 |   });
  4032 | 
  4033 |   test("renders the Storybook index with local assets and Threadline framing", async ({
  4034 |     page,
  4035 |   }) => {
  4036 |     await page.goto(storybookIndexPath);
  4037 | 
  4038 |     await expect(page).toHaveURL(/\/dev\/storybook/);
  4039 |     await expect(page.locator("body")).toContainText(/Storybook|Threadline/i);
  4040 |     await expect(
  4041 |       page.locator(
  4042 |         '[href*="/dev/storybook/assets"], [src*="/dev/storybook/assets"]',
  4043 |       ).first(),
  4044 |     ).toBeAttached();
  4045 |   });
  4046 | 
  4047 |   test("Phase258 Coverage mounted verdict evidence", async ({ page }, testInfo) => {
  4048 |     const target = phase258EvidenceTarget();
  4049 |     const finishResourceCapture = beginResourceCapture(page);
  4050 |     await login(page);
  4051 |     await page.goto(coverageMountedPath);
  4052 |     await expect(page).toHaveURL(/\/audit\/coverage\?schema=public$/);
  4053 |     await expect(page.getByRole("heading", { name: "Audit coverage" })).toBeVisible();
  4054 |     await expect(page.getByRole("region", { name: "Selected schema readiness" })).toBeVisible();
  4055 | 
  4056 |     const resources = await finishResourceCapture();
  4057 |     const identity = collectPhase258ServingIdentity(page, coverageMountedPath, resources, target);
  4058 |     const identityArtifact = await retainEvidence(
  4059 |       testInfo,
  4060 |       "coverage-mounted-process-and-source.json",
  4061 |       `${JSON.stringify(identity, null, 2)}\n`,
  4062 |       "application/json",
  4063 |       target,
  4064 |     );
  4065 |     assertPhase258ServingIdentity(identity);
  4066 | 
  4067 |     const inlineAssets = await collectServedInlineAssets(page);
  4068 |     const assetsArtifact = await retainEvidence(
  4069 |       testInfo,
  4070 |       "coverage-mounted-served-assets.json",
  4071 |       `${JSON.stringify(inlineAssets, null, 2)}\n`,
  4072 |       "application/json",
  4073 |       target,
  4074 |     );
  4075 |     assertServedInlineAssets(inlineAssets);
  4076 | 
  4077 |     const observation = await collectCoverageMountedEvidence(page, testInfo, target);
  4078 |     console.info(
  4079 |       `[phase-258 mounted baseline] identity=${identityArtifact} assets=${assetsArtifact} observation=${observation.artifact}`,
  4080 |     );
  4081 |   });
  4082 | 
  4083 | for (const story of phase260FocusedStories) {
  4084 |   test(`Phase260 focused component ${story.name} (${story.routeKey})`, async ({ page }, testInfo) => {
  4085 |     const evidenceTarget = evidenceTargetForStory(testInfo, story.path);
  4086 |     const route = `${story.path}`;
  4087 |     await page.setViewportSize({ width: 1280, height: 900 });
  4088 |     const finishResourceCapture = beginResourceCapture(page);
  4089 |     await page.goto(route);
  4090 |     const resources = await finishResourceCapture();
  4091 |     const servingIdentity = collectServingIdentity(page, story.path, resources);
  4092 |     assertServingIdentity(servingIdentity);
  4093 | 
  4094 |     if (evidenceTarget.phase === "260") {
  4095 |       expect(evidenceTarget.state).toBe("after");
  4096 |       expect(servingIdentity.candidate.dirtyPaths, "Phase260 captures must identify a committed clean source revision").toEqual([]);
  4097 |       expect(servingIdentity.candidate.revision).toMatch(/^[a-f0-9]{40}$/);
  4098 |       expect(servingIdentity.candidate.sourceDigests[story.sourcePath]).toMatch(/^[a-f0-9]{64}$/);
> 4099 |       expect(servingIdentity.candidate.sourceDigests[story.productionSourcePath]).toMatch(/^[a-f0-9]{64}$/);
       |                                                                                   ^ TypeError: expect(received).toMatch(expected)
  4100 |     }
  4101 | 
  4102 |     const servingIdentityArtifact = await retainEvidence(
  4103 |       testInfo,
  4104 |       `${story.routeKey}-serving-identity.json`,
  4105 |       `${JSON.stringify(servingIdentity, null, 2)}\n`,
  4106 |       "application/json",
  4107 |       evidenceTarget,
  4108 |     );
  4109 |     const documentation = await inspectPhase260VariationDocumentation(page, story);
  4110 |     const firstAnchor = documentation.variations[0];
  4111 |     await page.goto(`${story.path}${firstAnchor.href}`);
  4112 |     await expect(page.locator(`[id="${firstAnchor.targetId}"]`), "the first native variation link opens directly").toBeInViewport();
  4113 |     expect(page.url().endsWith(firstAnchor.href), "the direct variation link remains in the Storybook route").toBe(true);
  4114 | 
  4115 |     const observations = [];
  4116 |     const screenshots = [];
  4117 |     for (const width of [320, 375, 1280]) {
  4118 |       for (const shellMode of ["light", "dark"] as const) {
  4119 |         await setStorybookColorMode(page, shellMode);
  4120 |         await page.evaluate(() => {
  4121 |           const scroller = document.querySelector<HTMLElement>("#psb-live-container");
  4122 |           if (scroller) scroller.scrollTop = 0;
  4123 |           window.scrollTo(0, 0);
  4124 |         });
  4125 |         const observation = await inspectPhase260Viewport(page, story, width);
  4126 |         const screenshot = await retainEvidence(
  4127 |           testInfo,
  4128 |           `${story.routeKey}-${width}-${shellMode}.png`,
  4129 |           await page.screenshot({ animations: "disabled", fullPage: true }),
  4130 |           "image/png",
  4131 |           evidenceTarget,
  4132 |         );
  4133 |         screenshots.push({ viewport: width, shellMode, path: screenshot });
  4134 |         observations.push({ shellMode, ...observation });
  4135 |       }
  4136 |     }
  4137 | 
  4138 |     const receipt = {
  4139 |       phase: 260,
  4140 |       captureState: evidenceTarget.state,
  4141 |       captureId: evidenceTarget.runId,
  4142 |       route: story.path,
  4143 |       productionFunction: story.productionFunction,
  4144 |       fixtureProvenance: story.fixture,
  4145 |       fixtureDetails: story.fixtureDetails,
  4146 |       authoredProductTheme: "dark",
  4147 |       nativeDocumentation: documentation,
  4148 |       servingAppIdentity: servingIdentity,
  4149 |       observations,
  4150 |       screenshots,
  4151 |       comparisonLimits: [
  4152 |         "This is an after capture for the focused static Storybook route; no matched before image is claimed.",
  4153 |         "The Storybook shell mode is recorded separately from the authored Threadline product theme.",
  4154 |         "Managed browser chrome zoom is not observable; device scale, visualViewport scale and CSS zoom are recorded.",
  4155 |         "Static button previews do not prove mounted authorization, submissions, route transitions or mutations.",
  4156 |       ],
  4157 |     };
  4158 |     const receiptArtifact = await retainEvidence(
  4159 |       testInfo,
  4160 |       `${story.routeKey}-responsive-variations.json`,
  4161 |       `${JSON.stringify(receipt, null, 2)}\n`,
  4162 |       "application/json",
  4163 |       evidenceTarget,
  4164 |     );
  4165 |     expect(receiptArtifact.startsWith(`${evidenceTarget.artifactPrefix}/${evidenceTarget.runId}-`)).toBe(true);
  4166 |     console.info(`[phase-260 focused component] route=${story.path} identity=${servingIdentityArtifact} receipt=${receiptArtifact}`);
  4167 |   });
  4168 | }
  4169 | 
  4170 | test("Phase260 focused foundation page (foundations/index)", async ({ page }, testInfo) => {
  4171 |   const storyPath = "/dev/storybook/foundations/index";
  4172 |   const evidenceTarget = evidenceTargetForStory(testInfo, storyPath);
  4173 |   await page.setViewportSize({ width: 1280, height: 900 });
  4174 |   const finishResourceCapture = beginResourceCapture(page);
  4175 |   await page.goto(storyPath);
  4176 |   const resources = await finishResourceCapture();
  4177 |   const servingIdentity = collectServingIdentity(page, storyPath, resources);
  4178 |   assertServingIdentity(servingIdentity);
  4179 | 
  4180 |   if (evidenceTarget.phase === "260") {
  4181 |     expect(evidenceTarget.state).toBe("after");
  4182 |     expect(servingIdentity.candidate.dirtyPaths, "Phase260 captures must identify a committed clean source revision").toEqual([]);
  4183 |     expect(servingIdentity.candidate.sourceDigests["examples/threadline_phoenix/storybook/foundations/index.story.exs"]).toMatch(/^[a-f0-9]{64}$/);
  4184 |     expect(servingIdentity.candidate.sourceDigests["examples/threadline_phoenix/storybook/components/display/code_block.story.exs"]).toMatch(/^[a-f0-9]{64}$/);
  4185 |   }
  4186 | 
  4187 |   const identityArtifact = await retainEvidence(
  4188 |     testInfo,
  4189 |     "foundation-page-serving-identity.json",
  4190 |     `${JSON.stringify(servingIdentity, null, 2)}\n`,
  4191 |     "application/json",
  4192 |     evidenceTarget,
  4193 |   );
  4194 |   const documentation = await inspectPageStoryDocumentation(page, storyPath);
  4195 |   const docBody = page.locator("#psb-doc-next").first();
  4196 |   for (const href of [
  4197 |     "/dev/storybook/components/display/badge",
  4198 |     "/dev/storybook/components/display/alert",
  4199 |     "/dev/storybook/components/display/ref",
```