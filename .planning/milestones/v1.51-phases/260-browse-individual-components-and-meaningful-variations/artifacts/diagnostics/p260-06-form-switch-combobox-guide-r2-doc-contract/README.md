# Phase 260 Plan 06 failed browser attempt

- `2026-11-18`: The first `mix verify.example_browser` invocation ran from `examples/threadline_phoenix`, where the repository-level Mix alias is unavailable. Mix exited before starting a browser or database-backed test. The canonical entrypoint is the repository root.
- Corrected run: `mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep 'Phase260 focused component.*(components/forms/switch|components/forms/combobox|forms/field)' --retries=0`, from the worktree root, partition `1934`, isolated database port `5433`, app port `4231`.
- Result: three stories passed; Combobox failed because the browser check expected obsolete limitation wording. The story documentation accurately states: “These static examples do not select an option or read host data.” The source contract is aligned to that text for the next run.
- The run's captures and failure artifacts are retained here for diagnosis. None are accepted as final `after` evidence because the batch had a failure and its proof source is changing.
