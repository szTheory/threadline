# Phase 260 Component Reconciliation

This is a finite migration audit of the fourteen Storybook stories that existed at the start of v1.51. It records where their visible production renderers and meaningful states moved. It is historical delivery evidence, not a runtime catalog, not generated navigation, and not a second route/job/state inventory. The maintained route, fixture, actor, and proof links remain in `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json`.

## Original story destinations

| Original story | Current review level | Delivery owner |
| --- | --- | --- |
| `foundations/index.story.exs` | Foundations guide plus focused samples | `storybook/foundations/index.story.exs`; component owners below |
| `primitives/button.story.exs` | Native guide plus individual Actions, Display, and Page components | `storybook/primitives/button.story.exs`; `storybook/components/**` |
| `forms/field.story.exs` | Native guide plus individual Fields and Controls | `storybook/forms/field.story.exs`; `storybook/components/forms/**` |
| `states/data_state.story.exs` | State guide plus one story for each production reason and focused state component | `storybook/states/data_state.story.exs`; `storybook/states/*.story.exs`; `storybook/components/data/**` |
| `data_display/data_table.story.exs` | Native Data Display guide plus focused Display, Page, and Data components | `storybook/data_display/data_table.story.exs`; `storybook/components/{display,page,data}/**` |
| `overlays/disclosures.story.exs` | Native documentation directory; every component sample lives at its focused owner | `storybook/overlays/disclosures.story.exs`; `storybook/components/overlays/**`; focused Modal and Drawer |
| `overlays/modal.story.exs` | Focused Modal with separately addressable default and long-content variations | `storybook/overlays/modal.story.exs` |
| `overlays/drawer.story.exs` | Focused Drawer with separately addressable default and long-content variations | `storybook/overlays/drawer.story.exs` |
| `groups/operator_groups.story.exs` | Named component assemblies | Phase 261; current named group owner remains `storybook/groups/operator_groups.story.exs` |
| `patterns/operator_patterns.story.exs` | Named operator patterns | Phase 261; current pattern owner remains `storybook/patterns/operator_patterns.story.exs` |
| `patterns/acme_4521_transaction.story.exs` | Transaction excerpt and existing-job flow overview | Phase 261; keep the excerpt at its existing owner and link to supported mounted flow/screen owners |
| `operations/coverage_readiness.story.exs` | Focused verdict component and supported Coverage screen | `storybook/components/data/coverage_verdict.story.exs`; `storybook/operations/coverage_readiness.story.exs` |
| `operations/exports.story.exs` | Export screen area and its named static scenes | Phase 261; retain `ExportStatusLive.Components.job_history/1` at the screen owner |
| `operations/retention.story.exs` | Retention screen area and its named static scenes | Phase 261; retain history and preview renderers at the screen owner |

## Exact component owners

Each ordinary component below has a native PhoenixStorybook component story whose `function/0` points to that production renderer. Its meaningful variations are described and anchored inside the component story; the renderers are not copied into Storybook.

| Production function family | Focused owner path |
| --- | --- |
| `UI.Actions.button/1`, `icon_button/1` | `storybook/components/actions/button.story.exs`, `icon_button.story.exs` |
| Phoenix `link/1` through `LinkAdapter.threadline_link/1` | `storybook/components/actions/link.story.exs` |
| `UI.Display.alert/1`, `avatar/1`, `badge/1`, `card/1`, `cluster/1`, `code_block/1`, `divider/1`, `kv/1`, `ref/1`, `spinner/1`, `stack/1`, `stat_tile/1` | Matching `storybook/components/display/<function>.story.exs` |
| `UI.Form.combobox/1`, `error/1`, `error_summary/1`, `field/1`, `field_group/1`, `help/1`, `input/1`, `label/1`, `radio/1`, `switch/1` | Matching `storybook/components/forms/<function>.story.exs` |
| `UI.Data.coverage_verdict/1`, `data_panel/1`, `data_table/1`, `empty_state/1`, `error_state/1`, `loading_state/1`, `stale_banner/1` | Matching `storybook/components/data/<function>.story.exs` (`coverage_verdict/1` is the existing Coverage LiveView component) |
| `UI.Overlay.accordion/1`, `dropdown/1`, `popover/1`, `reconnect_banner/1`, `toast/1`, `tooltip/1` | Matching `storybook/components/overlays/<function>.story.exs` |
| `UI.Overlay.modal/1`, `drawer/1` | `storybook/overlays/modal.story.exs`, `drawer.story.exs` |
| `UI.Page.detail_header/1`, `page_header/1`, `pager/1`, `segmented_control/1`, `tabs/1`, `toolbar/1` | Matching `storybook/components/page/<function>.story.exs` |

`UI.Data.data_state/1` intentionally has several owners because one dispatch function represents distinct semantic reasons. Each reason has its own route and variation anchor:

