# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: operator-storybook.spec.ts >> operator Storybook maintainer lane >> Phase260 focused component Data Table (components/data/data_table)
- Location: tests/operator-storybook.spec.ts:4084:3

# Error details

```
TypeError: expect(received).toMatch(expected)

Matcher error: received value must be a string

Received has value: undefined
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
          - heading "Data Table" [level=2] [ref=e98]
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
        - paragraph [ref=e112]: Data Table component variations
        - generic [ref=e113]:
          - generic [ref=e114] [cursor=pointer]:
            - generic [ref=e115]: 
            - text: Read more
          - text: 
      - generic [ref=e116]:
        - generic [ref=e117]:
          - generic [ref=e118]:
            - link "Empty Audit Change table with its headers and no fabricated rows." [ref=e119] [cursor=pointer]:
              - /url: "#zero"
              - text:  Empty Audit Change table with its headers and no fabricated rows.
            - text: 
          - paragraph [ref=e121]: Uses an empty row list; zero is a real table state, not an empty-state component.
          - 'table "Audit Change records: zero" [ref=e126]':
            - rowgroup [ref=e127]:
              - row "Audit Change Subject Audit Action Actor Severity Previous value Current value Captured at" [ref=e128]:
                - columnheader "Audit Change" [ref=e129]
                - columnheader "Subject" [ref=e130]
                - columnheader "Audit Action" [ref=e131]
                - columnheader "Actor" [ref=e132]
                - columnheader "Severity" [ref=e133]
                - columnheader "Previous value" [ref=e134]
                - columnheader "Current value" [ref=e135]
                - columnheader "Captured at" [ref=e136]
            - rowgroup
          - generic [ref=e137]:
            - text: 
            - generic [ref=e138]: "<.threadline_preview theme=\"dark\"> <.data_table rows={[]} aria-label=\"Audit Change records: zero\" row_id={#Function<0.13490548/1 in ThreadlinePhoenixWeb.Storybook.Components.Data.DataTableStory.table_attributes/2>} row_status={#Function<1.13490548/1 in ThreadlinePhoenixWeb.Storybook.Components.Data.DataTableStory.table_attributes/2>} tbody_id=\"data-table-story-single-zero-body\" > <:col :let={row} label=\"Audit Change\"><%= row.id %></:col> <:col :let={row} label=\"Subject\"><%= row.subject %></:col> <:col :let={row} label=\"Audit Action\"><%= row.action %></:col> <:col :let={row} label=\"Actor\"><%= row.actor %></:col> <:col :let={row} label=\"Severity\"><%= row.severity %></:col> <:col :let={row} label=\"Previous value\"><%= row.previous || \"null\" %></:col> <:col :let={row} label=\"Current value\"><%= row.current %></:col> <:col :let={row} label=\"Captured at\"><%= row.captured_at %></:col> </.data_table> </.threadline_preview>"
        - generic [ref=e139]:
          - generic [ref=e140]:
            - link "One existing system-actor Audit Change row." [ref=e141] [cursor=pointer]:
              - /url: "#one"
              - text:  One existing system-actor Audit Change row.
            - text: 
          - paragraph [ref=e143]: Shows row identity, severity, null value, and the existing UTC capture time.
          - 'table "Audit Change records: one" [ref=e148]':
            - rowgroup [ref=e149]:
              - row "Audit Change Subject Audit Action Actor Severity Previous value Current value Captured at" [ref=e150]:
                - columnheader "Audit Change" [ref=e151]
                - columnheader "Subject" [ref=e152]
                - columnheader "Audit Action" [ref=e153]
                - columnheader "Actor" [ref=e154]
                - columnheader "Severity" [ref=e155]
                - columnheader "Previous value" [ref=e156]
                - columnheader "Current value" [ref=e157]
                - columnheader "Captured at" [ref=e158]
            - rowgroup [ref=e159]:
              - row "chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline- ticket:4521 ticket.reopened Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45. warning null open 2026-06-27T01:12:00Z" [ref=e160]:
                - cell "chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline-" [ref=e161]
                - cell "ticket:4521" [ref=e162]
                - cell "ticket.reopened" [ref=e163]
                - cell "Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45." [ref=e164]
                - cell "warning" [ref=e165]
                - cell "null" [ref=e166]
                - cell "open" [ref=e167]
                - cell "2026-06-27T01:12:00Z" [ref=e168]
          - generic [ref=e169]:
            - text: 
            - generic [ref=e170]: "<.threadline_preview theme=\"dark\"> <.data_table rows={[%{id: \"chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline-\", key: \"row-1\", action: \"ticket.reopened\", severity: \"warning\", current: \"open\", subject: \"ticket:4521\", captured_at: \"2026-06-27T01:12:00Z\", actor: \"Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45.\", previous: nil}]} aria-label=\"Audit Change records: one\" row_id={#Function<0.13490548/1 in ThreadlinePhoenixWeb.Storybook.Components.Data.DataTableStory.table_attributes/2>} row_status={#Function<1.13490548/1 in ThreadlinePhoenixWeb.Storybook.Components.Data.DataTableStory.table_attributes/2>} tbody_id=\"data-table-story-single-one-body\" > <:col :let={row} label=\"Audit Change\"><%= row.id %></:col> <:col :let={row} label=\"Subject\"><%= row.subject %></:col> <:col :let={row} label=\"Audit Action\"><%= row.action %></:col> <:col :let={row} label=\"Actor\"><%= row.actor %></:col> <:col :let={row} label=\"Severity\"><%= row.severity %></:col> <:col :let={row} label=\"Previous value\"><%= row.previous || \"null\" %></:col> <:col :let={row} label=\"Current value\"><%= row.current %></:col> <:col :let={row} label=\"Captured at\"><%= row.captured_at %></:col> </.data_table> </.threadline_preview>"
        - generic [ref=e171]:
          - generic [ref=e172]:
            - link "All three deterministic Audit Change rows together." [ref=e173] [cursor=pointer]:
              - /url: "#many"
              - text:  All three deterministic Audit Change rows together.
            - text: 
          - paragraph [ref=e175]: Keeps the existing ticket, reply, and export rows with their original values.
          - 'table "Audit Change records: many" [ref=e180]':
            - rowgroup [ref=e181]:
              - row "Audit Change Subject Audit Action Actor Severity Previous value Current value Captured at" [ref=e182]:
                - columnheader "Audit Change" [ref=e183]
                - columnheader "Subject" [ref=e184]
                - columnheader "Audit Action" [ref=e185]
                - columnheader "Actor" [ref=e186]
                - columnheader "Severity" [ref=e187]
                - columnheader "Previous value" [ref=e188]
                - columnheader "Current value" [ref=e189]
                - columnheader "Captured at" [ref=e190]
            - rowgroup [ref=e191]:
              - row "chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline- ticket:4521 ticket.reopened Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45. warning null open 2026-06-27T01:12:00Z" [ref=e192]:
                - cell "chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline-" [ref=e193]
                - cell "ticket:4521" [ref=e194]
                - cell "ticket.reopened" [ref=e195]
                - cell "Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45." [ref=e196]
                - cell "warning" [ref=e197]
                - cell "null" [ref=e198]
                - cell "open" [ref=e199]
                - cell "2026-06-27T01:12:00Z" [ref=e200]
              - row "chg_00000000-0000-4000-8000-182-data-display-2 ticket_reply:991 reply.redacted system:policy danger visible null 2026-06-26 21:12 America/New_York" [ref=e201]:
                - cell "chg_00000000-0000-4000-8000-182-data-display-2" [ref=e202]
                - cell "ticket_reply:991" [ref=e203]
                - cell "reply.redacted" [ref=e204]
                - cell "system:policy" [ref=e205]
                - cell "danger" [ref=e206]
                - cell "visible" [ref=e207]
                - cell "null" [ref=e208]
                - cell "2026-06-26 21:12 America/New_York" [ref=e209]
              - row "chg_00000000-0000-4000-8000-182-data-display-3 audit_export:ndjson export.downloaded support.operator@example.invalid success queued downloaded 2026-06-27T01:18:30Z" [ref=e210]:
                - cell "chg_00000000-0000-4000-8000-182-data-display-3" [ref=e211]
                - cell "audit_export:ndjson" [ref=e212]
                - cell "export.downloaded" [ref=e213]
                - cell "support.operator@example.invalid" [ref=e214]
                - cell "success" [ref=e215]
                - cell "queued" [ref=e216]
                - cell "downloaded" [ref=e217]
                - cell "2026-06-27T01:18:30Z" [ref=e218]
          - generic [ref=e219]:
            - text: 
            - generic [ref=e220]: "<.threadline_preview theme=\"dark\"> <.data_table rows={[%{id: \"chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline-\", key: \"row-1\", action: \"ticket.reopened\", severity: \"warning\", current: \"open\", subject: \"ticket:4521\", captured_at: \"2026-06-27T01:12:00Z\", actor: \"Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45.\", previous: nil}, %{id: \"chg_00000000-0000-4000-8000-182-data-display-2\", key: \"row-2\", action: \"reply.redacted\", severity: \"danger\", current: \"null\", subject: \"ticket_reply:991\", captured_at: \"2026-06-26 21:12 America/New_York\", actor: \"system:policy\", previous: \"visible\"}, %{id: \"chg_00000000-0000-4000-8000-182-data-display-3\", key: \"row-3\", action: \"export.downloaded\", severity: \"success\", current: \"downloaded\", subject: \"audit_export:ndjson\", captured_at: \"2026-06-27T01:18:30Z\", actor: \"support.operator@example.invalid\", previous: \"queued\"}]} aria-label=\"Audit Change records: many\" row_id={#Function<0.13490548/1 in ThreadlinePhoenixWeb.Storybook.Components.Data.DataTableStory.table_attributes/2>} row_status={#Function<1.13490548/1 in ThreadlinePhoenixWeb.Storybook.Components.Data.DataTableStory.table_attributes/2>} tbody_id=\"data-table-story-single-many-body\" > <:col :let={row} label=\"Audit Change\"><%= row.id %></:col> <:col :let={row} label=\"Subject\"><%= row.subject %></:col> <:col :let={row} label=\"Audit Action\"><%= row.action %></:col> <:col :let={row} label=\"Actor\"><%= row.actor %></:col> <:col :let={row} label=\"Severity\"><%= row.severity %></:col> <:col :let={row} label=\"Previous value\"><%= row.previous || \"null\" %></:col> <:col :let={row} label=\"Current value\"><%= row.current %></:col> <:col :let={row} label=\"Captured at\"><%= row.captured_at %></:col> </.data_table> </.threadline_preview>"
        - generic [ref=e221]:
          - generic [ref=e222]:
            - link "The existing long identifier and non-ASCII actor in a single row." [ref=e223] [cursor=pointer]:
              - /url: "#long-values"
              - text:  The existing long identifier and non-ASCII actor in a single row.
            - text: 
          - paragraph [ref=e225]: Uses the first existing row without shortening its identifier or actor value.
          - 'table "Audit Change records: long values" [ref=e230]':
            - rowgroup [ref=e231]:
              - row "Audit Change Subject Audit Action Actor Severity Previous value Current value Captured at" [ref=e232]:
                - columnheader "Audit Change" [ref=e233]
                - columnheader "Subject" [ref=e234]
                - columnheader "Audit Action" [ref=e235]
                - columnheader "Actor" [ref=e236]
                - columnheader "Severity" [ref=e237]
                - columnheader "Previous value" [ref=e238]
                - columnheader "Current value" [ref=e239]
                - columnheader "Captured at" [ref=e240]
            - rowgroup [ref=e241]:
              - row "chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline- ticket:4521 ticket.reopened Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45. warning null open 2026-06-27T01:12:00Z" [ref=e242]:
                - cell "chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline-" [ref=e243]
                - cell "ticket:4521" [ref=e244]
                - cell "ticket.reopened" [ref=e245]
                - cell "Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45." [ref=e246]
                - cell "warning" [ref=e247]
                - cell "null" [ref=e248]
                - cell "open" [ref=e249]
                - cell "2026-06-27T01:12:00Z" [ref=e250]
          - generic [ref=e251]:
            - text: 
            - generic [ref=e252]: "<.threadline_preview theme=\"dark\"> <.data_table rows={[%{id: \"chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline-\", key: \"row-1\", action: \"ticket.reopened\", severity: \"warning\", current: \"open\", subject: \"ticket:4521\", captured_at: \"2026-06-27T01:12:00Z\", actor: \"Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45.\", previous: nil}]} aria-label=\"Audit Change records: long values\" row_id={#Function<0.13490548/1 in ThreadlinePhoenixWeb.Storybook.Components.Data.DataTableStory.table_attributes/2>} row_status={#Function<1.13490548/1 in ThreadlinePhoenixWeb.Storybook.Components.Data.DataTableStory.table_attributes/2>} tbody_id=\"data-table-story-single-long-values-body\" > <:col :let={row} label=\"Audit Change\"><%= row.id %></:col> <:col :let={row} label=\"Subject\"><%= row.subject %></:col> <:col :let={row} label=\"Audit Action\"><%= row.action %></:col> <:col :let={row} label=\"Actor\"><%= row.actor %></:col> <:col :let={row} label=\"Severity\"><%= row.severity %></:col> <:col :let={row} label=\"Previous value\"><%= row.previous || \"null\" %></:col> <:col :let={row} label=\"Current value\"><%= row.current %></:col> <:col :let={row} label=\"Captured at\"><%= row.captured_at %></:col> </.data_table> </.threadline_preview>"
        - generic [ref=e253]:
          - generic [ref=e254]:
            - link "Warning, danger, and success rows retain their production status stripes." [ref=e255] [cursor=pointer]:
              - /url: "#mixed-severity"
              - text:  Warning, danger, and success rows retain their production status stripes.
            - text: 
          - paragraph [ref=e257]:
            - text: The existing rows supply warning, danger, and success
            - code [ref=e258]: data-status
            - text: values.
          - 'table "Audit Change records: mixed severity" [ref=e263]':
            - rowgroup [ref=e264]:
              - row "Audit Change Subject Audit Action Actor Severity Previous value Current value Captured at" [ref=e265]:
                - columnheader "Audit Change" [ref=e266]
                - columnheader "Subject" [ref=e267]
                - columnheader "Audit Action" [ref=e268]
                - columnheader "Actor" [ref=e269]
                - columnheader "Severity" [ref=e270]
                - columnheader "Previous value" [ref=e271]
                - columnheader "Current value" [ref=e272]
                - columnheader "Captured at" [ref=e273]
            - rowgroup [ref=e274]:
              - row "chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline- ticket:4521 ticket.reopened Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45. warning null open 2026-06-27T01:12:00Z" [ref=e275]:
                - cell "chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline-" [ref=e276]
                - cell "ticket:4521" [ref=e277]
                - cell "ticket.reopened" [ref=e278]
                - cell "Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45." [ref=e279]
                - cell "warning" [ref=e280]
                - cell "null" [ref=e281]
                - cell "open" [ref=e282]
                - cell "2026-06-27T01:12:00Z" [ref=e283]
              - row "chg_00000000-0000-4000-8000-182-data-display-2 ticket_reply:991 reply.redacted system:policy danger visible null 2026-06-26 21:12 America/New_York" [ref=e284]:
                - cell "chg_00000000-0000-4000-8000-182-data-display-2" [ref=e285]
                - cell "ticket_reply:991" [ref=e286]
                - cell "reply.redacted" [ref=e287]
                - cell "system:policy" [ref=e288]
                - cell "danger" [ref=e289]
                - cell "visible" [ref=e290]
                - cell "null" [ref=e291]
                - cell "2026-06-26 21:12 America/New_York" [ref=e292]
              - row "chg_00000000-0000-4000-8000-182-data-display-3 audit_export:ndjson export.downloaded support.operator@example.invalid success queued downloaded 2026-06-27T01:18:30Z" [ref=e293]:
                - cell "chg_00000000-0000-4000-8000-182-data-display-3" [ref=e294]
                - cell "audit_export:ndjson" [ref=e295]
                - cell "export.downloaded" [ref=e296]
                - cell "support.operator@example.invalid" [ref=e297]
                - cell "success" [ref=e298]
                - cell "queued" [ref=e299]
                - cell "downloaded" [ref=e300]
                - cell "2026-06-27T01:18:30Z" [ref=e301]
          - generic [ref=e302]:
            - text: 
            - generic [ref=e303]: "<.threadline_preview theme=\"dark\"> <.data_table rows={[%{id: \"chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline-\", key: \"row-1\", action: \"ticket.reopened\", severity: \"warning\", current: \"open\", subject: \"ticket:4521\", captured_at: \"2026-06-27T01:12:00Z\", actor: \"Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45.\", previous: nil}, %{id: \"chg_00000000-0000-4000-8000-182-data-display-2\", key: \"row-2\", action: \"reply.redacted\", severity: \"danger\", current: \"null\", subject: \"ticket_reply:991\", captured_at: \"2026-06-26 21:12 America/New_York\", actor: \"system:policy\", previous: \"visible\"}, %{id: \"chg_00000000-0000-4000-8000-182-data-display-3\", key: \"row-3\", action: \"export.downloaded\", severity: \"success\", current: \"downloaded\", subject: \"audit_export:ndjson\", captured_at: \"2026-06-27T01:18:30Z\", actor: \"support.operator@example.invalid\", previous: \"queued\"}]} aria-label=\"Audit Change records: mixed severity\" row_id={#Function<0.13490548/1 in ThreadlinePhoenixWeb.Storybook.Components.Data.DataTableStory.table_attributes/2>} row_status={#Function<1.13490548/1 in ThreadlinePhoenixWeb.Storybook.Components.Data.DataTableStory.table_attributes/2>} tbody_id=\"data-table-story-single-mixed-severity-body\" > <:col :let={row} label=\"Audit Change\"><%= row.id %></:col> <:col :let={row} label=\"Subject\"><%= row.subject %></:col> <:col :let={row} label=\"Audit Action\"><%= row.action %></:col> <:col :let={row} label=\"Actor\"><%= row.actor %></:col> <:col :let={row} label=\"Severity\"><%= row.severity %></:col> <:col :let={row} label=\"Previous value\"><%= row.previous || \"null\" %></:col> <:col :let={row} label=\"Current value\"><%= row.current %></:col> <:col :let={row} label=\"Captured at\"><%= row.captured_at %></:col> </.data_table> </.threadline_preview>"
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