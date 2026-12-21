# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: operator-storybook.spec.ts >> operator Storybook maintainer lane >> Phase260 focused component Data Table (components/data/data_table)
- Location: tests/operator-storybook.spec.ts:4088:3

# Error details

```
Error: expect(locator).toHaveAttribute(expected) failed

Locator:  locator('.psb-variation-anchor-link').nth(1).locator('xpath=ancestor::*[contains(concat(\' \', normalize-space(@class), \' \'), \' psb-variation-block \')][1]').locator('#data-table-story-single-one').locator('tbody > tr').first()
Expected: "data-table-story-single-one-row-2"
Received: "data-table-story-single-one-row-1"
Timeout:  15000ms

Call log:
  - Expect "toHaveAttribute" with timeout 15000ms
  - waiting for locator('.psb-variation-anchor-link').nth(1).locator('xpath=ancestor::*[contains(concat(\' \', normalize-space(@class), \' \'), \' psb-variation-block \')][1]').locator('#data-table-story-single-one').locator('tbody > tr').first()
    34 × locator resolved to <tr data-status="warning" id="data-table-story-single-one-row-1">…</tr>
       - unexpected value "data-table-story-single-one-row-1"

```

```yaml
- row "Audit Change chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline- Subject ticket:4521 Audit Action ticket.reopened Actor Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45. Severity warning Previous value null Current value open Captured at 2026-06-27T01:12:00Z":
  - cell "Audit Change chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline-"
  - cell "Subject ticket:4521"
  - cell "Audit Action ticket.reopened"
  - cell "Actor Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45."
  - cell "Severity warning"
  - cell "Previous value null"
  - cell "Current value open"
  - cell "Captured at 2026-06-27T01:12:00Z"
```

# Test source

