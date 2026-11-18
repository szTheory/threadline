# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: operator-storybook.spec.ts >> operator Storybook maintainer lane >> Phase260 focused component guide (data_display/data_table)
- Location: tests/operator-storybook.spec.ts:4452:1

# Error details

```
Error: guide evidence uses a committed clean source revision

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
                  - generic [ref=e29]: 
                  - generic [ref=e30]: Data display
                - list [ref=e31]:
                  - listitem [ref=e32]:
                    - link "Data Table" [ref=e34] [cursor=pointer]:
                      - /url: /dev/storybook/data_display/data_table
              - listitem [ref=e35]:
                - generic [ref=e36] [cursor=pointer]:
                  - generic [ref=e37]: 
                  - generic [ref=e38]: Forms
              - listitem [ref=e39]:
                - generic [ref=e40] [cursor=pointer]:
                  - generic [ref=e41]: 
                  - generic [ref=e42]: Foundations
              - listitem [ref=e43]:
                - generic [ref=e44] [cursor=pointer]:
                  - generic [ref=e45]: 
                  - generic [ref=e46]: Groups
              - listitem [ref=e47]:
                - generic [ref=e48] [cursor=pointer]:
                  - generic [ref=e49]: 
                  - generic [ref=e50]: Operations
              - listitem [ref=e51]:
                - generic [ref=e52] [cursor=pointer]:
                  - generic [ref=e53]: 
                  - generic [ref=e54]: Overlays
              - listitem [ref=e55]:
                - generic [ref=e56] [cursor=pointer]:
                  - generic [ref=e57]: 
                  - generic [ref=e58]: Patterns
              - listitem [ref=e59]:
                - generic [ref=e60] [cursor=pointer]:
                  - generic [ref=e61]: 
                  - generic [ref=e62]: Primitives
              - listitem [ref=e63]:
                - generic [ref=e64] [cursor=pointer]:
                  - generic [ref=e65]: 
                  - generic [ref=e66]: States
      - link " - 1.2.0" [ref=e68] [cursor=pointer]:
        - /url: https://github.com/phenixdigital/phoenix_storybook
        - generic [ref=e69]: 
        - text: "- 1.2.0"
      - text:   
    - text:                                                                                     
    - generic [ref=e71]:
      - generic [ref=e72]:
        - heading "Data Table" [level=2] [ref=e74]
        - paragraph [ref=e76]: Data Display component guide
        - generic [ref=e77]:
          - generic [ref=e78] [cursor=pointer]:
            - generic [ref=e79]: 
            - text: Read more
          - text: 
      - navigation "Data Display components" [ref=e81]:
        - heading "Browse individual components" [level=2] [ref=e82]
        - list [ref=e83]:
          - listitem [ref=e84]:
            - link "Reference" [ref=e85] [cursor=pointer]:
              - /url: /dev/storybook/components/display/ref
          - listitem [ref=e86]:
            - link "Key Value" [ref=e87] [cursor=pointer]:
              - /url: /dev/storybook/components/display/kv
          - listitem [ref=e88]:
            - link "Code Block" [ref=e89] [cursor=pointer]:
              - /url: /dev/storybook/components/display/code_block
          - listitem [ref=e90]:
            - link "Page Header" [ref=e91] [cursor=pointer]:
              - /url: /dev/storybook/components/page/page_header
          - listitem [ref=e92]:
            - link "Pager" [ref=e93] [cursor=pointer]:
              - /url: /dev/storybook/components/page/pager
          - listitem [ref=e94]:
            - link "Toolbar" [ref=e95] [cursor=pointer]:
              - /url: /dev/storybook/components/page/toolbar
          - listitem [ref=e96]:
            - link "Detail Header" [ref=e97] [cursor=pointer]:
              - /url: /dev/storybook/components/page/detail_header
          - listitem [ref=e98]:
            - link "Tabs" [ref=e99] [cursor=pointer]:
              - /url: /dev/storybook/components/page/tabs
          - listitem [ref=e100]:
            - link "Segmented Control" [ref=e101] [cursor=pointer]:
              - /url: /dev/storybook/components/page/segmented_control
          - listitem [ref=e102]:
            - link "Data Table" [ref=e103] [cursor=pointer]:
              - /url: /dev/storybook/components/data/data_table
          - listitem [ref=e104]:
            - link "Data Panel" [ref=e105] [cursor=pointer]:
              - /url: /dev/storybook/components/data/data_panel
```

