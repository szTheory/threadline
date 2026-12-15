# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: operator-storybook.spec.ts >> operator Storybook maintainer lane >> Phase260 focused component Toolbar (components/page/toolbar)
- Location: tests/operator-storybook.spec.ts:3581:3

# Error details

```
Error: expect(locator).toContainText(expected) failed

Locator: locator('#psb-doc-next .psb-doc').first()
Timeout: 15000ms
- Expected substring  - 1
+ Received string     + 7

- The static toolbar does not submit filters or query host records.
+
+       These variations render Threadline.OperatorSurface.UI.Page.toolbar/1 with production
+ filter fields and action buttons.
+ Fixture provenance: ThreadlinePhoenixWeb.Storybook.Fixtures.sample("disabled") and
+ sample("long_string"). The disabled variation marks both child controls disabled; the
+ static toolbar does not submit filters or query host records.
+     

Call log:
  - Expect "toContainText" with timeout 15000ms
  - waiting for locator('#psb-doc-next .psb-doc').first()
    34 × locator resolved to <div class="psb psb-doc psb:text-sm psb:md:text-base psb:leading-7 psb:text-slate-700 psb:dark:text-slate-500">…</div>
       - unexpected value "
      These variations render Threadline.OperatorSurface.UI.Page.toolbar/1 with production
filter fields and action buttons.
Fixture provenance: ThreadlinePhoenixWeb.Storybook.Fixtures.sample("disabled") and
sample("long_string"). The disabled variation marks both child controls disabled; the
static toolbar does not submit filters or query host records.
    "

```

```yaml
- paragraph:
  - text: These variations render
  - code: Threadline.OperatorSurface.UI.Page.toolbar/1
  - text: with production filter fields and action buttons.
- paragraph:
  - text: "Fixture provenance:"
  - code: ThreadlinePhoenixWeb.Storybook.Fixtures.sample("disabled")
  - text: and
  - code: sample("long_string")
  - text: . The disabled variation marks both child controls disabled; the static toolbar does not submit filters or query host records.
```

# Test source

