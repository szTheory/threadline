# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: operator-storybook.spec.ts >> operator Storybook maintainer lane >> Phase260 focused component Data Panel (components/data/data_panel)
- Location: tests/operator-storybook.spec.ts:4085:3

# Error details

```
Error: expect(locator).toHaveText(expected) failed

Locator: locator('.psb-variation-anchor-link').nth(4).locator('xpath=ancestor::*[contains(concat(\' \', normalize-space(@class), \' \'), \' psb-variation-block \')][1]').locator('#data-panel-story-single-stale-region-ok').locator('xpath=ancestor::section[contains(concat(\' \', normalize-space(@class), \' \'), \' tl-data-panel \')][1]').getByRole('status')
Expected: "Could not refresh - showing last known audit data from 2026-06-27 01:12:00Z. Retry."
Error: strict mode violation: locator('.psb-variation-anchor-link').nth(4).locator('xpath=ancestor::*[contains(concat(\' \', normalize-space(@class), \' \'), \' psb-variation-block \')][1]').locator('#data-panel-story-single-stale-region-ok').locator('xpath=ancestor::section[contains(concat(\' \', normalize-space(@class), \' \'), \' tl-data-panel \')][1]').getByRole('status') resolved to 2 elements:
    1) <div role="status" class="tl-alert tl-alert--warning " data-phx-id="m227-phx-GOkhNKgRlboHTEuC">…</div> aka getByText('Could not refresh - showing')
    2) <span role="status" aria-live="polite" class="tl-pager__range">↵    ↵      Showing 50 of 10,000+ matching change…</span> aka locator('#stale-component').getByText('Showing 50 of 10,000+')

Call log:
  - Expect "toHaveText" with timeout 15000ms
  - waiting for locator('.psb-variation-anchor-link').nth(4).locator('xpath=ancestor::*[contains(concat(\' \', normalize-space(@class), \' \'), \' psb-variation-block \')][1]').locator('#data-panel-story-single-stale-region-ok').locator('xpath=ancestor::section[contains(concat(\' \', normalize-space(@class), \' \'), \' tl-data-panel \')][1]').getByRole('status')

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
        - generic [ref=e18]: Data
        - generic [ref=e19]: 
        - generic [ref=e20]: Data Panel
    - text:                                                                                                       
    - generic [ref=e22]:
      - generic [ref=e23]:
        - generic [ref=e24]:
          - heading "Data Panel" [level=2] [ref=e25]
          - generic [ref=e26]:
            - combobox [ref=e28]:
              - option "Stories" [selected]
              - option "Playground"
              - option "Source"
            - text:   
        - paragraph [ref=e30]: Data Panel component variations
        - generic [ref=e31]:
          - text: 
          - generic [ref=e32] [cursor=pointer]:
            - generic [ref=e33]: 
            - text: Read less
          - generic [ref=e35]:
            - paragraph [ref=e36]:
              - text: These variations render the production
              - code [ref=e37]: UI.Data.data_panel/1
              - text: in populated, loading, empty, error, and stale states. The populated data slot and pager render only when the state supports them; loading retains its status and busy semantics.
            - paragraph [ref=e38]:
              - text: "Fixture provenance:"
              - code [ref=e39]: Fixtures.sample("pagination_boundary")
              - text: and
              - code [ref=e40]: Fixtures.sample("stale")
              - text: . Each preview uses fixed data and does not issue a database read, refresh a source, or establish mounted authorization.
      - generic [ref=e41]:
        - generic [ref=e42]:
          - generic [ref=e43]:
            - link "Populated data region with its data content and matching pager." [ref=e44] [cursor=pointer]:
              - /url: "#populated"
              - text:  Populated data region with its data content and matching pager.
            - text: 
          - paragraph [ref=e46]: The data and page range are fixed examples, not a mounted query result.
          - generic [ref=e51]:
            - generic [ref=e53]:
              - generic [ref=e54]:
                - term [ref=e55]: Audit Action
                - definition [ref=e56]: ticket.reopened
              - generic [ref=e57]:
                - term [ref=e58]: Actor
                - definition [ref=e59]: support.operator@example.invalid
            - navigation "Data panel pagination" [ref=e61]:
              - button "Newer" [disabled] [ref=e62]
              - status [ref=e63]: Showing 50 of 10,000+ matching changes
              - button "Older" [ref=e64] [cursor=pointer]
          - generic [ref=e65]:
            - text: 
            - generic [ref=e66]: "<.threadline_preview theme=\"dark\"> <.data_panel id=\"data-panel-story-single-populated\" state={:ok}> <:data> <Threadline.OperatorSurface.UI.Display.kv> <:item key=\"Audit Action\">ticket.reopened</:item> <:item key=\"Actor\">support.operator@example.invalid</:item> </Threadline.OperatorSurface.UI.Display.kv> </:data> <:pager> <Threadline.OperatorSurface.UI.Page.pager shown={50} match_count={10001} has_older={true} has_newer={false} label=\"Data panel pagination\" /> </:pager> </.data_panel> </.threadline_preview>"
        - generic [ref=e67]:
          - generic [ref=e68]:
            - link "Loading region retains the production status and busy indicators." [ref=e69] [cursor=pointer]:
              - /url: "#loading"
              - text:  Loading region retains the production status and busy indicators.
            - text: 
          - paragraph [ref=e71]: The data slot is supplied to prove the loading state hides it.
          - status [ref=e78]:
            - img [ref=e79]
            - paragraph [ref=e82]: Loading audit changes…
          - generic [ref=e83]:
            - text: 
            - generic [ref=e84]: "<.threadline_preview theme=\"dark\"> <.data_panel id=\"data-panel-story-single-loading\" state={:loading}> <:data> <Threadline.OperatorSurface.UI.Display.kv> <:item key=\"Audit Action\">ticket.reopened</:item> <:item key=\"Actor\">support.operator@example.invalid</:item> </Threadline.OperatorSurface.UI.Display.kv> </:data> </.data_panel> </.threadline_preview>"
        - generic [ref=e85]:
          - generic [ref=e86]:
            - link "First-run empty region before any Audit Changes are captured." [ref=e87] [cursor=pointer]:
              - /url: "#empty"
              - text:  First-run empty region before any Audit Changes are captured.
            - text: 
          - paragraph [ref=e89]: The data slot is supplied to prove the empty state hides it.
          - status [ref=e96]:
            - heading "No audit changes yet" [level=3] [ref=e97]
            - generic [ref=e98]: Audit changes appear after captured database transactions.
          - generic [ref=e99]:
            - text: 
            - generic [ref=e100]: "<.threadline_preview theme=\"dark\"> <.data_panel id=\"data-panel-story-single-empty\" state={:empty}> <:data> <Threadline.OperatorSurface.UI.Display.kv> <:item key=\"Audit Action\">ticket.reopened</:item> <:item key=\"Actor\">support.operator@example.invalid</:item> </Threadline.OperatorSurface.UI.Display.kv> </:data> </.data_panel> </.threadline_preview>"
        - generic [ref=e101]:
          - generic [ref=e102]:
            - link "Failed data load retains the production alert state." [ref=e103] [cursor=pointer]:
              - /url: "#error"
              - text:  Failed data load retains the production alert state.
            - text: 
          - paragraph [ref=e105]: The data slot is supplied to prove the error state hides it.
          - alert [ref=e112]:
            - img [ref=e113]
            - heading "Could not load audit data" [level=3] [ref=e115]
            - generic [ref=e116]: Retry, then check logs.
          - generic [ref=e117]:
            - text: 
            - generic [ref=e118]: "<.threadline_preview theme=\"dark\"> <.data_panel id=\"data-panel-story-single-error\" state={:error}> <:data> <Threadline.OperatorSurface.UI.Display.kv> <:item key=\"Audit Action\">ticket.reopened</:item> <:item key=\"Actor\">support.operator@example.invalid</:item> </Threadline.OperatorSurface.UI.Display.kv> </:data> </.data_panel> </.threadline_preview>"
        - generic [ref=e119]:
          - generic [ref=e120]:
            - link "Last-known data remains visible with its stale timestamp and pager." [ref=e121] [cursor=pointer]:
              - /url: "#stale"
              - text:  Last-known data remains visible with its stale timestamp and pager.
            - text: 
          - paragraph [ref=e123]: The exact timestamp comes from the stale fixture; no refresh is attempted.
          - generic [ref=e128]:
            - status [ref=e129]:
              - img [ref=e130]
              - text: Could not refresh - showing last known audit data from 2026-06-27 01:12:00Z. Retry.
            - generic [ref=e136]:
              - generic [ref=e137]:
                - term [ref=e138]: Audit Action
                - definition [ref=e139]: ticket.reopened
              - generic [ref=e140]:
                - term [ref=e141]: Actor
                - definition [ref=e142]: support.operator@example.invalid
            - navigation "Data panel pagination" [ref=e144]:
              - button "Newer" [disabled] [ref=e145]
              - status [ref=e146]: Showing 50 of 10,000+ matching changes
              - button "Older" [ref=e147] [cursor=pointer]
          - generic [ref=e148]:
            - text: 
            - generic [ref=e149]: "<.threadline_preview theme=\"dark\"> <.data_panel id=\"data-panel-story-single-stale\" state={:ok} as_of=\"2026-06-27 01:12:00Z\"> <:data> <Threadline.OperatorSurface.UI.Display.kv> <:item key=\"Audit Action\">ticket.reopened</:item> <:item key=\"Actor\">support.operator@example.invalid</:item> </Threadline.OperatorSurface.UI.Display.kv> </:data> <:pager> <Threadline.OperatorSurface.UI.Page.pager shown={50} match_count={10001} has_older={true} has_newer={false} label=\"Data panel pagination\" /> </:pager> </.data_panel> </.threadline_preview>"
```