# Test source

```ts
  4364 |     screenshots,
  4365 |     comparisonLimits: [
  4366 |       "This is an after capture for the focused Foundations page; no matched before image is claimed.",
  4367 |       "PhoenixStorybook shell mode is recorded separately from the two authored Threadline theme previews.",
  4368 |       "Managed browser chrome zoom is not observable; device scale, visualViewport scale, and CSS zoom are recorded.",
  4369 |       "The page documents product styling and fixture examples; it does not read active host settings.",
  4370 |     ],
  4371 |   };
  4372 |   const receiptArtifact = await retainEvidence(
  4373 |     testInfo,
  4374 |     "foundation-page-responsive-samples.json",
  4375 |     `${JSON.stringify(receipt, null, 2)}\n`,
  4376 |     "application/json",
  4377 |     evidenceTarget,
  4378 |   );
  4379 |   expect(receiptArtifact.startsWith(`${evidenceTarget.artifactPrefix}/${evidenceTarget.runId}-`)).toBe(true);
  4380 |   expect(docBody).toContainText("UI.Display.full_value/1");
  4381 |   console.info(`[phase-260 focused foundations] identity=${identityArtifact} proof=${foundationProofArtifact} receipt=${receiptArtifact}`);
  4382 | });
  4383 | 
  4384 | test("Phase260 focused component guide (primitives/button)", async ({ page }, testInfo) => {
  4385 |   const storyPath = "/dev/storybook/primitives/button";
  4386 |   const evidenceTarget = evidenceTargetForStory(testInfo, storyPath);
  4387 |   expect(evidenceTarget.phase).toBe("260");
  4388 |   expect(evidenceTarget.state).toBe("after");
  4389 | 
  4390 |   await page.setViewportSize({ width: 1280, height: 900 });
  4391 |   const finishResourceCapture = beginResourceCapture(page);
  4392 |   await page.goto(storyPath);
  4393 |   const resources = await finishResourceCapture();
  4394 |   const servingIdentity = collectServingIdentity(page, storyPath, resources);
  4395 |   assertServingIdentity(servingIdentity);
  4396 |   expect(servingIdentity.candidate.dirtyPaths, "guide evidence uses a committed clean source revision").toEqual([]);
  4397 |   expect(servingIdentity.candidate.sourceDigests["examples/threadline_phoenix/storybook/primitives/button.story.exs"]).toMatch(/^[a-f0-9]{64}$/);
  4398 | 
  4399 |   const identityArtifact = await retainEvidence(
  4400 |     testInfo,
  4401 |     "primitive-component-guide-serving-identity.json",
  4402 |     `${JSON.stringify(servingIdentity, null, 2)}\n`,
  4403 |     "application/json",
  4404 |     evidenceTarget,
  4405 |   );
  4406 |   const documentation = await inspectPageStoryDocumentation(page, storyPath);
  4407 |   const docBody = page.locator("#psb-doc-next").first();
  4408 |   const ownerLinks = docBody.locator('a[href^="/dev/storybook/components/"]');
  4409 |   await expect(ownerLinks).toHaveCount(21);
  4410 |   const hrefs = await ownerLinks.evaluateAll((links) => links.map((link) => (link as HTMLAnchorElement).getAttribute("href")));
  4411 |   expect(new Set(hrefs).size, "component guide links must be unique").toBe(21);
  4412 |   for (const href of hrefs) {
  4413 |     expect(href).toMatch(/^\/dev\/storybook\/components\/(actions|display|page)\//);
  4414 |     const response = await page.request.get(new URL(href ?? "", page.url()).toString());
  4415 |     expect(response.status(), `${href} resolves to a Storybook route`).toBe(200);
  4416 |   }
  4417 |   await expect(page.locator(".threadline-ui"), "native guide content has no Threadline product preview").toHaveCount(0);
  4418 | 
  4419 |   const viewports = [];
  4420 |   for (const width of [320, 375, 1280]) {
  4421 |     for (const shellMode of ["light", "dark"] as const) {
  4422 |       await page.setViewportSize({ width, height: 900 });
  4423 |       await setStorybookColorMode(page, shellMode);
  4424 |       await page.evaluate(() => window.scrollTo(0, 0));
  4425 |       const layout = await page.evaluate(() => ({
  4426 |         documentWidth: document.documentElement.clientWidth,
  4427 |         documentScrollWidth: document.documentElement.scrollWidth,
  4428 |         horizontalOverflow: Math.max(0, document.documentElement.scrollWidth - document.documentElement.clientWidth),
  4429 |       }));
  4430 |       expect(layout.horizontalOverflow, `the native guide stays contained at ${width}px`).toBe(0);
  4431 |       const screenshotPath = await retainEvidence(
  4432 |         testInfo,
  4433 |         `primitive-component-guide-${width}-${shellMode}.png`,
  4434 |         await page.screenshot({ animations: "disabled", fullPage: true }),
  4435 |         "image/png",
  4436 |         evidenceTarget,
  4437 |       );
  4438 |       viewports.push({ width, shellMode, ...layout, screenshotPath });
  4439 |     }
  4440 |   }
  4441 | 
  4442 |   const receiptArtifact = await retainEvidence(
  4443 |     testInfo,
  4444 |     "primitive-component-guide-responsive-links.json",
  4445 |     `${JSON.stringify({ route: storyPath, documentation, links: hrefs, viewports }, null, 2)}\n`,
  4446 |     "application/json",
  4447 |     evidenceTarget,
  4448 |   );
  4449 |   console.info(`[phase-260 component guide] identity=${identityArtifact} receipt=${receiptArtifact}`);
  4450 | });
  4451 | 
  4452 | test("Phase260 focused component guide (data_display/data_table)", async ({ page }, testInfo) => {
  4453 |   const storyPath = "/dev/storybook/data_display/data_table";
  4454 |   const evidenceTarget = evidenceTargetForStory(testInfo, storyPath);
  4455 |   expect(evidenceTarget.phase).toBe("260");
  4456 |   expect(evidenceTarget.state).toBe("after");
  4457 | 
  4458 |   await page.setViewportSize({ width: 1280, height: 900 });
  4459 |   const finishResourceCapture = beginResourceCapture(page);
  4460 |   await page.goto(storyPath);
  4461 |   const resources = await finishResourceCapture();
  4462 |   const servingIdentity = collectServingIdentity(page, storyPath, resources);
  4463 |   assertServingIdentity(servingIdentity);
> 4464 |   expect(servingIdentity.candidate.dirtyPaths, "guide evidence uses a committed clean source revision").toEqual([]);
       |                                                                                                         ^ Error: guide evidence uses a committed clean source revision
  4465 |   expect(
  4466 |     servingIdentity.candidate.sourceDigests["examples/threadline_phoenix/storybook/data_display/data_table.story.exs"],
  4467 |   ).toMatch(/^[a-f0-9]{64}$/);
  4468 | 
  4469 |   const identityArtifact = await retainEvidence(
  4470 |     testInfo,
  4471 |     "data-display-component-guide-serving-identity.json",
  4472 |     `${JSON.stringify(servingIdentity, null, 2)}\n`,
  4473 |     "application/json",
  4474 |     evidenceTarget,
  4475 |   );
  4476 |   const documentation = await inspectPageStoryDocumentation(page, storyPath);
  4477 |   const docBody = page.locator("#psb-doc-next").first();
  4478 |   const ownerLinks = docBody.locator('a[href^="/dev/storybook/components/"]');
  4479 |   const expectedHrefs = [
  4480 |     "/dev/storybook/components/display/ref",
  4481 |     "/dev/storybook/components/display/kv",
  4482 |     "/dev/storybook/components/display/code_block",
  4483 |     "/dev/storybook/components/page/page_header",
  4484 |     "/dev/storybook/components/page/pager",
  4485 |     "/dev/storybook/components/page/toolbar",
  4486 |     "/dev/storybook/components/page/detail_header",
  4487 |     "/dev/storybook/components/page/tabs",
  4488 |     "/dev/storybook/components/page/segmented_control",
  4489 |     "/dev/storybook/components/data/data_table",
  4490 |     "/dev/storybook/components/data/data_panel",
  4491 |   ];
  4492 |   await expect(ownerLinks).toHaveCount(expectedHrefs.length);
  4493 |   const hrefs = await ownerLinks.evaluateAll((links) => links.map((link) => (link as HTMLAnchorElement).getAttribute("href")));
  4494 |   expect(hrefs).toEqual(expectedHrefs);
  4495 |   for (const href of hrefs) {
  4496 |     const link = docBody.locator(`a[href="${href}"]`);
  4497 |     expect(await link.evaluate((element) => element.closest(".threadline-ui") === null)).toBe(true);
  4498 |     const response = await page.request.get(new URL(href ?? "", page.url()).toString());
  4499 |     expect(response.status(), `${href} resolves to an individual component story`).toBe(200);
  4500 |   }
  4501 | 
  4502 |   const renderedLinks = page.getByRole("navigation", { name: "Data Display components" }).getByRole("link");
  4503 |   await expect(renderedLinks).toHaveCount(expectedHrefs.length);
  4504 |   expect(await renderedLinks.evaluateAll((links) => links.map((link) => (link as HTMLAnchorElement).getAttribute("href")))).toEqual(expectedHrefs);
  4505 |   await expect(page.locator(".threadline-ui"), "the guide contains no Threadline product preview").toHaveCount(0);
  4506 | 
  4507 |   const viewports = [];
  4508 |   for (const width of [320, 375, 1280]) {
  4509 |     for (const shellMode of ["light", "dark"] as const) {
  4510 |       await page.setViewportSize({ width, height: 900 });
  4511 |       await setStorybookColorMode(page, shellMode);
  4512 |       await page.evaluate(() => window.scrollTo(0, 0));
  4513 |       const layout = await page.evaluate(() => ({
  4514 |         documentWidth: document.documentElement.clientWidth,
  4515 |         documentScrollWidth: document.documentElement.scrollWidth,
  4516 |         horizontalOverflow: Math.max(0, document.documentElement.scrollWidth - document.documentElement.clientWidth),
  4517 |       }));
  4518 |       expect(layout.horizontalOverflow, `the Data Display guide stays contained at ${width}px`).toBe(0);
  4519 |       const screenshotPath = await retainEvidence(
  4520 |         testInfo,
  4521 |         `data-display-guide-${width}-${shellMode}.png`,
  4522 |         await page.screenshot({ animations: "disabled", fullPage: true }),
  4523 |         "image/png",
  4524 |         evidenceTarget,
  4525 |       );
  4526 |       viewports.push({ width, shellMode, ...layout, screenshotPath });
  4527 |     }
  4528 |   }
  4529 | 
  4530 |   const receiptArtifact = await retainEvidence(
  4531 |     testInfo,
  4532 |     "data-display-component-guide-responsive-links.json",
  4533 |     `${JSON.stringify({ route: storyPath, documentation, links: hrefs, viewports }, null, 2)}\n`,
  4534 |     "application/json",
  4535 |     evidenceTarget,
  4536 |   );
  4537 |   console.info(`[phase-260 Data Display guide] identity=${identityArtifact} receipt=${receiptArtifact}`);
  4538 | });
  4539 | 
  4540 | for (const story of representativeStories) {
  4541 |     test(`renders the representative ${story.category} story`, async ({ page }, testInfo) => {
  4542 |       if (reportedStoryPaths.has(story.path)) {
  4543 |         const evidenceTarget = evidenceTargetForStory(testInfo, story.path);
  4544 |         await page.setViewportSize({ width: 1280, height: 900 });
  4545 |         const finishResourceCapture = beginResourceCapture(page);
  4546 |         await page.goto(story.path);
  4547 |         const resources = await finishResourceCapture();
  4548 |         const identity =
  4549 |           story.path === coverageStoryPath
  4550 |             ? evidenceTarget.phase === "259"
  4551 |               ? collectPhase259ServingIdentity(page, story.path, resources, evidenceTarget)
  4552 |               : evidenceTarget.phase === "258"
  4553 |                 ? collectPhase258ServingIdentity(page, story.path, resources, evidenceTarget)
  4554 |                 : collectServingIdentity(page, story.path, resources)
  4555 |             : evidenceTarget.phase === "259" &&
  4556 |                 (phase259PageStoryPaths.has(story.path) ||
  4557 |                   story.path === "/dev/storybook/overlays/modal" ||
  4558 |                   story.path === "/dev/storybook/overlays/drawer")
  4559 |               ? collectPhase259ServingIdentity(page, story.path, resources, evidenceTarget)
  4560 |               : collectServingIdentity(page, story.path, resources);
  4561 |         const identityArtifact = await retainEvidence(
  4562 |           testInfo,
  4563 |           `${story.category}-process-and-source.json`,
  4564 |           `${JSON.stringify(identity, null, 2)}\n`,
```