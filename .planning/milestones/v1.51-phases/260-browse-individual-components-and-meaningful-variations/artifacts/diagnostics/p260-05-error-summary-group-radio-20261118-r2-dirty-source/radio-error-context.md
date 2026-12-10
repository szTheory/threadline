# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: operator-storybook.spec.ts >> operator Storybook maintainer lane >> Phase260 focused component Radio (components/forms/radio)
- Location: tests/operator-storybook.spec.ts:3897:3

# Error details

```
Error: Phase260 captures must identify a committed clean source revision

expect(received).toEqual(expected) // deep equality

- Expected  - 1
+ Received  + 5

- Array []
+ Array [
+   "M examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts",
+   " M examples/threadline_phoenix/storybook/components/forms/error_summary.story.exs",
+   " M examples/threadline_phoenix/storybook/components/forms/radio.story.exs",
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
                      - generic [ref=e34]: 
                      - generic [ref=e35]: Display
                  - listitem [ref=e36]:
                    - generic [ref=e37] [cursor=pointer]:
                      - generic [ref=e38]: 
                      - generic [ref=e39]: Forms
                    - list [ref=e40]:
                      - listitem [ref=e41]:
                        - link "Error" [ref=e43] [cursor=pointer]:
                          - /url: /dev/storybook/components/forms/error
                      - listitem [ref=e44]:
                        - link "Error Summary" [ref=e46] [cursor=pointer]:
                          - /url: /dev/storybook/components/forms/error_summary
                      - listitem [ref=e47]:
                        - link "Field" [ref=e49] [cursor=pointer]:
                          - /url: /dev/storybook/components/forms/field
                      - listitem [ref=e50]:
                        - link "Field Group" [ref=e52] [cursor=pointer]:
                          - /url: /dev/storybook/components/forms/field_group
                      - listitem [ref=e53]:
                        - link "Help" [ref=e55] [cursor=pointer]:
                          - /url: /dev/storybook/components/forms/help
                      - listitem [ref=e56]:
                        - link "Input" [ref=e58] [cursor=pointer]:
                          - /url: /dev/storybook/components/forms/input
                      - listitem [ref=e59]:
                        - link "Label" [ref=e61] [cursor=pointer]:
                          - /url: /dev/storybook/components/forms/label
                      - listitem [ref=e62]:
                        - link "Radio" [ref=e64] [cursor=pointer]:
                          - /url: /dev/storybook/components/forms/radio
                  - listitem [ref=e65]:
                    - generic [ref=e66] [cursor=pointer]:
                      - generic [ref=e67]: 
                      - generic [ref=e68]: Page
              - listitem [ref=e69]:
                - generic [ref=e70] [cursor=pointer]:
                  - generic [ref=e71]: 
                  - generic [ref=e72]: Data display
              - listitem [ref=e73]:
                - generic [ref=e74] [cursor=pointer]:
                  - generic [ref=e75]: 
                  - generic [ref=e76]: Forms
              - listitem [ref=e77]:
                - generic [ref=e78] [cursor=pointer]:
                  - generic [ref=e79]: 
                  - generic [ref=e80]: Foundations
              - listitem [ref=e81]:
                - generic [ref=e82] [cursor=pointer]:
                  - generic [ref=e83]: 
                  - generic [ref=e84]: Groups
              - listitem [ref=e85]:
                - generic [ref=e86] [cursor=pointer]:
                  - generic [ref=e87]: 
                  - generic [ref=e88]: Operations
              - listitem [ref=e89]:
                - generic [ref=e90] [cursor=pointer]:
                  - generic [ref=e91]: 
                  - generic [ref=e92]: Overlays
              - listitem [ref=e93]:
                - generic [ref=e94] [cursor=pointer]:
                  - generic [ref=e95]: 
                  - generic [ref=e96]: Patterns
              - listitem [ref=e97]:
                - generic [ref=e98] [cursor=pointer]:
                  - generic [ref=e99]: 
                  - generic [ref=e100]: Primitives
              - listitem [ref=e101]:
                - generic [ref=e102] [cursor=pointer]:
                  - generic [ref=e103]: 
                  - generic [ref=e104]: States
      - link " - 1.2.0" [ref=e106] [cursor=pointer]:
        - /url: https://github.com/phenixdigital/phoenix_storybook
        - generic [ref=e107]: 
        - text: "- 1.2.0"
      - text:   
    - text:                                                                         
    - generic [ref=e109]:
      - generic [ref=e110]:
        - generic [ref=e111]:
          - heading "Radio" [level=2] [ref=e112]
          - navigation [ref=e114]:
            - link " Stories" [ref=e115] [cursor=pointer]:
              - /url: "#"
              - generic [ref=e116]:
                - generic [ref=e117]: 
                - generic [ref=e118]: Stories
            - link " Playground" [ref=e119] [cursor=pointer]:
              - /url: "#"
              - generic [ref=e120]:
                - generic [ref=e121]: 
                - text: Playground
            - link " Source" [ref=e122] [cursor=pointer]:
              - /url: "#"
              - generic [ref=e123]:
                - generic [ref=e124]: 
                - text: Source
        - paragraph [ref=e126]: Radio component variations
        - generic [ref=e127]:
          - generic [ref=e128] [cursor=pointer]:
            - generic [ref=e129]: 
            - text: Read more
          - text: 
      - generic [ref=e130]:
        - generic [ref=e131]:
          - generic [ref=e132]:
            - link "CSV selected from the ordinary export format choices." [ref=e133] [cursor=pointer]:
              - /url: "#selected"
              - text:  CSV selected from the ordinary export format choices.
            - text: 
          - paragraph [ref=e135]: The shared radio fixture supplies both CSV and NDJSON choices.
          - group "Export format" [ref=e140]:
            - generic [ref=e141]:
              - radio "CSV" [checked] [ref=e142]
              - text: CSV
            - generic [ref=e143]:
              - radio "NDJSON" [ref=e144]
              - text: NDJSON
          - generic [ref=e145]:
            - text: 
            - generic [ref=e146]: "<.threadline_preview theme=\"dark\"> <.radio name=\"export_format_selected\" value=\"CSV\" options={[{\"CSV\", \"CSV\"}, {\"NDJSON\", \"NDJSON\"}]} aria-label=\"Export format\" /> </.threadline_preview>"
        - generic [ref=e147]:
          - generic [ref=e148]:
            - link "No export format selected yet." [ref=e149] [cursor=pointer]:
              - /url: "#unselected"
              - text:  No export format selected yet.
            - text: 
          - paragraph [ref=e151]: The supported nil value leaves both native radio options unchecked.
          - group "Export format" [ref=e156]:
            - generic [ref=e157]:
              - radio "CSV" [ref=e158]
              - text: CSV
            - generic [ref=e159]:
              - radio "NDJSON" [ref=e160]
              - text: NDJSON
          - generic [ref=e161]:
            - text: 
            - generic [ref=e162]: "<.threadline_preview theme=\"dark\"> <.radio name=\"export_format_unselected\" value={nil} options={[{\"CSV\", \"CSV\"}, {\"NDJSON\", \"NDJSON\"}]} aria-label=\"Export format\" /> </.threadline_preview>"
        - generic [ref=e163]:
          - generic [ref=e164]:
            - link "Selected export format with both radio options disabled." [ref=e165] [cursor=pointer]:
              - /url: "#disabled"
              - text:  Selected export format with both radio options disabled.
            - text: 
          - paragraph [ref=e167]: The disabled state is applied to each native radio input.
          - group "Export format" [ref=e172]:
            - generic [ref=e173]:
              - radio "CSV" [checked] [disabled] [ref=e174]
              - text: CSV
            - generic [ref=e175]:
              - radio "NDJSON" [disabled] [ref=e176]
              - text: NDJSON
          - generic [ref=e177]:
            - text: 
            - generic [ref=e178]: "<.threadline_preview theme=\"dark\"> <.radio disabled name=\"export_format_disabled\" value=\"CSV\" options={[{\"CSV\", \"CSV\"}, {\"NDJSON\", \"NDJSON\"}]} aria-label=\"Export format\" /> </.threadline_preview>"
        - generic [ref=e179]:
          - generic [ref=e180]:
            - link "Long and non-ASCII labels wrap without losing option names." [ref=e181] [cursor=pointer]:
              - /url: "#long-labels"
              - text:  Long and non-ASCII labels wrap without losing option names.
            - text: 
          - paragraph [ref=e183]: Uses the shared long_string and non_ascii samples as radio labels.
          - group "Audit context" [ref=e188]:
            - generic [ref=e189]:
              - 'radio "Audit: Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer." [ref=e190]'
              - text: "Audit: Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer."
            - generic [ref=e191]:
              - 'radio "Subject: Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45." [checked] [ref=e192]'
              - text: "Subject: Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45."
          - generic [ref=e193]:
            - text: 
            - generic [ref=e194]: "<.threadline_preview theme=\"dark\"> <.radio name=\"audit_context_long_labels\" value=\"unicode-subject\" options={[{\"Audit: Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer.\", \"long-audit-context\"}, {\"Subject: Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45.\", \"unicode-subject\"}]} aria-label=\"Audit context\" /> </.threadline_preview>"
```

