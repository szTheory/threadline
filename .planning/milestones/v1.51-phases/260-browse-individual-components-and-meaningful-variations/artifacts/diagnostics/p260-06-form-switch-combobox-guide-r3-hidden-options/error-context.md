# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: operator-storybook.spec.ts >> operator Storybook maintainer lane >> Phase260 focused component Combobox (components/forms/combobox)
- Location: tests/operator-storybook.spec.ts:3943:3

# Error details

```
Error: expect(locator).toHaveCount(expected) failed

Locator:  locator('.psb-variation-anchor-link').first().locator('xpath=ancestor::*[contains(concat(\' \', normalize-space(@class), \' \'), \' psb-variation-block \')][1]').locator('#combobox-story-single-populated-listbox').getByRole('option')
Expected: 2
Received: 0
Timeout:  15000ms

Call log:
  - Expect "toHaveCount" with timeout 15000ms
  - waiting for locator('.psb-variation-anchor-link').first().locator('xpath=ancestor::*[contains(concat(\' \', normalize-space(@class), \' \'), \' psb-variation-block \')][1]').locator('#combobox-story-single-populated-listbox').getByRole('option')
    34 × locator resolved to 0 elements
       - unexpected value "0"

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
        - button "" [active] [ref=e7] [cursor=pointer]:
          - generic [ref=e8]:
            - generic [ref=e9]: 
            - text: 
          - text:    
      - button "" [ref=e11] [cursor=pointer]:
        - generic [ref=e12]: 
      - navigation [ref=e13] [cursor=pointer]:
        - generic [ref=e15]: 
        - generic [ref=e16]: Components
        - generic [ref=e17]: 
        - generic [ref=e18]: Forms
        - generic [ref=e19]: 
        - generic [ref=e20]: Combobox
    - text:                                                                                                  
    - generic [ref=e22]:
      - generic [ref=e23]:
        - generic [ref=e24]:
          - heading "Combobox" [level=2] [ref=e25]
          - generic [ref=e26]:
            - combobox [ref=e28]:
              - option "Stories" [selected]
              - option "Playground"
              - option "Source"
            - text:   
        - paragraph [ref=e30]: Combobox component variations
        - generic [ref=e31]:
          - text: 
          - generic [ref=e32] [cursor=pointer]:
            - generic [ref=e33]: 
            - text: Read less
          - generic [ref=e35]:
            - paragraph [ref=e36]:
              - text: These variations render the production
              - code [ref=e37]: UI.Form.combobox/1
              - text: with an associated native label, text input, and hidden listbox. With LiveView JavaScript unavailable, the input still accepts free text. These static examples do not select an option or read host data.
            - paragraph [ref=e38]:
              - text: "Fixture provenance:"
              - code [ref=e39]: Fixtures.component_assigns("forms").combobox
              - text: ", the existing support-operator/system-actor options,"
              - code [ref=e40]: Fixtures.sample("long_string")
              - text: ", and"
              - code [ref=e41]: Fixtures.sample("non_ascii")
              - text: ". The renderer does not expose a disabled-input state: global attributes are placed on the outer wrapper, so this story does not claim one."
      - generic [ref=e42]:
        - generic [ref=e43]:
          - generic [ref=e44]:
            - link "Actor combobox with the existing support operator value." [ref=e45] [cursor=pointer]:
              - /url: "#populated"
              - text:  Actor combobox with the existing support operator value.
            - text: 
          - paragraph [ref=e47]: The local listbox remains closed; this static story does not choose an option.
          - generic [ref=e52]:
            - text: Actor
            - combobox "Actor" [ref=e54]: support.operator@example.invalid
          - generic [ref=e55]:
            - text: 
            - generic [ref=e56]: "<.threadline_preview theme=\"dark\"> <div class=\"tl-field\"> <label class=\"tl-label\" for=\"combobox-story-single-populated\">Actor</label> <.combobox id=\"combobox-story-single-populated\" name=\"actor\" value=\"support.operator@example.invalid\" options={[{\"Support operator\", \"support.operator@example.invalid\"}, {\"System actor\", \"system:retention\"}]} /> </div> </.threadline_preview>"
        - generic [ref=e57]:
          - generic [ref=e58]:
            - link "Actor combobox ready for new text with no current value." [ref=e59] [cursor=pointer]:
              - /url: "#empty-value"
              - text:  Actor combobox ready for new text with no current value.
            - text: 
          - paragraph [ref=e61]: An empty value is distinct from populated and long-option examples.
          - generic [ref=e66]:
            - text: Actor
            - combobox "Actor" [ref=e68]
          - generic [ref=e69]:
            - text: 
            - generic [ref=e70]: "<.threadline_preview theme=\"dark\"> <div class=\"tl-field\"> <label class=\"tl-label\" for=\"combobox-story-single-empty-value\">Actor</label> <.combobox id=\"combobox-story-single-empty-value\" name=\"actor\" value=\"\" options={[{\"Support operator\", \"support.operator@example.invalid\"}, {\"System actor\", \"system:retention\"}]} /> </div> </.threadline_preview>"
        - generic [ref=e71]:
          - generic [ref=e72]:
            - link "Long audit context and non-ASCII subject options." [ref=e73] [cursor=pointer]:
              - /url: "#long-options"
              - text:  Long audit context and non-ASCII subject options.
            - text: 
          - paragraph [ref=e75]: Uses shared stress samples to check option text without submitting or selecting.
          - generic [ref=e80]:
            - text: Actor
            - combobox "Actor" [ref=e82]
          - generic [ref=e83]:
            - text: 
            - generic [ref=e84]: "<.threadline_preview theme=\"dark\"> <div class=\"tl-field\"> <label class=\"tl-label\" for=\"combobox-story-single-long-options\">Actor</label> <.combobox id=\"combobox-story-single-long-options\" name=\"actor\" value=\"\" options={[{\"Audit: Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer.\", \"audit-long-context\"}, {\"Subject: Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45.\", \"unicode-subject\"}]} /> </div> </.threadline_preview>"
```