```ts
  1243 |   expect(identity.phase258.captureId).not.toBe("");
  1244 |   expect(identity.phase258.sourceDigests).toBeDefined();
  1245 | }
  1246 | 
  1247 | async function collectServedInlineAssets(page: Page) {
  1248 |   const localCss = orderedStyleSegments
  1249 |     .map((file) => readFileSync(resolve(repositoryRoot, `lib/threadline/operator_surface/style/${file}`), "utf8"))
  1250 |     .join("");
  1251 |   const renderedPreviews = await page.locator(".threadline-ui[data-tl-theme]").evaluateAll((roots) =>
  1252 |     roots.map((root) => ({
  1253 |       theme: root.getAttribute("data-tl-theme"),
  1254 |       styles: Array.from(root.querySelectorAll(":scope > style")).map((style) => style.textContent ?? ""),
  1255 |     })),
  1256 |   );
  1257 |   const styleBlocks = renderedPreviews.flatMap((preview) =>
  1258 |     preview.styles.map((css, index) => ({
  1259 |       theme: preview.theme,
  1260 |       index,
  1261 |       bytes: Buffer.byteLength(css),
  1262 |       sha256: sha256(css),
  1263 |       containsThreadlineTokens: css.includes("--tl-color-bg"),
  1264 |       containsFontFaces: css.includes("@font-face"),
  1265 |       css,
  1266 |     })),
  1267 |   );
  1268 |   const cssCopies = styleBlocks
  1269 |     .filter((style) => style.containsThreadlineTokens)
  1270 |     .map(({ theme, bytes, sha256: digest, css }) => ({
  1271 |       theme,
  1272 |       bytes,
  1273 |       sha256: digest,
  1274 |       exactLocalMatch: css === localCss,
  1275 |     }));
  1276 |   const fontFaces = styleBlocks.flatMap((style) =>
  1277 |     [...style.css.matchAll(/@font-face\s*\{([^}]*)\}/gs)].map(([, block]) => {
  1278 |       const family = block.match(/font-family:\s*"([^"]+)"/)?.[1] ?? "";
  1279 |       const weight = block.match(/font-weight:\s*([^;]+);/)?.[1]?.trim() ?? "";
  1280 |       const encoded = block.match(/url\("data:font\/woff2;base64,([^"]+)"\)/)?.[1] ?? "";
  1281 |       const asset = approvedFontAssets.find((font) => font.family === family && font.weight === weight);
  1282 |       const servedBytes = encoded ? Buffer.from(encoded, "base64") : Buffer.alloc(0);
  1283 |       const localBytes = asset
  1284 |         ? readFileSync(resolve(repositoryRoot, `brand/assets/fonts/web/${asset.file}`))
  1285 |         : Buffer.alloc(0);
  1286 | 
  1287 |       return {
  1288 |         theme: style.theme,
  1289 |         family,
  1290 |         weight,
  1291 |         style: block.match(/font-style:\s*([^;]+);/)?.[1]?.trim() ?? "",
  1292 |         display: block.match(/font-display:\s*([^;]+);/)?.[1]?.trim() ?? "",
  1293 |         formatWoff2: block.includes('format("woff2")'),
  1294 |         asset: asset?.file ?? null,
  1295 |         servedSha256: sha256(servedBytes),
  1296 |         localSha256: asset ? sha256(localBytes) : null,
  1297 |         bytesMatch: Boolean(asset && servedBytes.equals(localBytes)),
  1298 |       };
  1299 |     }),
  1300 |   );
  1301 |   const uniqueFaces = new Map(fontFaces.map((face) => [`${face.family}:${face.weight}`, face]));
  1302 | 
  1303 |   return {
  1304 |     threadlineThemes: renderedPreviews.map((preview) => preview.theme),
  1305 |     styleBlocks: styleBlocks.map(({ css: _css, ...style }) => style),
  1306 |     css: {
  1307 |       declaredCascadeOrder: orderedStyleSegments,
  1308 |       localSha256: sha256(localCss),
  1309 |       copies: cssCopies,
  1310 |       exactMatch: cssCopies.length > 0 && cssCopies.every((copy) => copy.exactLocalMatch),
  1311 |     },
  1312 |     fonts: {
  1313 |       uniqueFaceCount: uniqueFaces.size,
  1314 |       faces: fontFaces,
  1315 |       allBytesMatch: fontFaces.length > 0 && fontFaces.every((face) => face.bytesMatch),
  1316 |     },
  1317 |   };
  1318 | }
  1319 | 
  1320 | function assertServedInlineAssets(assets: Awaited<ReturnType<typeof collectServedInlineAssets>>) {
  1321 |   expect.soft(assets.css.exactMatch, "each reported route must serve the declared Threadline CSS").toBe(true);
  1322 |   expect.soft(assets.fonts.uniqueFaceCount, "each reported route must serve all four approved font faces").toBe(4);
  1323 |   expect.soft(assets.fonts.allBytesMatch, "served fonts must match their approved WOFF2 bytes").toBe(true);
  1324 |   for (const face of assets.fonts.faces) {
  1325 |     expect.soft(face.style).toBe("normal");
  1326 |     expect.soft(face.display).toBe("swap");
  1327 |     expect.soft(face.formatWoff2).toBe(true);
  1328 |   }
  1329 | }
  1330 | 
  1331 | async function inspectPhase260VariationDocumentation(page: Page, story: (typeof phase260FocusedStories)[number]) {
  1332 |   const readMore = page.locator("#psb-read-more");
  1333 |   if (await readMore.isVisible()) await readMore.click();
  1334 | 
  1335 |   const purpose = page.getByText(story.purpose, { exact: true });
  1336 |   const docBody = page.locator("#psb-doc-next .psb-doc").first();
  1337 |   const anchors = page.locator(".psb-variation-anchor-link");
  1338 |   const outsideThreadlineTheme = (locator: Locator) =>
  1339 |     locator.evaluate((element) => element.closest(".threadline-ui") === null);
  1340 | 
  1341 |   await expect(purpose).toBeVisible();
  1342 |   await expect(docBody).toContainText(story.fixture);
> 1343 |   await expect(docBody).toContainText(story.limitation);
       |                         ^ Error: expect(locator).toContainText(expected) failed
  1344 |   await expect(anchors).toHaveCount(story.variations.length);
  1345 |   expect(await outsideThreadlineTheme(purpose), "component purpose stays in PhoenixStorybook documentation").toBe(true);
  1346 |   expect(await outsideThreadlineTheme(docBody), "component provenance and limits stay outside .threadline-ui").toBe(true);
  1347 | 
  1348 |   const variationAnchors = [];
  1349 |   for (const [index, variation] of story.variations.entries()) {
  1350 |     const anchor = anchors.nth(index);
  1351 |     const description = (await anchor.innerText()).trim();
  1352 |     const href = await anchor.getAttribute("href");
  1353 |     expect(description, `variation ${variation.id} has a native description`).not.toBe("");
  1354 |     expect(href, `variation ${variation.id} has a native deep link`).toMatch(/^#/);
  1355 |     const targetId = decodeURIComponent(new URL(href ?? "", page.url()).hash.slice(1));
  1356 |     const matchingTargets = await page.locator("[id]").evaluateAll(
  1357 |       (elements, id) => elements.filter((element) => element.id === id).length,
  1358 |       targetId,
  1359 |     );
  1360 |     expect(matchingTargets, `variation ${variation.id} anchor resolves to a rendered target`).toBe(1);
  1361 | 
  1362 |     const block = anchor.locator(
  1363 |       "xpath=ancestor::*[contains(concat(' ', normalize-space(@class), ' '), ' psb-variation-block ')][1]",
  1364 |     );
  1365 |     await expect(block, `variation ${variation.id} is a separate native block`).toHaveCount(1);
  1366 |     const note = block.locator(".psb-doc");
  1367 |     await expect(note, `variation ${variation.id} has a native note`).toBeVisible();
  1368 |     expect((await note.innerText()).trim()).not.toBe("");
  1369 |     expect(await outsideThreadlineTheme(anchor), `variation ${variation.id} description stays in Storybook chrome`).toBe(true);
  1370 |     expect(await outsideThreadlineTheme(note), `variation ${variation.id} note stays outside .threadline-ui`).toBe(true);
  1371 |     variationAnchors.push({ id: variation.id, description, href, targetId, note: (await note.innerText()).trim() });
  1372 |   }
  1373 | 
  1374 |   return {
  1375 |     purpose: await purpose.innerText(),
  1376 |     fixtureProvenance: story.fixture,
  1377 |     operationalLimit: story.limitation,
  1378 |     nativeDocumentationOutsideProductPreview: true,
  1379 |     variations: variationAnchors,
  1380 |   };
  1381 | }
  1382 | 
  1383 | async function inspectPhase260Viewport(page: Page, story: (typeof phase260FocusedStories)[number], width: number) {
  1384 |   await page.setViewportSize({ width, height: 900 });
  1385 | 
  1386 |   const componentProofs = [];
  1387 |   for (const [variationIndex, variation] of story.variations.entries()) {
  1388 |     const anchor = page.locator(".psb-variation-anchor-link").nth(variationIndex);
  1389 |     const variationBlock = anchor.locator(
  1390 |       "xpath=ancestor::*[contains(concat(' ', normalize-space(@class), ' '), ' psb-variation-block ')][1]",
  1391 |     );
  1392 | 
  1393 |     if ("absent" in variation && variation.absent) {
  1394 |       await expect(variationBlock.locator(".threadline-ui")).toHaveCount(1);
  1395 |       await expect(variationBlock.locator(".tl-pager"), `${variation.id} keeps the production zero-count omission`).toHaveCount(0);
  1396 |       componentProofs.push({
  1397 |         variationId: variation.id,
  1398 |         componentId: null,
  1399 |         role: null,
  1400 |         accessibleName: null,
  1401 |         renderedText: "",
  1402 |         state: variation.state,
  1403 |         fixture: variation.fixture,
  1404 |         disabled: false,
  1405 |         href: null,
  1406 |         elementTag: null,
  1407 |         modifierClass: null,
  1408 |       });
  1409 |       continue;
  1410 |     }
  1411 | 
  1412 |     const component = variationBlock.locator(`#${variation.componentId}`);
  1413 |     let semantic = component;
  1414 |     if (
  1415 |       variation.role === "button" ||
  1416 |       variation.role === "link" ||
  1417 |       (variation.role === "img" && variation.name !== "")
  1418 |     ) {
  1419 |       semantic = page.getByRole(variation.role, { name: variation.name, exact: true });
  1420 |     }
  1421 |     await expect(component, `${variation.id} has one component instance`).toHaveCount(1);
  1422 |     await expect(semantic, `${variation.id} keeps its accessible name`).toHaveCount(1);
  1423 |     await expect(semantic).toBeVisible();
  1424 |     await expect(component).toHaveAttribute("id", variation.componentId);
  1425 |     if ("textParts" in variation) {
  1426 |       const children = component.locator(":scope > *");
  1427 |       await expect(children).toHaveCount(variation.textParts.length);
  1428 |       for (const [index, text] of variation.textParts.entries()) {
  1429 |         await expect(children.nth(index)).toHaveText(text);
  1430 |       }
  1431 |     } else if ("text" in variation) {
  1432 |       await expect(component).toHaveText(variation.text);
  1433 |     }
  1434 |     if ("textIncludes" in variation) {
  1435 |       for (const text of variation.textIncludes) await expect(component).toContainText(text);
  1436 |     }
  1437 |     if ("codeText" in variation) await expect(component.locator("code")).toHaveText(variation.codeText);
  1438 |     if ("referenceValue" in variation) {
  1439 |       const reference = component.locator(".tl-secondary-ref");
  1440 |       await expect(reference).toHaveAttribute("title", variation.referenceValue);
  1441 |       await expect(reference).toHaveAttribute("data-tl-copy", variation.referenceValue);
  1442 |     }
  1443 |     if ("copyLabel" in variation) {
```