# Test source

```ts
  3809 |         initialState: { openPanels: initiallyOpen, trigger: await trigger.innerText() },
  3810 |         nativeDocumentation,
  3811 |         openedState: {
  3812 |           title: "Audit filter drawer",
  3813 |           action: "ticket.reopened",
  3814 |           visibleLayers,
  3815 |           route: initialRoute,
  3816 |         },
  3817 |         closePaths: { applyFilters: { closed: true, routeUnchanged: true } },
  3818 |         shellScreenshot,
  3819 |         openScreenshot,
  3820 |       };
  3821 |       break;
  3822 |     }
  3823 |     default:
  3824 |       scenario = { route: story.path, observed: false };
  3825 |   }
  3826 | 
  3827 |   const artifact = await retainEvidence(
  3828 |     testInfo,
  3829 |     `${story.category}-scenario.json`,
  3830 |     `${JSON.stringify({ route: story.path, fixtureMarker: story.marker, ...scenario }, null, 2)}\n`,
  3831 |     "application/json",
  3832 |     evidenceTarget,
  3833 |   );
  3834 |   return { ...scenario, artifact };
  3835 | }
  3836 | 
  3837 | test.describe("operator Storybook maintainer lane", () => {
  3838 |   test("light/system Playwright lane includes only the bounded Storybook smoke", () => {
  3839 |     const config = readFileSync(resolve(process.cwd(), "playwright.config.ts"), "utf8");
  3840 | 
  3841 |     expect(config).toContain("desktop-chromium-light");
  3842 |     expect(config).toContain("operator-storybook\\.spec\\.ts");
  3843 |     expect(config).not.toContain("operator-.*\\.spec\\.ts");
  3844 |   });
  3845 | 
  3846 |   test("renders the Storybook index with local assets and Threadline framing", async ({
  3847 |     page,
  3848 |   }) => {
  3849 |     await page.goto(storybookIndexPath);
  3850 | 
  3851 |     await expect(page).toHaveURL(/\/dev\/storybook/);
  3852 |     await expect(page.locator("body")).toContainText(/Storybook|Threadline/i);
  3853 |     await expect(
  3854 |       page.locator(
  3855 |         '[href*="/dev/storybook/assets"], [src*="/dev/storybook/assets"]',
  3856 |       ).first(),
  3857 |     ).toBeAttached();
  3858 |   });
  3859 | 
  3860 |   test("Phase258 Coverage mounted verdict evidence", async ({ page }, testInfo) => {
  3861 |     const target = phase258EvidenceTarget();
  3862 |     const finishResourceCapture = beginResourceCapture(page);
  3863 |     await login(page);
  3864 |     await page.goto(coverageMountedPath);
  3865 |     await expect(page).toHaveURL(/\/audit\/coverage\?schema=public$/);
  3866 |     await expect(page.getByRole("heading", { name: "Audit coverage" })).toBeVisible();
  3867 |     await expect(page.getByRole("region", { name: "Selected schema readiness" })).toBeVisible();
  3868 | 
  3869 |     const resources = await finishResourceCapture();
  3870 |     const identity = collectPhase258ServingIdentity(page, coverageMountedPath, resources, target);
  3871 |     const identityArtifact = await retainEvidence(
  3872 |       testInfo,
  3873 |       "coverage-mounted-process-and-source.json",
  3874 |       `${JSON.stringify(identity, null, 2)}\n`,
  3875 |       "application/json",
  3876 |       target,
  3877 |     );
  3878 |     assertPhase258ServingIdentity(identity);
  3879 | 
  3880 |     const inlineAssets = await collectServedInlineAssets(page);
  3881 |     const assetsArtifact = await retainEvidence(
  3882 |       testInfo,
  3883 |       "coverage-mounted-served-assets.json",
  3884 |       `${JSON.stringify(inlineAssets, null, 2)}\n`,
  3885 |       "application/json",
  3886 |       target,
  3887 |     );
  3888 |     assertServedInlineAssets(inlineAssets);
  3889 | 
  3890 |     const observation = await collectCoverageMountedEvidence(page, testInfo, target);
  3891 |     console.info(
  3892 |       `[phase-258 mounted baseline] identity=${identityArtifact} assets=${assetsArtifact} observation=${observation.artifact}`,
  3893 |     );
  3894 |   });
  3895 | 
  3896 | for (const story of phase260FocusedStories) {
  3897 |   test(`Phase260 focused component ${story.name} (${story.routeKey})`, async ({ page }, testInfo) => {
  3898 |     const evidenceTarget = evidenceTargetForStory(testInfo, story.path);
  3899 |     const route = `${story.path}`;
  3900 |     await page.setViewportSize({ width: 1280, height: 900 });
  3901 |     const finishResourceCapture = beginResourceCapture(page);
  3902 |     await page.goto(route);
  3903 |     const resources = await finishResourceCapture();
  3904 |     const servingIdentity = collectServingIdentity(page, story.path, resources);
  3905 |     assertServingIdentity(servingIdentity);
  3906 | 
  3907 |     if (evidenceTarget.phase === "260") {
  3908 |       expect(evidenceTarget.state).toBe("after");
> 3909 |       expect(servingIdentity.candidate.dirtyPaths, "Phase260 captures must identify a committed clean source revision").toEqual([]);
       |                                                                                                                         ^ Error: Phase260 captures must identify a committed clean source revision
  3910 |       expect(servingIdentity.candidate.revision).toMatch(/^[a-f0-9]{40}$/);
  3911 |       expect(servingIdentity.candidate.sourceDigests[story.sourcePath]).toMatch(/^[a-f0-9]{64}$/);
  3912 |       expect(servingIdentity.candidate.sourceDigests[story.productionSourcePath]).toMatch(/^[a-f0-9]{64}$/);
  3913 |     }
  3914 | 
  3915 |     const servingIdentityArtifact = await retainEvidence(
  3916 |       testInfo,
  3917 |       `${story.routeKey}-serving-identity.json`,
  3918 |       `${JSON.stringify(servingIdentity, null, 2)}\n`,
  3919 |       "application/json",
  3920 |       evidenceTarget,
  3921 |     );
  3922 |     const documentation = await inspectPhase260VariationDocumentation(page, story);
  3923 |     const firstAnchor = documentation.variations[0];
  3924 |     await page.goto(`${story.path}${firstAnchor.href}`);
  3925 |     await expect(page.locator(`[id="${firstAnchor.targetId}"]`), "the first native variation link opens directly").toBeInViewport();
  3926 |     expect(page.url().endsWith(firstAnchor.href), "the direct variation link remains in the Storybook route").toBe(true);
  3927 | 
  3928 |     const observations = [];
  3929 |     const screenshots = [];
  3930 |     for (const width of [320, 375, 1280]) {
  3931 |       for (const shellMode of ["light", "dark"] as const) {
  3932 |         await setStorybookColorMode(page, shellMode);
  3933 |         await page.evaluate(() => {
  3934 |           const scroller = document.querySelector<HTMLElement>("#psb-live-container");
  3935 |           if (scroller) scroller.scrollTop = 0;
  3936 |           window.scrollTo(0, 0);
  3937 |         });
  3938 |         const observation = await inspectPhase260Viewport(page, story, width);
  3939 |         const screenshot = await retainEvidence(
  3940 |           testInfo,
  3941 |           `${story.routeKey}-${width}-${shellMode}.png`,
  3942 |           await page.screenshot({ animations: "disabled", fullPage: true }),
  3943 |           "image/png",
  3944 |           evidenceTarget,
  3945 |         );
  3946 |         screenshots.push({ viewport: width, shellMode, path: screenshot });
  3947 |         observations.push({ shellMode, ...observation });
  3948 |       }
  3949 |     }
  3950 | 
  3951 |     const receipt = {
  3952 |       phase: 260,
  3953 |       captureState: evidenceTarget.state,
  3954 |       captureId: evidenceTarget.runId,
  3955 |       route: story.path,
  3956 |       productionFunction: story.productionFunction,
  3957 |       fixtureProvenance: story.fixture,
  3958 |       fixtureDetails: story.fixtureDetails,
  3959 |       authoredProductTheme: "dark",
  3960 |       nativeDocumentation: documentation,
  3961 |       servingAppIdentity: servingIdentity,
  3962 |       observations,
  3963 |       screenshots,
  3964 |       comparisonLimits: [
  3965 |         "This is an after capture for the focused static Storybook route; no matched before image is claimed.",
  3966 |         "The Storybook shell mode is recorded separately from the authored Threadline product theme.",
  3967 |         "Managed browser chrome zoom is not observable; device scale, visualViewport scale and CSS zoom are recorded.",
  3968 |         "Static button previews do not prove mounted authorization, submissions, route transitions or mutations.",
  3969 |       ],
  3970 |     };
  3971 |     const receiptArtifact = await retainEvidence(
  3972 |       testInfo,
  3973 |       `${story.routeKey}-responsive-variations.json`,
  3974 |       `${JSON.stringify(receipt, null, 2)}\n`,
  3975 |       "application/json",
  3976 |       evidenceTarget,
  3977 |     );
  3978 |     expect(receiptArtifact.startsWith(`${evidenceTarget.artifactPrefix}/${evidenceTarget.runId}-`)).toBe(true);
  3979 |     console.info(`[phase-260 focused component] route=${story.path} identity=${servingIdentityArtifact} receipt=${receiptArtifact}`);
  3980 |   });
  3981 | }
  3982 | 
  3983 | test("Phase260 focused foundation page (foundations/index)", async ({ page }, testInfo) => {
  3984 |   const storyPath = "/dev/storybook/foundations/index";
  3985 |   const evidenceTarget = evidenceTargetForStory(testInfo, storyPath);
  3986 |   await page.setViewportSize({ width: 1280, height: 900 });
  3987 |   const finishResourceCapture = beginResourceCapture(page);
  3988 |   await page.goto(storyPath);
  3989 |   const resources = await finishResourceCapture();
  3990 |   const servingIdentity = collectServingIdentity(page, storyPath, resources);
  3991 |   assertServingIdentity(servingIdentity);
  3992 | 
  3993 |   if (evidenceTarget.phase === "260") {
  3994 |     expect(evidenceTarget.state).toBe("after");
  3995 |     expect(servingIdentity.candidate.dirtyPaths, "Phase260 captures must identify a committed clean source revision").toEqual([]);
  3996 |     expect(servingIdentity.candidate.sourceDigests["examples/threadline_phoenix/storybook/foundations/index.story.exs"]).toMatch(/^[a-f0-9]{64}$/);
  3997 |     expect(servingIdentity.candidate.sourceDigests["examples/threadline_phoenix/storybook/components/display/code_block.story.exs"]).toMatch(/^[a-f0-9]{64}$/);
  3998 |   }
  3999 | 
  4000 |   const identityArtifact = await retainEvidence(
  4001 |     testInfo,
  4002 |     "foundation-page-serving-identity.json",
  4003 |     `${JSON.stringify(servingIdentity, null, 2)}\n`,
  4004 |     "application/json",
  4005 |     evidenceTarget,
  4006 |   );
  4007 |   const documentation = await inspectPageStoryDocumentation(page, storyPath);
  4008 |   const docBody = page.locator("#psb-doc-next").first();
  4009 |   for (const href of [
```