# Test source

```ts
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
  1672 |       for (const text of variation.textIncludes) await expect(component).toContainText(text);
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
  1752 |       const options = listbox.getByRole("option");
> 1753 |       await expect(options).toHaveCount(variation.comboboxOptions.options.length);
       |                             ^ Error: expect(locator).toHaveCount(expected) failed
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
  1773 |     if ("groupSemantics" in variation) {
  1774 |       const group = variationBlock.getByRole("group", {
  1775 |         name: variation.groupSemantics.legend,
  1776 |         exact: true,
  1777 |       });
  1778 |       await expect(group).toHaveAttribute("id", variation.componentId);
  1779 |       await expect(group.locator("legend")).toHaveText(variation.groupSemantics.legend);
  1780 |       await expect(
  1781 |         group.getByRole("checkbox", { name: variation.groupSemantics.checkbox, exact: true }),
  1782 |       ).toBeVisible();
  1783 |     }
  1784 |     if ("radioOptions" in variation) {
  1785 |       await expect(component).toHaveAttribute("aria-label", variation.name);
  1786 |       const radios = component.getByRole("radio");
  1787 |       await expect(radios).toHaveCount(variation.radioOptions.length);
  1788 |       for (const option of variation.radioOptions) {
  1789 |         const radio = component.getByRole("radio", { name: option.label, exact: true });
  1790 |         await expect(radio).toHaveAttribute("id", option.id);
  1791 |         await expect(radio).toHaveAttribute("name", variation.radioName);
  1792 |         await expect(radio).toHaveValue(option.value);
  1793 |         if (option.checked) await expect(radio).toBeChecked();
  1794 |         else await expect(radio).not.toBeChecked();
  1795 |         if ("disabled" in option && option.disabled) await expect(radio).toBeDisabled();
  1796 |         else await expect(radio).toBeEnabled();
  1797 |       }
  1798 |     }
  1799 |     if ("modifierClass" in variation) {
  1800 |       expect(await component.getAttribute("class")).toContain(variation.modifierClass);
  1801 |     }
  1802 |     if (["alert", "search", "tablist", "group"].includes(variation.role)) {
  1803 |       await expect(component).toHaveAttribute("role", variation.role);
  1804 |     }
  1805 |     if ("tabSemantics" in variation) {
  1806 |       const tabs = component.getByRole("tab");
  1807 |       await expect(tabs).toHaveCount(variation.tabSemantics.length);
  1808 |       for (const expected of variation.tabSemantics) {
  1809 |         const tab = component.getByRole("tab", { name: expected.label, exact: true });
  1810 |         await expect(tab).toHaveAttribute("id", expected.id);
  1811 |         await expect(tab).toHaveAttribute("aria-controls", expected.controls);
  1812 |         await expect(tab).toHaveAttribute("aria-selected", String(expected.selected));
  1813 |         await expect(tab).toHaveAttribute("tabindex", expected.selected ? "0" : "-1");
  1814 |         await expect(tab).not.toHaveAttribute("phx-click");
  1815 | 
  1816 |         const panel = page.locator(`#${expected.controls}`);
  1817 |         await expect(panel, `${expected.label} has one matching panel`).toHaveCount(1);
  1818 |         await expect(panel).toHaveAttribute("role", "tabpanel");
  1819 |         await expect(panel).toHaveAttribute("aria-labelledby", expected.id);
  1820 |         await expect(panel).toContainText(expected.panelText);
  1821 |         if (expected.selected) await expect(panel).toBeVisible();
  1822 |         else await expect(panel).toBeHidden();
  1823 |       }
  1824 |     }
  1825 |     if ("ariaDisabled" in variation) {
  1826 |       await expect(component).toHaveAttribute("aria-disabled", String(variation.ariaDisabled));
  1827 |     }
  1828 |     if ("fieldValue" in variation && "fieldLabel" in variation) {
  1829 |       await expect(component.getByRole("textbox", { name: variation.fieldLabel, exact: true })).toHaveValue(
  1830 |         variation.fieldValue,
  1831 |       );
  1832 |     }
  1833 |     if ("disabledChildren" in variation) {
  1834 |       for (const child of variation.disabledChildren) {
  1835 |         await expect(component.getByRole(child.role, { name: child.name, exact: true })).toBeDisabled();
  1836 |       }
  1837 |     }
  1838 |     if ("segmentStates" in variation) {
  1839 |       const buttons = component.getByRole("button");
  1840 |       await expect(buttons).toHaveCount(variation.segmentStates.length);
  1841 |       for (const expected of variation.segmentStates) {
  1842 |         const button = component.getByRole("button", { name: expected.label, exact: true });
  1843 |         await expect(button).toHaveAttribute("type", "button");
  1844 |         await expect(button).toHaveAttribute("aria-pressed", String(expected.pressed));
  1845 |         await expect(button).not.toHaveAttribute("phx-click");
  1846 |       }
  1847 |     }
  1848 |     if (variation.role === "img") await expect(component).toHaveAttribute("alt", variation.name);
  1849 |     if ("imageAlt" in variation) await expect(component).toHaveAttribute("alt", variation.imageAlt);
  1850 |     if (variation.elementTag === "IMG") {
  1851 |       await expect.poll(() => component.evaluate((element) => element instanceof HTMLImageElement && element.complete && element.naturalWidth > 0)).toBe(true);
  1852 |     }
  1853 |     if ("maxDimension" in variation) {
```