```ts
  1771 |       await expect(component).toHaveText(variation.text);
  1772 |     }
  1773 |     if ("textIncludes" in variation) {
  1774 |       for (const text of variation.textIncludes) await expect(component).toContainText(text);
  1775 |     }
  1776 |     if ("codeText" in variation) await expect(component.locator("code")).toHaveText(variation.codeText);
  1777 |     if ("referenceValue" in variation) {
  1778 |       const reference = component.locator(".tl-secondary-ref");
  1779 |       await expect(reference).toHaveAttribute("title", variation.referenceValue);
  1780 |       await expect(reference).toHaveAttribute("data-tl-copy", variation.referenceValue);
  1781 |     }
  1782 |     if ("copyLabel" in variation) {
  1783 |       await expect(component.getByRole("button", { name: variation.copyLabel, exact: true })).toBeVisible();
  1784 |     }
  1785 |     if ("fullValue" in variation) {
  1786 |       const variationBlock = page.locator(".psb-variation-block").filter({ has: component }).first();
  1787 |       await expect(variationBlock.locator(".tl-full-value summary")).toHaveText(
  1788 |         "Show full long audit change reference",
  1789 |       );
  1790 |       await expect(variationBlock.locator(".tl-full-value code")).toHaveText(variation.fullValue);
  1791 |     }
  1792 |     if ("elementTag" in variation) {
  1793 |       expect(await component.evaluate((element) => element.tagName.toLowerCase())).toBe(variation.elementTag.toLowerCase());
  1794 |     }
  1795 |     if ("labelTarget" in variation) {
  1796 |       await expect(component).toHaveAttribute("for", variation.labelTarget);
  1797 |       const target = variationBlock.locator(`#${variation.labelTarget}`);
  1798 |       await expect(target).toHaveCount(1);
  1799 |       await expect(target).toHaveAttribute("type", "text");
  1800 |     }
  1801 |     if ("describedControl" in variation) {
  1802 |       await expect(component).toHaveAttribute("id", variation.componentId);
  1803 |       const control = variationBlock.locator(`#${variation.describedControl}`);
  1804 |       await expect(control).toHaveCount(1);
  1805 |       await expect(control).toHaveAttribute("aria-describedby", variation.componentId);
  1806 |     }
  1807 |     if ("formControl" in variation) {
  1808 |       const control = variationBlock.getByRole(variation.formControl.role, {
  1809 |         name: variation.formControl.label,
  1810 |         exact: true,
  1811 |       });
  1812 |       if ("type" in variation.formControl) {
  1813 |         await expect(control).toHaveAttribute("type", variation.formControl.type);
  1814 |       }
  1815 |       await expect(control).toHaveValue(variation.formControl.value);
  1816 |       if ("checked" in variation.formControl) {
  1817 |         if (variation.formControl.checked) await expect(control).toBeChecked();
  1818 |         else await expect(control).not.toBeChecked();
  1819 |       }
  1820 |       if ("disabled" in variation.formControl) {
  1821 |         if (variation.formControl.disabled) await expect(control).toBeDisabled();
  1822 |         else await expect(control).toBeEnabled();
  1823 |       }
  1824 |       if ("describedBy" in variation.formControl) {
  1825 |         if (variation.formControl.describedBy === null) {
  1826 |           await expect(control).not.toHaveAttribute("aria-describedby");
  1827 |         } else {
  1828 |           await expect(control).toHaveAttribute("aria-describedby", variation.formControl.describedBy);
  1829 |         }
  1830 |       }
  1831 |       if ("helpText" in variation.formControl) {
  1832 |         await expect(variationBlock.locator(`#${variation.componentId}-help`)).toHaveText(
  1833 |           variation.formControl.helpText,
  1834 |         );
  1835 |       }
  1836 |       if ("errorText" in variation.formControl) {
  1837 |         await expect(variationBlock.locator(`#${variation.componentId}-error`)).toHaveText(
  1838 |           variation.formControl.errorText,
  1839 |         );
  1840 |       }
  1841 |     }
  1842 |     if ("ariaChecked" in variation) {
  1843 |       await expect(component).toHaveAttribute("aria-checked", String(variation.ariaChecked));
  1844 |     }
  1845 |     if ("comboboxOptions" in variation) {
  1846 |       await expect(component).toHaveAttribute("aria-expanded", "false");
  1847 |       await expect(component).toHaveAttribute("aria-haspopup", "listbox");
  1848 |       await expect(component).toHaveAttribute("aria-controls", variation.comboboxOptions.listboxId);
  1849 |       await expect(component).toHaveAttribute("aria-autocomplete", "list");
  1850 |       const listbox = variationBlock.locator(`#${variation.comboboxOptions.listboxId}`);
  1851 |       await expect(listbox).toHaveAttribute("role", "listbox");
  1852 |       await expect(listbox).toHaveAttribute("aria-label", variation.comboboxOptions.name);
  1853 |       await expect(listbox).toBeHidden();
  1854 |       const options = listbox.locator('[role="option"]');
  1855 |       await expect(options).toHaveCount(variation.comboboxOptions.options.length);
  1856 |       for (const [index, option] of variation.comboboxOptions.options.entries()) {
  1857 |         await expect(options.nth(index)).toHaveText(option.label);
  1858 |         await expect(options.nth(index)).toHaveAttribute("data-value", option.value);
  1859 |       }
  1860 |     }
  1861 |     if ("dataTable" in variation) {
  1862 |       await expect(component).toHaveAttribute("aria-label", variation.name);
  1863 |       await expect(component.locator("tbody")).toHaveAttribute("id", `${variation.componentId}-body`);
  1864 |       const headers = component.locator("thead th");
  1865 |       await expect(headers).toHaveText(variation.dataTable.headers);
  1866 |       const rows = component.locator("tbody > tr");
  1867 |       await expect(rows).toHaveCount(variation.dataTable.rows.length);
  1868 | 
  1869 |       for (const [rowIndex, expectedRow] of variation.dataTable.rows.entries()) {
  1870 |         const row = rows.nth(rowIndex);
> 1871 |         await expect(row).toHaveAttribute("id", `${variation.componentId}-${expectedRow.key}`);
       |                           ^ Error: expect(locator).toHaveAttribute(expected) failed
  1872 |         await expect(row).toHaveAttribute("data-status", expectedRow.status);
  1873 |         const cells = row.locator("td");
  1874 |         await expect(cells).toHaveCount(variation.dataTable.headers.length);
  1875 | 
  1876 |         for (const [cellIndex, expectedText] of expectedRow.cells.entries()) {
  1877 |           const cell = cells.nth(cellIndex);
  1878 |           await expect(cell).toHaveAttribute("data-label", variation.dataTable.headers[cellIndex]);
  1879 |           await expect(cell).toHaveText(expectedText);
  1880 |         }
  1881 |       }
  1882 |     }
  1883 |     if ("dataPanel" in variation) {
  1884 |       await expect(component).toHaveAttribute("data-state", variation.dataPanel.state);
  1885 |       const panel = component.locator(
  1886 |         "xpath=ancestor::section[contains(concat(' ', normalize-space(@class), ' '), ' tl-data-panel ')][1]",
  1887 |       );
  1888 |       await expect(panel).toHaveCount(1);
  1889 |       const dataContent = panel.locator(".tl-kv");
  1890 |       const pager = panel.locator(".tl-data-panel__pager .tl-pager");
  1891 |       if (variation.dataPanel.hasData) await expect(dataContent).toBeVisible();
  1892 |       else await expect(dataContent).toHaveCount(0);
  1893 |       if (variation.dataPanel.hasPager) await expect(pager).toBeVisible();
  1894 |       else await expect(pager).toHaveCount(0);
  1895 |       if ("busy" in variation.dataPanel) {
  1896 |         await expect(component.getByRole("status")).toHaveAttribute("aria-busy", "true");
  1897 |       }
  1898 |       if (variation.dataPanel.state === "empty") await expect(component.getByRole("status")).toBeVisible();
  1899 |       if ("alert" in variation.dataPanel) await expect(component.getByRole("alert")).toBeVisible();
  1900 |       if ("stale" in variation.dataPanel) {
  1901 |         await expect(panel.locator('.tl-alert--warning[role="status"]')).toHaveText(variation.dataPanel.stale);
  1902 |       }
  1903 |     }
  1904 |     if ("errorSummary" in variation) {
  1905 |       await expect(component).toHaveAttribute("aria-labelledby", `${variation.componentId}-title`);
  1906 |       await expect(component).toHaveAttribute("tabindex", "-1");
  1907 |       await expect(variationBlock.locator(`#${variation.componentId}-title`)).toHaveText(
  1908 |         variation.errorSummary.title,
  1909 |       );
  1910 |       const links = component.getByRole("link");
  1911 |       await expect(links).toHaveCount(variation.errorSummary.errors.length);
  1912 |       for (const expected of variation.errorSummary.errors) {
  1913 |         const link = component.getByRole("link", { name: expected.message, exact: true });
  1914 |         await expect(link).toHaveAttribute("href", `#${expected.target}`);
  1915 |         await expect(variationBlock.locator(`#${expected.target}`)).toHaveCount(1);
  1916 |       }
  1917 |     }
  1918 |     if ("groupSemantics" in variation) {
  1919 |       const group = variationBlock.getByRole("group", {
  1920 |         name: variation.groupSemantics.legend,
  1921 |         exact: true,
  1922 |       });
  1923 |       await expect(group).toHaveAttribute("id", variation.componentId);
  1924 |       await expect(group.locator("legend")).toHaveText(variation.groupSemantics.legend);
  1925 |       await expect(
  1926 |         group.getByRole("checkbox", { name: variation.groupSemantics.checkbox, exact: true }),
  1927 |       ).toBeVisible();
  1928 |     }
  1929 |     if ("radioOptions" in variation) {
  1930 |       await expect(component).toHaveAttribute("aria-label", variation.name);
  1931 |       const radios = component.getByRole("radio");
  1932 |       await expect(radios).toHaveCount(variation.radioOptions.length);
  1933 |       for (const option of variation.radioOptions) {
  1934 |         const radio = component.getByRole("radio", { name: option.label, exact: true });
  1935 |         await expect(radio).toHaveAttribute("id", option.id);
  1936 |         await expect(radio).toHaveAttribute("name", variation.radioName);
  1937 |         await expect(radio).toHaveValue(option.value);
  1938 |         if (option.checked) await expect(radio).toBeChecked();
  1939 |         else await expect(radio).not.toBeChecked();
  1940 |         if ("disabled" in option && option.disabled) await expect(radio).toBeDisabled();
  1941 |         else await expect(radio).toBeEnabled();
  1942 |       }
  1943 |     }
  1944 |     if ("modifierClass" in variation) {
  1945 |       expect(await component.getAttribute("class")).toContain(variation.modifierClass);
  1946 |     }
  1947 |     if (["alert", "search", "tablist", "group"].includes(variation.role)) {
  1948 |       await expect(component).toHaveAttribute("role", variation.role);
  1949 |     }
  1950 |     if ("tabSemantics" in variation) {
  1951 |       const tabs = component.getByRole("tab");
  1952 |       await expect(tabs).toHaveCount(variation.tabSemantics.length);
  1953 |       for (const expected of variation.tabSemantics) {
  1954 |         const tab = component.getByRole("tab", { name: expected.label, exact: true });
  1955 |         await expect(tab).toHaveAttribute("id", expected.id);
  1956 |         await expect(tab).toHaveAttribute("aria-controls", expected.controls);
  1957 |         await expect(tab).toHaveAttribute("aria-selected", String(expected.selected));
  1958 |         await expect(tab).toHaveAttribute("tabindex", expected.selected ? "0" : "-1");
  1959 |         await expect(tab).not.toHaveAttribute("phx-click");
  1960 | 
  1961 |         const panel = page.locator(`#${expected.controls}`);
  1962 |         await expect(panel, `${expected.label} has one matching panel`).toHaveCount(1);
  1963 |         await expect(panel).toHaveAttribute("role", "tabpanel");
  1964 |         await expect(panel).toHaveAttribute("aria-labelledby", expected.id);
  1965 |         await expect(panel).toContainText(expected.panelText);
  1966 |         if (expected.selected) await expect(panel).toBeVisible();
  1967 |         else await expect(panel).toBeHidden();
  1968 |       }
  1969 |     }
  1970 |     if ("ariaDisabled" in variation) {
  1971 |       await expect(component).toHaveAttribute("aria-disabled", String(variation.ariaDisabled));
```