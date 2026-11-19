# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: operator-storybook.spec.ts >> operator Storybook maintainer lane >> Phase260 focused component Modal (overlays/modal)
- Location: tests/operator-storybook.spec.ts:4748:3

# Error details

```
Error: expect(locator).toHaveAttribute(expected) failed

Locator:  locator('.psb-variation-anchor-link').first().locator('xpath=ancestor::*[contains(concat(\' \', normalize-space(@class), \' \'), \' psb-variation-block \')][1]').getByRole('textbox', { name: 'Confirmation text', exact: true })
Expected: "text"
Received: ""
Timeout:  15000ms

Call log:
  - Expect "toHaveAttribute" with timeout 15000ms
  - waiting for locator('.psb-variation-anchor-link').first().locator('xpath=ancestor::*[contains(concat(\' \', normalize-space(@class), \' \'), \' psb-variation-block \')][1]').getByRole('textbox', { name: 'Confirmation text', exact: true })
    34 × locator resolved to <input value="default" class="tl-control" data-tl-initial-focus="" id="storybook-prune-confirm" name="storybook-prune-confirm"/>
       - unexpected value "null"

```

```yaml
- textbox "Confirmation text": default
```

# Test source

```ts
  2242 |       for (const text of variation.textIncludes) await expect(component).toContainText(text);
  2243 |     }
  2244 |     if ("overlayInteraction" in variation && variation.overlayInteraction.kind === "tooltip") {
  2245 |       await expect(component).toHaveAttribute("role", "tooltip");
  2246 |       await expect(component).toHaveAttribute("id", variation.overlayInteraction.describedBy);
  2247 |       await expect(component).toBeVisible();
  2248 |     }
  2249 |     if ("overlayInteraction" in variation && variation.overlayInteraction.kind === "popover") {
  2250 |       await expect(component).toHaveAttribute("role", "dialog");
  2251 |       await expect(component).toHaveAttribute("aria-labelledby", `${variation.componentId}-trigger`);
  2252 |       if (variation.overlayInteraction.open) await expect(component).toBeVisible();
  2253 |       else await expect(component).toBeHidden();
  2254 |     }
  2255 |     if ("overlayInteraction" in variation && variation.overlayInteraction.kind === "dropdown") {
  2256 |       await expect(component).toHaveAttribute("role", "menu");
  2257 |       await expect(component).toHaveAttribute("aria-labelledby", `${variation.componentId.replace(/-menu$/, "")}-button`);
  2258 |       if (variation.overlayInteraction.open) await expect(component).toBeVisible();
  2259 |       else await expect(component).toBeHidden();
  2260 |       if ("menuItems" in variation) {
  2261 |         const menuItems = component.locator('[role="menuitem"]');
  2262 |         await expect(menuItems).toHaveCount(variation.menuItems.length);
  2263 |         for (const [index, text] of variation.menuItems.entries()) {
  2264 |           await expect(menuItems.nth(index)).toHaveText(text);
  2265 |           await expect(menuItems.nth(index)).toHaveAttribute("aria-disabled", "true");
  2266 |           await expect(menuItems.nth(index)).not.toHaveAttribute("href");
  2267 |         }
  2268 |       }
  2269 |     }
  2270 |     if ("overlayInteraction" in variation && variation.overlayInteraction.kind === "accordion") {
  2271 |       await expect(component).toHaveAttribute("role", "region");
  2272 |       await expect(component).toHaveAttribute(
  2273 |         "aria-labelledby",
  2274 |         `${variation.componentId.replace(/-content$/, "")}-button`,
  2275 |       );
  2276 |       const trigger = variationBlock.getByRole("button", {
  2277 |         name: variation.overlayInteraction.triggerName,
  2278 |         exact: true,
  2279 |       });
  2280 |       await expect(trigger).toHaveAttribute("aria-expanded", String(variation.overlayInteraction.expanded));
  2281 |       if (variation.overlayInteraction.open) await expect(component).toBeVisible();
  2282 |       else await expect(component).toBeHidden();
  2283 |     }
  2284 |     if (
  2285 |       "overlayInteraction" in variation &&
  2286 |       (variation.overlayInteraction.kind === "modal" || variation.overlayInteraction.kind === "drawer")
  2287 |     ) {
  2288 |       const dialog = component.locator('[role="dialog"]');
  2289 |       await expect(dialog).toHaveAttribute("aria-modal", "true");
  2290 |       await expect(dialog.getByRole("heading", { name: variation.name, exact: true })).toBeVisible();
  2291 |     }
  2292 |     if ("overlayInteraction" in variation && variation.overlayInteraction.kind !== "tooltip") {
  2293 |       const panelBox = await component.boundingBox();
  2294 |       if (variation.overlayInteraction.open) {
  2295 |         expect(panelBox, `${variation.id} open panel has geometry at ${width}px`).not.toBeNull();
  2296 |         expect(panelBox!.x, `${variation.id} stays within the viewport at ${width}px`).toBeGreaterThanOrEqual(-1);
  2297 |         expect(panelBox!.x + panelBox!.width, `${variation.id} stays within the viewport at ${width}px`).toBeLessThanOrEqual(width + 1);
  2298 |         const panelOverflow = await component.evaluate((element) => ({
  2299 |           clientWidth: (element as HTMLElement).clientWidth,
  2300 |           scrollWidth: (element as HTMLElement).scrollWidth,
  2301 |         }));
  2302 |         expect(panelOverflow.scrollWidth, `${variation.id} content fits its panel at ${width}px: ${JSON.stringify(panelOverflow)}`).toBeLessThanOrEqual(panelOverflow.clientWidth + 1);
  2303 |       }
  2304 |     }
  2305 |     if ("codeText" in variation) await expect(component.locator("code")).toHaveText(variation.codeText);
  2306 |     if ("referenceValue" in variation) {
  2307 |       const reference = component.locator(".tl-secondary-ref");
  2308 |       await expect(reference).toHaveAttribute("title", variation.referenceValue);
  2309 |       await expect(reference).toHaveAttribute("data-tl-copy", variation.referenceValue);
  2310 |     }
  2311 |     if ("copyLabel" in variation) {
  2312 |       await expect(component.getByRole("button", { name: variation.copyLabel, exact: true })).toBeVisible();
  2313 |     }
  2314 |     if ("fullValue" in variation) {
  2315 |       const variationBlock = page.locator(".psb-variation-block").filter({ has: component }).first();
  2316 |       await expect(variationBlock.locator(".tl-full-value summary")).toHaveText(
  2317 |         "Show full long audit change reference",
  2318 |       );
  2319 |       await expect(variationBlock.locator(".tl-full-value code")).toHaveText(variation.fullValue);
  2320 |     }
  2321 |     if ("elementTag" in variation) {
  2322 |       expect(await component.evaluate((element) => element.tagName.toLowerCase())).toBe(variation.elementTag.toLowerCase());
  2323 |     }
  2324 |     if ("labelTarget" in variation) {
  2325 |       await expect(component).toHaveAttribute("for", variation.labelTarget);
  2326 |       const target = variationBlock.locator(`#${variation.labelTarget}`);
  2327 |       await expect(target).toHaveCount(1);
  2328 |       await expect(target).toHaveAttribute("type", "text");
  2329 |     }
  2330 |     if ("describedControl" in variation) {
  2331 |       await expect(component).toHaveAttribute("id", variation.componentId);
  2332 |       const control = variationBlock.locator(`#${variation.describedControl}`);
  2333 |       await expect(control).toHaveCount(1);
  2334 |       await expect(control).toHaveAttribute("aria-describedby", variation.componentId);
  2335 |     }
  2336 |     if ("formControl" in variation) {
  2337 |       const control = variationBlock.getByRole(variation.formControl.role, {
  2338 |         name: variation.formControl.label,
  2339 |         exact: true,
  2340 |       });
  2341 |       if ("type" in variation.formControl) {
> 2342 |         await expect(control).toHaveAttribute("type", variation.formControl.type);
       |                               ^ Error: expect(locator).toHaveAttribute(expected) failed
  2343 |       }
  2344 |       await expect(control).toHaveValue(variation.formControl.value);
  2345 |       if ("checked" in variation.formControl) {
  2346 |         if (variation.formControl.checked) await expect(control).toBeChecked();
  2347 |         else await expect(control).not.toBeChecked();
  2348 |       }
  2349 |       if ("disabled" in variation.formControl) {
  2350 |         if (variation.formControl.disabled) await expect(control).toBeDisabled();
  2351 |         else await expect(control).toBeEnabled();
  2352 |       }
  2353 |       if ("describedBy" in variation.formControl) {
  2354 |         if (variation.formControl.describedBy === null) {
  2355 |           await expect(control).not.toHaveAttribute("aria-describedby");
  2356 |         } else {
  2357 |           await expect(control).toHaveAttribute("aria-describedby", variation.formControl.describedBy);
  2358 |         }
  2359 |       }
  2360 |       if ("helpText" in variation.formControl) {
  2361 |         await expect(variationBlock.locator(`#${variation.componentId}-help`)).toHaveText(
  2362 |           variation.formControl.helpText,
  2363 |         );
  2364 |       }
  2365 |       if ("errorText" in variation.formControl) {
  2366 |         await expect(variationBlock.locator(`#${variation.componentId}-error`)).toHaveText(
  2367 |           variation.formControl.errorText,
  2368 |         );
  2369 |       }
  2370 |     }
  2371 |     if ("ariaChecked" in variation) {
  2372 |       await expect(component).toHaveAttribute("aria-checked", String(variation.ariaChecked));
  2373 |     }
  2374 |     if ("comboboxOptions" in variation) {
  2375 |       await expect(component).toHaveAttribute("aria-expanded", "false");
  2376 |       await expect(component).toHaveAttribute("aria-haspopup", "listbox");
  2377 |       await expect(component).toHaveAttribute("aria-controls", variation.comboboxOptions.listboxId);
  2378 |       await expect(component).toHaveAttribute("aria-autocomplete", "list");
  2379 |       const listbox = variationBlock.locator(`#${variation.comboboxOptions.listboxId}`);
  2380 |       await expect(listbox).toHaveAttribute("role", "listbox");
  2381 |       await expect(listbox).toHaveAttribute("aria-label", variation.comboboxOptions.name);
  2382 |       await expect(listbox).toBeHidden();
  2383 |       const options = listbox.locator('[role="option"]');
  2384 |       await expect(options).toHaveCount(variation.comboboxOptions.options.length);
  2385 |       for (const [index, option] of variation.comboboxOptions.options.entries()) {
  2386 |         await expect(options.nth(index)).toHaveText(option.label);
  2387 |         await expect(options.nth(index)).toHaveAttribute("data-value", option.value);
  2388 |       }
  2389 |     }
  2390 |     if ("dataTable" in variation) {
  2391 |       await expect(component).toHaveAttribute("aria-label", variation.name);
  2392 |       await expect(component.locator("tbody")).toHaveAttribute("id", `${variation.componentId}-body`);
  2393 |       const headers = component.locator("thead th");
  2394 |       await expect(headers).toHaveText(variation.dataTable.headers);
  2395 |       const rows = component.locator("tbody > tr");
  2396 |       await expect(rows).toHaveCount(variation.dataTable.rows.length);
  2397 |
  2398 |       for (const [rowIndex, expectedRow] of variation.dataTable.rows.entries()) {
  2399 |         const row = rows.nth(rowIndex);
  2400 |         await expect(row).toHaveAttribute("id", `${variation.componentId}-${expectedRow.key}`);
  2401 |         await expect(row).toHaveAttribute("data-status", expectedRow.status);
  2402 |         const cells = row.locator("td");
  2403 |         await expect(cells).toHaveCount(variation.dataTable.headers.length);
  2404 |
  2405 |         for (const [cellIndex, expectedText] of expectedRow.cells.entries()) {
  2406 |           const cell = cells.nth(cellIndex);
  2407 |           await expect(cell).toHaveAttribute("data-label", variation.dataTable.headers[cellIndex]);
  2408 |           await expect(cell).toHaveText(expectedText);
  2409 |         }
  2410 |       }
  2411 |     }
  2412 |     if ("dataPanel" in variation) {
  2413 |       await expect(component).toHaveAttribute("data-state", variation.dataPanel.state);
  2414 |       const panel = component.locator(
  2415 |         "xpath=ancestor::section[contains(concat(' ', normalize-space(@class), ' '), ' tl-data-panel ')][1]",
  2416 |       );
  2417 |       await expect(panel).toHaveCount(1);
  2418 |       const dataContent = panel.locator(".tl-kv");
  2419 |       const pager = panel.locator(".tl-data-panel__pager .tl-pager");
  2420 |       if (variation.dataPanel.hasData) await expect(dataContent).toBeVisible();
  2421 |       else await expect(dataContent).toHaveCount(0);
  2422 |       if (variation.dataPanel.hasPager) await expect(pager).toBeVisible();
  2423 |       else await expect(pager).toHaveCount(0);
  2424 |       if ("busy" in variation.dataPanel) {
  2425 |         await expect(component.getByRole("status")).toHaveAttribute("aria-busy", "true");
  2426 |       }
  2427 |       if (variation.dataPanel.state === "empty") await expect(component.getByRole("status")).toBeVisible();
  2428 |       if ("alert" in variation.dataPanel) await expect(component.getByRole("alert")).toBeVisible();
  2429 |       if ("stale" in variation.dataPanel) {
  2430 |         await expect(panel.locator('.tl-alert--warning[role="status"]')).toHaveText(variation.dataPanel.stale);
  2431 |       }
  2432 |     }
  2433 |     if ("coverageHeading" in variation) {
  2434 |       await expect(component.locator(".tl-coverage-verdict__title")).toHaveText(variation.coverageHeading);
  2435 |       const counts = component.locator(".tl-coverage-verdict__count");
  2436 |       await expect(counts).toHaveCount(variation.coverageCounts.length);
  2437 |       for (const [index, expected] of variation.coverageCounts.entries()) {
  2438 |         const count = counts.nth(index);
  2439 |         await expect(count.locator("dt")).toHaveText(expected.label);
  2440 |         await expect(count.locator("dd")).toHaveText(expected.value);
  2441 |       }
  2442 |     }
```