| Production reason | Story route | Variation anchor |
| --- | --- | --- |
| `:loading` | `/dev/storybook/states/loading` | `loading` |
| `:no_data` | `/dev/storybook/states/no_data` | `filtered_results` |
| `:unauthorized` | `/dev/storybook/states/permission` | `audit_read_required`, `long_capability` |
| `:source_down` | `/dev/storybook/states/unavailable` | `source_down`, `long_logs_label` |
| `:redacted` | `/dev/storybook/states/redacted` | `redacted` |
| `:pruned` | `/dev/storybook/states/pruned` | `pruned`, `as_of_boundary` |
| unrecognized reason fallback | `/dev/storybook/states/fallback` | `unknown_reason` |

## Internal helpers and screen owners

- `UI.Display.value/1` appears only inside the Acme #4521 Transaction row excerpt. It has no standalone component story because the value renderer is meaningful there only as a previous/current diff value within its Key Value row. The retained source is `lib/threadline/operator_surface/ui/display.ex`; the rendering caller and fixture are `storybook/patterns/acme_4521_transaction.story.exs`. The component contract and excerpt rendering test assert that relationship.
- `LinkAdapter.threadline_link/1` is the focused Link story's adapter to Phoenix navigation semantics. `storybook/components/actions/link.story.exs` owns its individual appearance and variations; mounted navigation remains with the route and flow tests.
- `ExportStatusLive.Components.job_history/1` remains with the Exports screen area. `RetentionHistoryLive.Components.run_history/1` and `retention_preview/1` remain with the Retention screen area. They compose route/job history and operational context, so treating them as generic controls would sever their supported screen meaning. Their existing source and mounted proof owners remain in the journey inventory.
- `CoverageLive.Components.coverage_verdict/1` has an individual component owner. The operation's readiness selection, database reads, authorization, refresh, and remediation remain owned by mounted Coverage; the Storybook screen is a clearly labeled supplied fixture.

## State and fixture reconciliation

These anchors preserve distinct state meaning while keeping the component page to one renderer and the minimum useful context:

| Case | Focused owner and anchor |
| --- | --- |
| First-run empty vs. filtered no-data | `components/data/empty_state.story.exs#empty_history`; `states/no_data.story.exs#filtered_results`; `components/data/data_panel.story.exs#empty` |
| Loading status and busy semantics | `components/data/loading_state.story.exs#ordinary`; `states/loading.story.exs#loading`; `components/data/data_panel.story.exs#loading` |
| Error vs. unavailable vs. denied | `components/data/error_state.story.exs#generic_error`; `states/fallback.story.exs#unknown_reason`; `states/unavailable.story.exs#source_down`; `states/permission.story.exs#audit_read_required` |
| Stale and reconnecting | `components/data/stale_banner.story.exs#ordinary`; `components/data/data_panel.story.exs#stale`; `components/overlays/toast.story.exs#warning`; `components/overlays/reconnect_banner.story.exs#disconnected` |
| Disabled controls | `components/actions/button.story.exs#disabled`; `components/forms/switch.story.exs#disabled`; `components/page/toolbar.story.exs#disabled`; `components/overlays/dropdown.story.exs#closed` |
| Empty, zero, one, and many counts | `components/data/data_table.story.exs#zero/#one/#many`; the same story's `#repeated_labels` preserves all 25 `state.many` rows with distinct IDs and the repeated `insert` action; `components/page/pager.story.exs#zero/#one/#many`; `components/display/stat_tile.story.exs#zero` |
| Null versus empty string | `components/display/kv.story.exs#null_fields`; `components/display/ref.story.exs#null_value`; `components/display/code_block.story.exs#null_value`; `components/data/data_table.story.exs#one` |
| Pagination boundary and actual direction | `components/page/pager.story.exs#older_boundary/#newer_boundary`; the matching data projection is `components/data/data_panel.story.exs#populated` |
| Timezone boundary | `components/display/kv.story.exs#timezone_boundary`; `components/display/code_block.story.exs#ordinary`; the table rows retain UTC/local values in `components/data/data_table.story.exs#one/#many` |
| Non-ASCII and long values | `components/display/kv.story.exs#long_values`; `components/display/ref.story.exs#non_ascii/#long_id`; `components/display/code_block.story.exs#non_ascii/#long_content`; plus named long-content variations in forms, page controls, data states, and overlays |
| Redacted and pruned | `states/redacted.story.exs#redacted`; `states/pruned.story.exs#pruned/#as_of_boundary` |

`storybook_stories_test.exs` checks exact production function owners and the complete set of component render calls. Its negative controls reject a missing owner, an owner at the wrong path, and a duplicate owner. `operator-storybook.spec.ts` checks each focused variation's native anchor, semantic output, responsive layout, and zero horizontal overflow at 320, 375, and 1280 CSS pixels in both PhoenixStorybook shell modes. These static previews do not claim mounted authorization, queries, downloads, focus lifecycle, route transitions, or mutations.
