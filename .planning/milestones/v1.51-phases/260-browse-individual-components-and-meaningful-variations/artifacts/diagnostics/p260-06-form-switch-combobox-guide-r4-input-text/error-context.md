# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: operator-storybook.spec.ts >> operator Storybook maintainer lane >> Phase260 focused component Combobox (components/forms/combobox)
- Location: tests/operator-storybook.spec.ts:3943:3

# Error details

```
Error: expect(locator).toContainText(expected) failed

Locator: locator('.psb-variation-anchor-link').nth(2).locator('xpath=ancestor::*[contains(concat(\' \', normalize-space(@class), \' \'), \' psb-variation-block \')][1]').locator('#combobox-story-single-long-options')
Expected substring: "Audit: Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer."
Received string:    ""
Timeout: 15000ms

Call log:
  - Expect "toContainText" with timeout 15000ms
  - waiting for locator('.psb-variation-anchor-link').nth(2).locator('xpath=ancestor::*[contains(concat(\' \', normalize-space(@class), \' \'), \' psb-variation-block \')][1]').locator('#combobox-story-single-long-options')
    34 × locator resolved to <input value="" type="text" name="actor" role="combobox" autocomplete="off" class="tl-control" aria-expanded="false" aria-haspopup="listbox" aria-autocomplete="list" id="combobox-story-single-long-options" aria-controls="combobox-story-single-long-options-listbox" phx-click-away="[["hide",{"to":"#combobox-story-single-long-options-listbox"}],["set_attr",{"to":"#combobox-story-single-long-options","attr":["aria-expanded","false"]}]]" phx-click="[["toggle",{"to":"#combobox-story-single-long-options-lis…/>
       - unexpected value ""

```

```yaml
- combobox "Actor"
```

# Test source

