# Plan 261-06 wave invocation record

- `MIX_ENV=test mix verify.format` first ran through zsh; Mix returned with an empty log, but the wrapper failed when assigning its result to zsh’s read-only `status` variable. Re-running through Bash with `exit_code` returned 0.
- The first browser partition `mix ecto.create --quiet -r ThreadlinePhoenix.Repo` was launched from the repository root and exited 1 with `Could not load ThreadlinePhoenix.Repo, error: :nofile`; it failed before contacting PostgreSQL. Rerunning from `examples/threadline_phoenix` on still-unused partition `261024713` created and migrated successfully.
- The first pre-commit branch guard attempt had a Bash conditional-expression syntax error in the inline regex; it stopped before staging or changing Git state. The guard was rerun with the explicit agent-branch `case` allowlist and passed.
