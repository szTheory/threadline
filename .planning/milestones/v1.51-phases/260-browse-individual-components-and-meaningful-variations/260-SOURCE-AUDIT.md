# Phase 260 — Planning Source Audit

This is the finite planning-to-source audit for the approved phase, not a runtime catalog registry. All goal, requirement and research items in this phase have executable plan owners. Phase261 retains named groups, screens/areas, flows and final hierarchy reconciliation.

| Source | ID | Required scope | Plan | Status |
|---|---|---|---|---|
| GOAL | — | One production component/state family at a time with meaningful variations | 01–09 | COVERED |
| REQ | CAT-02 | All visible component families have a focused story or source-backed reason; named IDs/descriptions/notes/anchors | 01–09 | COVERED |
| RESEARCH | Native API | Pinned PhoenixStorybook 1.2.0 :component, function/0, top-level Variation and index.exs | 01 tracer; 02–09 expansion | COVERED |
| RESEARCH | Actions | button, icon_button, link | 01 | COVERED |
| RESEARCH | Display | badge, alert, divider, spinner, avatar, card, stack, cluster, stat_tile, ref, kv, code_block | 02–03 | COVERED |
| RESEARCH | Forms | label, help, error, input types, field, error_summary, field_group, radio, switch, combobox | 05–06 | COVERED |
| RESEARCH | Data | data_table, data_panel, empty_state, error_state, loading_state, stale_banner, coverage_verdict | 06–07 | COVERED |
| RESEARCH | Semantic dispatch | data_state loading, no_data, unauthorized, source_down, redacted, pruned, fallback; separate focused state entries | 07–08 | COVERED |
| RESEARCH | Page | page_header, pager, toolbar, detail_header, tabs, segmented_control | 04 | COVERED |
| RESEARCH | Overlays | modal, drawer, toast, reconnect_banner, tooltip, popover, dropdown, accordion | 08–09 | COVERED |
| RESEARCH | Helpers/screen renderers | full_value/value/shell rationales; job_history, run_history and retention_preview retain screen-level ownership; no hidden component drop | 03; 09 reconciliation | COVERED |
| RESEARCH | Original fourteen stories | Foundations focused docs; five mixed gallery routes become native replacement guidance after focused owners exist; existing Modal/Drawer remain focused; Groups/Patterns/Operations retained for Phase261 | 03,04,06,08,09 | COVERED |
| RESEARCH | Proof ownership | Migrate source assertions to exact stories, native anchors, route/viewport proof and existing canonical inventory refs | 01–09 | COVERED |
| RESEARCH | Static/live boundary | Actual source/fixtures; native documentation; no synthetic live operation; current mounted proofs retained | 01–09 | COVERED |
| UI-SPEC | Eight explicit categories | Empty/loading/error/populated/partial/overflow/zero-one-many/long-text mapped to assigned component variants and responsive checks | 01–09; 09 final evidence | COVERED |
| CONTEXT | — | No phase CONTEXT.md exists; accepted decisions are in user steering, AGENTS, approved roadmap and UI-SPEC | 01–09 | COVERED |

## Dependency and Size Decisions

Nine plans contain 24 tasks. Every task modifies at most five explicit files, including the existing ExUnit and browser proof owners. All plans are sequential because those two proof files are shared; each task adds browseable component/state behavior together with its contract and browser selection. Plan01 begins with the end-to-end Button tracer. Coarse granularity does not override the per-task file/context boundary; no phase scope is deferred or reduced to fit an arbitrary plan count.

The estimate calibration query returned factor3, confidence high, sample_count7. Plans with two tasks project 17,000 raw / 51,000 calibrated tokens; three-task plans project22,000 raw /66,000 calibrated tokens. These are execution-context estimates, not elapsed-time promises.

## Source-Based Variant Limits

- UI.Form.input owns checkbox/select/textarea branches; there are no separate production functions for those controls.
- UI.Form.combobox applies rest attrs to its wrapper, so a disabled wrapper is not a disabled input. The phase documents this exact limitation and does not fake a disabled control.
- UI.Data.data_state fixed-copy reasons expose their actual state only. No Data, Redacted, Loading and Fallback do not receive invented long-label/message props; supported capability/logs_label/as_of axes have real boundary variations.
- All UI functions are @doc false. Omission rationale must follow actual production responsibility, not that annotation alone.
- full_value/value are internal value helpers; shell is the shared app shell. Their containing Ref/Key Value/screen owners retain source evidence.
- Export/Retention job history and preview renderers are cohesive screen/area renderers; their focused higher-level entry conversion belongs to Phase261. They remain in the final component reconciliation with that source-backed rationale.

## Planning Checks

The existing library API and test paths are grounded by260-RESEARCH.md and260-PATTERNS.md. No dependency, external API integration, schema change or new runtime inventory is introduced. The deterministic verify-command path probe reports these Mix commands as not_applicable (it does not claim it validated Mix semantics); the inherited paths are verified tracked source and prior-phase command owners. The failing-direction probe must report no blockers/warnings before execution. Every plan must pass frontmatter and task-structure validation, contain its closing output tag, and retain CAT-02.