# Test source

```ts
  1798 |     if ("describedControl" in variation) {
  1799 |       await expect(component).toHaveAttribute("id", variation.componentId);
  1800 |       const control = variationBlock.locator(`#${variation.describedControl}`);
  1801 |       await expect(control).toHaveCount(1);
  1802 |       await expect(control).toHaveAttribute("aria-describedby", variation.componentId);
  1803 |     }
  1804 |     if ("formControl" in variation) {
  1805 |       const control = variationBlock.getByRole(variation.formControl.role, {
  1806 |         name: variation.formControl.label,
  1807 |         exact: true,
  1808 |       });
  1809 |       if ("type" in variation.formControl) {
  1810 |         await expect(control).toHaveAttribute("type", variation.formControl.type);
  1811 |       }
  1812 |       await expect(control).toHaveValue(variation.formControl.value);
  1813 |       if ("checked" in variation.formControl) {
  1814 |         if (variation.formControl.checked) await expect(control).toBeChecked();
  1815 |         else await expect(control).not.toBeChecked();
  1816 |       }
  1817 |       if ("disabled" in variation.formControl) {
  1818 |         if (variation.formControl.disabled) await expect(control).toBeDisabled();
  1819 |         else await expect(control).toBeEnabled();
  1820 |       }
  1821 |       if ("describedBy" in variation.formControl) {
  1822 |         if (variation.formControl.describedBy === null) {
  1823 |           await expect(control).not.toHaveAttribute("aria-describedby");
  1824 |         } else {
  1825 |           await expect(control).toHaveAttribute("aria-describedby", variation.formControl.describedBy);
  1826 |         }
  1827 |       }
  1828 |       if ("helpText" in variation.formControl) {
  1829 |         await expect(variationBlock.locator(`#${variation.componentId}-help`)).toHaveText(
  1830 |           variation.formControl.helpText,
  1831 |         );
  1832 |       }
  1833 |       if ("errorText" in variation.formControl) {
  1834 |         await expect(variationBlock.locator(`#${variation.componentId}-error`)).toHaveText(
  1835 |           variation.formControl.errorText,
  1836 |         );
  1837 |       }
  1838 |     }
  1839 |     if ("ariaChecked" in variation) {
  1840 |       await expect(component).toHaveAttribute("aria-checked", String(variation.ariaChecked));
  1841 |     }
  1842 |     if ("comboboxOptions" in variation) {
  1843 |       await expect(component).toHaveAttribute("aria-expanded", "false");
  1844 |       await expect(component).toHaveAttribute("aria-haspopup", "listbox");
  1845 |       await expect(component).toHaveAttribute("aria-controls", variation.comboboxOptions.listboxId);
  1846 |       await expect(component).toHaveAttribute("aria-autocomplete", "list");
  1847 |       const listbox = variationBlock.locator(`#${variation.comboboxOptions.listboxId}`);
  1848 |       await expect(listbox).toHaveAttribute("role", "listbox");
  1849 |       await expect(listbox).toHaveAttribute("aria-label", variation.comboboxOptions.name);
  1850 |       await expect(listbox).toBeHidden();
  1851 |       const options = listbox.locator('[role="option"]');
  1852 |       await expect(options).toHaveCount(variation.comboboxOptions.options.length);
  1853 |       for (const [index, option] of variation.comboboxOptions.options.entries()) {
  1854 |         await expect(options.nth(index)).toHaveText(option.label);
  1855 |         await expect(options.nth(index)).toHaveAttribute("data-value", option.value);
  1856 |       }
  1857 |     }
  1858 |     if ("dataTable" in variation) {
  1859 |       await expect(component).toHaveAttribute("aria-label", variation.name);
  1860 |       await expect(component.locator("tbody")).toHaveAttribute("id", `${variation.componentId}-body`);
  1861 |       const headers = component.locator("thead th");
  1862 |       await expect(headers).toHaveText(variation.dataTable.headers);
  1863 |       const rows = component.locator("tbody > tr");
  1864 |       await expect(rows).toHaveCount(variation.dataTable.rows.length);
  1865 | 
  1866 |       for (const [rowIndex, expectedRow] of variation.dataTable.rows.entries()) {
  1867 |         const row = rows.nth(rowIndex);
  1868 |         await expect(row).toHaveAttribute("id", `${variation.componentId}-${expectedRow.key}`);
  1869 |         await expect(row).toHaveAttribute("data-status", expectedRow.status);
  1870 |         const cells = row.locator("td");
  1871 |         await expect(cells).toHaveCount(variation.dataTable.headers.length);
  1872 | 
  1873 |         for (const [cellIndex, expectedText] of expectedRow.cells.entries()) {
  1874 |           const cell = cells.nth(cellIndex);
  1875 |           await expect(cell).toHaveAttribute("data-label", variation.dataTable.headers[cellIndex]);
  1876 |           await expect(cell).toHaveText(expectedText);
  1877 |         }
  1878 |       }
  1879 |     }
  1880 |     if ("dataPanel" in variation) {
  1881 |       await expect(component).toHaveAttribute("data-state", variation.dataPanel.state);
  1882 |       const panel = component.locator(
  1883 |         "xpath=ancestor::section[contains(concat(' ', normalize-space(@class), ' '), ' tl-data-panel ')][1]",
  1884 |       );
  1885 |       await expect(panel).toHaveCount(1);
  1886 |       const dataContent = panel.locator(".tl-kv");
  1887 |       const pager = panel.locator(".tl-data-panel__pager .tl-pager");
  1888 |       if (variation.dataPanel.hasData) await expect(dataContent).toBeVisible();
  1889 |       else await expect(dataContent).toHaveCount(0);
  1890 |       if (variation.dataPanel.hasPager) await expect(pager).toBeVisible();
  1891 |       else await expect(pager).toHaveCount(0);
  1892 |       if ("busy" in variation.dataPanel) {
  1893 |         await expect(component.getByRole("status")).toHaveAttribute("aria-busy", "true");
  1894 |       }
  1895 |       if (variation.dataPanel.state === "empty") await expect(component.getByRole("status")).toBeVisible();
  1896 |       if ("alert" in variation.dataPanel) await expect(component.getByRole("alert")).toBeVisible();
  1897 |       if ("stale" in variation.dataPanel) {
> 1898 |         await expect(panel.getByRole("status")).toHaveText(variation.dataPanel.stale);
       |                                                 ^ Error: expect(locator).toHaveText(expected) failed
  1899 |       }
  1900 |     }
  1901 |     if ("errorSummary" in variation) {
  1902 |       await expect(component).toHaveAttribute("aria-labelledby", `${variation.componentId}-title`);
  1903 |       await expect(component).toHaveAttribute("tabindex", "-1");
  1904 |       await expect(variationBlock.locator(`#${variation.componentId}-title`)).toHaveText(
  1905 |         variation.errorSummary.title,
  1906 |       );
  1907 |       const links = component.getByRole("link");
  1908 |       await expect(links).toHaveCount(variation.errorSummary.errors.length);
  1909 |       for (const expected of variation.errorSummary.errors) {
  1910 |         const link = component.getByRole("link", { name: expected.message, exact: true });
  1911 |         await expect(link).toHaveAttribute("href", `#${expected.target}`);
  1912 |         await expect(variationBlock.locator(`#${expected.target}`)).toHaveCount(1);
  1913 |       }
  1914 |     }
  1915 |     if ("groupSemantics" in variation) {
  1916 |       const group = variationBlock.getByRole("group", {
  1917 |         name: variation.groupSemantics.legend,
  1918 |         exact: true,
  1919 |       });
  1920 |       await expect(group).toHaveAttribute("id", variation.componentId);
  1921 |       await expect(group.locator("legend")).toHaveText(variation.groupSemantics.legend);
  1922 |       await expect(
  1923 |         group.getByRole("checkbox", { name: variation.groupSemantics.checkbox, exact: true }),
  1924 |       ).toBeVisible();
  1925 |     }
  1926 |     if ("radioOptions" in variation) {
  1927 |       await expect(component).toHaveAttribute("aria-label", variation.name);
  1928 |       const radios = component.getByRole("radio");
  1929 |       await expect(radios).toHaveCount(variation.radioOptions.length);
  1930 |       for (const option of variation.radioOptions) {
  1931 |         const radio = component.getByRole("radio", { name: option.label, exact: true });
  1932 |         await expect(radio).toHaveAttribute("id", option.id);
  1933 |         await expect(radio).toHaveAttribute("name", variation.radioName);
  1934 |         await expect(radio).toHaveValue(option.value);
  1935 |         if (option.checked) await expect(radio).toBeChecked();
  1936 |         else await expect(radio).not.toBeChecked();
  1937 |         if ("disabled" in option && option.disabled) await expect(radio).toBeDisabled();
  1938 |         else await expect(radio).toBeEnabled();
  1939 |       }
  1940 |     }
  1941 |     if ("modifierClass" in variation) {
  1942 |       expect(await component.getAttribute("class")).toContain(variation.modifierClass);
  1943 |     }
  1944 |     if (["alert", "search", "tablist", "group"].includes(variation.role)) {
  1945 |       await expect(component).toHaveAttribute("role", variation.role);
  1946 |     }
  1947 |     if ("tabSemantics" in variation) {
  1948 |       const tabs = component.getByRole("tab");
  1949 |       await expect(tabs).toHaveCount(variation.tabSemantics.length);
  1950 |       for (const expected of variation.tabSemantics) {
  1951 |         const tab = component.getByRole("tab", { name: expected.label, exact: true });
  1952 |         await expect(tab).toHaveAttribute("id", expected.id);
  1953 |         await expect(tab).toHaveAttribute("aria-controls", expected.controls);
  1954 |         await expect(tab).toHaveAttribute("aria-selected", String(expected.selected));
  1955 |         await expect(tab).toHaveAttribute("tabindex", expected.selected ? "0" : "-1");
  1956 |         await expect(tab).not.toHaveAttribute("phx-click");
  1957 | 
  1958 |         const panel = page.locator(`#${expected.controls}`);
  1959 |         await expect(panel, `${expected.label} has one matching panel`).toHaveCount(1);
  1960 |         await expect(panel).toHaveAttribute("role", "tabpanel");
  1961 |         await expect(panel).toHaveAttribute("aria-labelledby", expected.id);
  1962 |         await expect(panel).toContainText(expected.panelText);
  1963 |         if (expected.selected) await expect(panel).toBeVisible();
  1964 |         else await expect(panel).toBeHidden();
  1965 |       }
  1966 |     }
  1967 |     if ("ariaDisabled" in variation) {
  1968 |       await expect(component).toHaveAttribute("aria-disabled", String(variation.ariaDisabled));
  1969 |     }
  1970 |     if ("fieldValue" in variation && "fieldLabel" in variation) {
  1971 |       await expect(component.getByRole("textbox", { name: variation.fieldLabel, exact: true })).toHaveValue(
  1972 |         variation.fieldValue,
  1973 |       );
  1974 |     }
  1975 |     if ("disabledChildren" in variation) {
  1976 |       for (const child of variation.disabledChildren) {
  1977 |         await expect(component.getByRole(child.role, { name: child.name, exact: true })).toBeDisabled();
  1978 |       }
  1979 |     }
  1980 |     if ("segmentStates" in variation) {
  1981 |       const buttons = component.getByRole("button");
  1982 |       await expect(buttons).toHaveCount(variation.segmentStates.length);
  1983 |       for (const expected of variation.segmentStates) {
  1984 |         const button = component.getByRole("button", { name: expected.label, exact: true });
  1985 |         await expect(button).toHaveAttribute("type", "button");
  1986 |         await expect(button).toHaveAttribute("aria-pressed", String(expected.pressed));
  1987 |         await expect(button).not.toHaveAttribute("phx-click");
  1988 |       }
  1989 |     }
  1990 |     if (variation.role === "img") await expect(component).toHaveAttribute("alt", variation.name);
  1991 |     if ("imageAlt" in variation) await expect(component).toHaveAttribute("alt", variation.imageAlt);
  1992 |     if (variation.elementTag === "IMG") {
  1993 |       await expect.poll(() => component.evaluate((element) => element instanceof HTMLImageElement && element.complete && element.naturalWidth > 0)).toBe(true);
  1994 |     }
  1995 |     if ("maxDimension" in variation) {
  1996 |       const box = await component.boundingBox();
  1997 |       expect(box, `${variation.id} has rendered dimensions`).not.toBeNull();
  1998 |       expect(box!.width).toBeGreaterThan(0);
```