defmodule Threadline.Governance.RetentionRunProvenanceMigration do
  @moduledoc false

  alias Threadline.StorageSchema

  # Adds the provenance columns (origin, cutoff_at, actor_ref) to `threadline_retention_runs`. It is its own
  # migration (not an edit to the governance one) because adopters have already
  # run that one. `IF NOT EXISTS` makes it safe on a fresh install and on a
  # rerun. Runs recorded before this migration keep NULL in both columns.

  @doc """
  Returns the migration content, with the storage schema frozen at generation time.
  """
  def migration_content do
    table = StorageSchema.table("threadline_retention_runs")

    """
    defmodule ThreadlineRetentionRunProvenance do
      use Ecto.Migration

      # `origin` is "scheduled" or "manual"; `cutoff_at` is the instant before
      # which the run deleted audit changes; `actor_ref` is who confirmed a
      # manual cleanup in the operator surface. All stay NULL for earlier runs.
      def up do
        execute(\"\"\"
        ALTER TABLE #{table}
          ADD COLUMN IF NOT EXISTS origin text,
          ADD COLUMN IF NOT EXISTS cutoff_at timestamptz,
          ADD COLUMN IF NOT EXISTS actor_ref jsonb
        \"\"\")
      end

      def down do
        execute(\"\"\"
        ALTER TABLE #{table}
          DROP COLUMN IF EXISTS origin,
          DROP COLUMN IF EXISTS cutoff_at,
          DROP COLUMN IF EXISTS actor_ref
        \"\"\")
      end
    end
    """
  end
end
