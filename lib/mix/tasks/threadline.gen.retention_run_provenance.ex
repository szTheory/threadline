defmodule Mix.Tasks.Threadline.Gen.RetentionRunProvenance do
  @shortdoc "Generates a migration that records who started each cleanup and how far back it reached"

  @moduledoc """
  Generates an Ecto migration that adds `origin`, `cutoff_at` and `actor_ref` to
  `threadline_retention_runs` in an existing Threadline install.

  Run this once, after upgrading to a release that ships this task, if your
  install predates it. A new install already gets the columns from
  `mix threadline.install`; this task exists for adopters upgrading from an
  earlier release.

  ## Usage

      mix threadline.gen.retention_run_provenance

  The migration adds three nullable columns with `ADD COLUMN IF NOT EXISTS`, so it
  is safe to run twice and does not rewrite existing rows. Cleanups recorded
  before it keep empty values, which the Audit cleanup page shows as a dash.
  Run `mix ecto.migrate` to apply it.

  ## If you cannot run this task

  The raw SQL, run against your configured storage schema, is the fallback:

  ```sql
  ALTER TABLE <storage_schema>.threadline_retention_runs
    ADD COLUMN IF NOT EXISTS origin text,
    ADD COLUMN IF NOT EXISTS cutoff_at timestamptz,
    ADD COLUMN IF NOT EXISTS actor_ref jsonb;
  ```

  ## Options

  * `--migrations-path` — directory the migration is written to, used as given
    relative to the current directory. The repo is not loaded.
  * `--repo` / `-r` — one repo; the migration goes to that repo's migrations
    directory, the same place `mix threadline.install` writes.

  Without `--migrations-path` or `--repo`, the task uses the first repo in
  `:ecto_repos` and its `:priv` setting.

  ## Rerunning

  Running this task again when a migration ending in
  `_threadline_retention_run_provenance.exs` already exists in the directory
  writes nothing; it prints the existing file's path instead.
  """

  use Mix.Task
  import Mix.Generator

  alias Threadline.Governance.RetentionRunProvenanceMigration
  alias Threadline.Mix.{MigrationsPath, MigrationVersion}

  @suffix "_threadline_retention_run_provenance.exs"

  @impl Mix.Task
  def run(args) do
    Mix.Task.run("app.config", [])

    {opts, _rest, invalid} =
      OptionParser.parse(args,
        strict: [migrations_path: :string, repo: :keep],
        aliases: [r: :repo]
      )

    if invalid != [] do
      Mix.raise("Unknown options: #{inspect(invalid)}")
    end

    path = MigrationsPath.resolve(opts)

    case existing_migration(path) do
      nil ->
        File.mkdir_p!(path)
        [version] = MigrationVersion.next(path, 1)

        create_file(
          Path.join(path, version <> @suffix),
          RetentionRunProvenanceMigration.migration_content()
        )

        Mix.shell().info("Run `mix ecto.migrate` to add the columns.")

      file ->
        Mix.shell().info(
          "A retention run provenance migration already exists: #{file}. " <>
            "Nothing written; run `mix ecto.migrate` if it has not been applied yet."
        )
    end
  end

  defp existing_migration(path) do
    [path, "**", "*#{@suffix}"] |> Path.join() |> Path.wildcard() |> Enum.sort() |> List.first()
  end
end
