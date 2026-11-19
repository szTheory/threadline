# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: operator-storybook.spec.ts >> operator Storybook maintainer lane >> Phase260 focused component Drawer (overlays/drawer)
- Location: tests/operator-storybook.spec.ts:4748:3

# Error details

```
Error: expect(locator).toHaveText(expected) failed

Locator: locator('.psb-variation-anchor-link').first().locator('xpath=ancestor::*[contains(concat(\' \', normalize-space(@class), \' \'), \' psb-variation-block \')][1]').locator('#undefined-help')
Expected: "Filter the activity list to matching audit actions."
Timeout: 15000ms
Error: element(s) not found

Call log:
  - Expect "toHaveText" with timeout 15000ms
  - waiting for locator('.psb-variation-anchor-link').first().locator('xpath=ancestor::*[contains(concat(\' \', normalize-space(@class), \' \'), \' psb-variation-block \')][1]').locator('#undefined-help')

```

```yaml
- banner:
  - link " Live Storybook":
    - /url: /dev/storybook
  - button ""
  - button ""
  - navigation:  Overlays  Drawer
- heading "Drawer" [level=2]
- combobox:
  - option "Stories" [selected]
  - option "Playground"
  - option "Source"
- paragraph: Audit action filter drawer
- text:  Read less
- paragraph: This example uses the representative audit action value ticket.reopened.
- paragraph: Mounted route filtering remains with the host activity screen. Apply filters and Cancel only close this preview; they do not filter host data or establish mounted focus behavior.
- link "Open the drawer to inspect the production filter field and local close controls.":
  - /url: "#default"
- link "Open in playground ":
  - /url: /dev/storybook/overlays/drawer?tab=playground&variation_id=default
- paragraph: Apply filters and Cancel only close this preview; they do not filter host data or establish mounted focus behavior.
- button "Open audit filters"
- dialog "Audit filter drawer":
  - heading "Audit filter drawer" [level=2]
  - paragraph: Filter the activity list to matching audit actions.
  - text: Audit Action
  - textbox "Audit Action": ticket.reopened
  - paragraph: Filter the activity list to matching audit actions.
  - button "Cancel"
  - button "Apply filters"
- text: "<.threadline_preview theme=\"dark\"> <button type=\"button\" class=\"tl-button tl-button--primary\" phx-click={JS.push(\"psb-assign\", value: %{variation_id: :default, show: true})} > Open audit filters </button> <%= if @psb_variation_attrs[0][:show] do %> <.drawer id=\"drawer-story-single-default\" value=\"\" on_cancel={%JS{ops: [[\"push\", %{value: %{show: false, variation_id: :default}, event: \"psb-assign\"}]]}} show > <UI.Display.stack> <h2 id=\"drawer-story-single-default-title\" class=\"tl-detail-header__title\"> Audit filter drawer </h2> <p id=\"drawer-story-single-default-description\" class=\"tl-page__lede\"> Filter the activity list to matching audit actions. </p> <UI.Form.field id=\"drawer-action\" name=\"drawer-action\" label=\"Audit Action\" value=\"ticket.reopened\" help_text=\"Filter the activity list to matching audit actions.\" /> <UI.Display.cluster justify=\"end\"> <button type=\"button\" class=\"tl-button tl-button--secondary\" phx-click={JS.push(\"psb-assign\", value: %{variation_id: :default, show: false})}> Cancel </button> <button type=\"button\" class=\"tl-button tl-button--primary\" phx-click={JS.push(\"psb-assign\", value: %{variation_id: :default, show: false})}> Apply filters </button> </UI.Display.cluster> </UI.Display.stack> </.drawer> <% end %> </.threadline_preview>"
- link "Open the filter drawer with a complete long Audit Action context example.":
  - /url: "#long-content"
- paragraph: The local controls only close this preview; they do not filter host data or establish mounted focus behavior.
- button "Open long audit filters"
- text: "<.threadline_preview theme=\"dark\"> <button type=\"button\" class=\"tl-button tl-button--primary\" phx-click={JS.push(\"psb-assign\", value: %{variation_id: :long_content, show: true})} > Open long audit filters </button> <%= if @psb_variation_attrs[0][:show] do %> <.drawer id=\"drawer-story-single-long-content\" on_cancel={%JS{ops: [[\"push\", %{value: %{show: false, variation_id: :long_content}, event: \"psb-assign\"}]]}} > <UI.Display.stack> <h2 id=\"drawer-story-single-long-content-title\" class=\"tl-detail-header__title\"> Audit filter drawer </h2> <p id=\"drawer-story-single-long-content-description\" class=\"tl-page__lede\"> Filter the activity list to matching audit actions. </p> <UI.Form.field id=\"drawer-action-long\" name=\"drawer-action-long\" label=\"Audit Action\" value=\"ticket.reopened\" help_text=\"Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer.\" /> <UI.Display.cluster justify=\"end\"> <button type=\"button\" class=\"tl-button tl-button--secondary\" phx-click={JS.push(\"psb-assign\", value: %{variation_id: :long_content, show: false})}> Cancel </button> <button type=\"button\" class=\"tl-button tl-button--primary\" phx-click={JS.push(\"psb-assign\", value: %{variation_id: :long_content, show: false})}> Apply filters </button> </UI.Display.cluster> </UI.Display.stack> </.drawer> <% end %> </.threadline_preview>"
```

# Test source

```ts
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
  2342 |         await expect(control).toHaveAttribute("type", variation.formControl.type);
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
> 2361 |         await expect(variationBlock.locator(`#${variation.componentId}-help`)).toHaveText(
       |                                                                                ^ Error: expect(locator).toHaveText(expected) failed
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
  2443 |     if ("errorSummary" in variation) {
  2444 |       await expect(component).toHaveAttribute("aria-labelledby", `${variation.componentId}-title`);
  2445 |       await expect(component).toHaveAttribute("tabindex", "-1");
  2446 |       await expect(variationBlock.locator(`#${variation.componentId}-title`)).toHaveText(
  2447 |         variation.errorSummary.title,
  2448 |       );
  2449 |       const links = component.getByRole("link");
  2450 |       await expect(links).toHaveCount(variation.errorSummary.errors.length);
  2451 |       for (const expected of variation.errorSummary.errors) {
  2452 |         const link = component.getByRole("link", { name: expected.message, exact: true });
  2453 |         await expect(link).toHaveAttribute("href", `#${expected.target}`);
  2454 |         await expect(variationBlock.locator(`#${expected.target}`)).toHaveCount(1);
  2455 |       }
  2456 |     }
  2457 |     if ("groupSemantics" in variation) {
  2458 |       const group = variationBlock.getByRole("group", {
  2459 |         name: variation.groupSemantics.legend,
  2460 |         exact: true,
  2461 |       });
```