```ts
  1572 |   const purpose = page.getByText(story.purpose, { exact: true });
  1573 |   const docBody = page.locator("#psb-doc-next .psb-doc").first();
  1574 |   const anchors = page.locator(".psb-variation-anchor-link");
  1575 |   const outsideThreadlineTheme = (locator: Locator) =>
  1576 |     locator.evaluate((element) => element.closest(".threadline-ui") === null);
  1577 | 
  1578 |   await expect(purpose).toBeVisible();
  1579 |   await expect(docBody).toContainText(story.fixture);
  1580 |   await expect(docBody).toContainText(story.limitation);
  1581 |   await expect(anchors).toHaveCount(story.variations.length);
  1582 |   expect(await outsideThreadlineTheme(purpose), "component purpose stays in PhoenixStorybook documentation").toBe(true);
  1583 |   expect(await outsideThreadlineTheme(docBody), "component provenance and limits stay outside .threadline-ui").toBe(true);
  1584 | 
  1585 |   const variationAnchors = [];
  1586 |   for (const [index, variation] of story.variations.entries()) {
  1587 |     const anchor = anchors.nth(index);
  1588 |     const description = (await anchor.innerText()).trim();
  1589 |     const href = await anchor.getAttribute("href");
  1590 |     expect(description, `variation ${variation.id} has a native description`).not.toBe("");
  1591 |     expect(href, `variation ${variation.id} has a native deep link`).toMatch(/^#/);
  1592 |     const targetId = decodeURIComponent(new URL(href ?? "", page.url()).hash.slice(1));
  1593 |     const matchingTargets = await page.locator("[id]").evaluateAll(
  1594 |       (elements, id) => elements.filter((element) => element.id === id).length,
  1595 |       targetId,
  1596 |     );
  1597 |     expect(matchingTargets, `variation ${variation.id} anchor resolves to a rendered target`).toBe(1);
  1598 | 
  1599 |     const block = anchor.locator(
  1600 |       "xpath=ancestor::*[contains(concat(' ', normalize-space(@class), ' '), ' psb-variation-block ')][1]",
  1601 |     );
  1602 |     await expect(block, `variation ${variation.id} is a separate native block`).toHaveCount(1);
  1603 |     const note = block.locator(".psb-doc");
  1604 |     await expect(note, `variation ${variation.id} has a native note`).toBeVisible();
  1605 |     expect((await note.innerText()).trim()).not.toBe("");
  1606 |     expect(await outsideThreadlineTheme(anchor), `variation ${variation.id} description stays in Storybook chrome`).toBe(true);
  1607 |     expect(await outsideThreadlineTheme(note), `variation ${variation.id} note stays outside .threadline-ui`).toBe(true);
  1608 |     variationAnchors.push({ id: variation.id, description, href, targetId, note: (await note.innerText()).trim() });
  1609 |   }
  1610 | 
  1611 |   return {
  1612 |     purpose: await purpose.innerText(),
  1613 |     fixtureProvenance: story.fixture,
  1614 |     operationalLimit: story.limitation,
  1615 |     nativeDocumentationOutsideProductPreview: true,
  1616 |     variations: variationAnchors,
  1617 |   };
  1618 | }
  1619 | 
  1620 | async function inspectPhase260Viewport(page: Page, story: (typeof phase260FocusedStories)[number], width: number) {
  1621 |   await page.setViewportSize({ width, height: 900 });
  1622 | 
  1623 |   const componentProofs = [];
  1624 |   for (const [variationIndex, variation] of story.variations.entries()) {
  1625 |     const anchor = page.locator(".psb-variation-anchor-link").nth(variationIndex);
  1626 |     const variationBlock = anchor.locator(
  1627 |       "xpath=ancestor::*[contains(concat(' ', normalize-space(@class), ' '), ' psb-variation-block ')][1]",
  1628 |     );
  1629 | 
  1630 |     if ("absent" in variation && variation.absent) {
  1631 |       await expect(variationBlock.locator(".threadline-ui")).toHaveCount(1);
  1632 |       await expect(variationBlock.locator(".tl-pager"), `${variation.id} keeps the production zero-count omission`).toHaveCount(0);
  1633 |       componentProofs.push({
  1634 |         variationId: variation.id,
  1635 |         componentId: null,
  1636 |         role: null,
  1637 |         accessibleName: null,
  1638 |         renderedText: "",
  1639 |         state: variation.state,
  1640 |         fixture: variation.fixture,
  1641 |         disabled: false,
  1642 |         href: null,
  1643 |         elementTag: null,
  1644 |         modifierClass: null,
  1645 |       });
  1646 |       continue;
  1647 |     }
  1648 | 
  1649 |     const component = variationBlock.locator(`#${variation.componentId}`);
  1650 |     let semantic = component;
  1651 |     if (
  1652 |       variation.role === "button" ||
  1653 |       variation.role === "link" ||
  1654 |       (variation.role === "img" && variation.name !== "")
  1655 |     ) {
  1656 |       semantic = page.getByRole(variation.role, { name: variation.name, exact: true });
  1657 |     }
  1658 |     await expect(component, `${variation.id} has one component instance`).toHaveCount(1);
  1659 |     await expect(semantic, `${variation.id} keeps its accessible name`).toHaveCount(1);
  1660 |     await expect(semantic).toBeVisible();
  1661 |     await expect(component).toHaveAttribute("id", variation.componentId);
  1662 |     if ("textParts" in variation) {
  1663 |       const children = component.locator(":scope > *");
  1664 |       await expect(children).toHaveCount(variation.textParts.length);
  1665 |       for (const [index, text] of variation.textParts.entries()) {
  1666 |         await expect(children.nth(index)).toHaveText(text);
  1667 |       }
  1668 |     } else if ("text" in variation) {
  1669 |       await expect(component).toHaveText(variation.text);
  1670 |     }
  1671 |     if ("textIncludes" in variation) {
> 1672 |       for (const text of variation.textIncludes) await expect(component).toContainText(text);
       |                                                                          ^ Error: expect(locator).toContainText(expected) failed
  1673 |     }
  1674 |     if ("codeText" in variation) await expect(component.locator("code")).toHaveText(variation.codeText);
  1675 |     if ("referenceValue" in variation) {
  1676 |       const reference = component.locator(".tl-secondary-ref");
  1677 |       await expect(reference).toHaveAttribute("title", variation.referenceValue);
  1678 |       await expect(reference).toHaveAttribute("data-tl-copy", variation.referenceValue);
  1679 |     }
  1680 |     if ("copyLabel" in variation) {
  1681 |       await expect(component.getByRole("button", { name: variation.copyLabel, exact: true })).toBeVisible();
  1682 |     }
  1683 |     if ("fullValue" in variation) {
  1684 |       const variationBlock = page.locator(".psb-variation-block").filter({ has: component }).first();
  1685 |       await expect(variationBlock.locator(".tl-full-value summary")).toHaveText(
  1686 |         "Show full long audit change reference",
  1687 |       );
  1688 |       await expect(variationBlock.locator(".tl-full-value code")).toHaveText(variation.fullValue);
  1689 |     }
  1690 |     if ("elementTag" in variation) {
  1691 |       expect(await component.evaluate((element) => element.tagName.toLowerCase())).toBe(variation.elementTag.toLowerCase());
  1692 |     }
  1693 |     if ("labelTarget" in variation) {
  1694 |       await expect(component).toHaveAttribute("for", variation.labelTarget);
  1695 |       const target = variationBlock.locator(`#${variation.labelTarget}`);
  1696 |       await expect(target).toHaveCount(1);
  1697 |       await expect(target).toHaveAttribute("type", "text");
  1698 |     }
  1699 |     if ("describedControl" in variation) {
  1700 |       await expect(component).toHaveAttribute("id", variation.componentId);
  1701 |       const control = variationBlock.locator(`#${variation.describedControl}`);
  1702 |       await expect(control).toHaveCount(1);
  1703 |       await expect(control).toHaveAttribute("aria-describedby", variation.componentId);
  1704 |     }
  1705 |     if ("formControl" in variation) {
  1706 |       const control = variationBlock.getByRole(variation.formControl.role, {
  1707 |         name: variation.formControl.label,
  1708 |         exact: true,
  1709 |       });
  1710 |       if ("type" in variation.formControl) {
  1711 |         await expect(control).toHaveAttribute("type", variation.formControl.type);
  1712 |       }
  1713 |       await expect(control).toHaveValue(variation.formControl.value);
  1714 |       if ("checked" in variation.formControl) {
  1715 |         if (variation.formControl.checked) await expect(control).toBeChecked();
  1716 |         else await expect(control).not.toBeChecked();
  1717 |       }
  1718 |       if ("disabled" in variation.formControl) {
  1719 |         if (variation.formControl.disabled) await expect(control).toBeDisabled();
  1720 |         else await expect(control).toBeEnabled();
  1721 |       }
  1722 |       if ("describedBy" in variation.formControl) {
  1723 |         if (variation.formControl.describedBy === null) {
  1724 |           await expect(control).not.toHaveAttribute("aria-describedby");
  1725 |         } else {
  1726 |           await expect(control).toHaveAttribute("aria-describedby", variation.formControl.describedBy);
  1727 |         }
  1728 |       }
  1729 |       if ("helpText" in variation.formControl) {
  1730 |         await expect(variationBlock.locator(`#${variation.componentId}-help`)).toHaveText(
  1731 |           variation.formControl.helpText,
  1732 |         );
  1733 |       }
  1734 |       if ("errorText" in variation.formControl) {
  1735 |         await expect(variationBlock.locator(`#${variation.componentId}-error`)).toHaveText(
  1736 |           variation.formControl.errorText,
  1737 |         );
  1738 |       }
  1739 |     }
  1740 |     if ("ariaChecked" in variation) {
  1741 |       await expect(component).toHaveAttribute("aria-checked", String(variation.ariaChecked));
  1742 |     }
  1743 |     if ("comboboxOptions" in variation) {
  1744 |       await expect(component).toHaveAttribute("aria-expanded", "false");
  1745 |       await expect(component).toHaveAttribute("aria-haspopup", "listbox");
  1746 |       await expect(component).toHaveAttribute("aria-controls", variation.comboboxOptions.listboxId);
  1747 |       await expect(component).toHaveAttribute("aria-autocomplete", "list");
  1748 |       const listbox = variationBlock.locator(`#${variation.comboboxOptions.listboxId}`);
  1749 |       await expect(listbox).toHaveAttribute("role", "listbox");
  1750 |       await expect(listbox).toHaveAttribute("aria-label", variation.comboboxOptions.name);
  1751 |       await expect(listbox).toBeHidden();
  1752 |       const options = listbox.locator('[role="option"]');
  1753 |       await expect(options).toHaveCount(variation.comboboxOptions.options.length);
  1754 |       for (const [index, option] of variation.comboboxOptions.options.entries()) {
  1755 |         await expect(options.nth(index)).toHaveText(option.label);
  1756 |         await expect(options.nth(index)).toHaveAttribute("data-value", option.value);
  1757 |       }
  1758 |     }
  1759 |     if ("errorSummary" in variation) {
  1760 |       await expect(component).toHaveAttribute("aria-labelledby", `${variation.componentId}-title`);
  1761 |       await expect(component).toHaveAttribute("tabindex", "-1");
  1762 |       await expect(variationBlock.locator(`#${variation.componentId}-title`)).toHaveText(
  1763 |         variation.errorSummary.title,
  1764 |       );
  1765 |       const links = component.getByRole("link");
  1766 |       await expect(links).toHaveCount(variation.errorSummary.errors.length);
  1767 |       for (const expected of variation.errorSummary.errors) {
  1768 |         const link = component.getByRole("link", { name: expected.message, exact: true });
  1769 |         await expect(link).toHaveAttribute("href", `#${expected.target}`);
  1770 |         await expect(variationBlock.locator(`#${expected.target}`)).toHaveCount(1);
  1771 |       }
  1772 |     }
```