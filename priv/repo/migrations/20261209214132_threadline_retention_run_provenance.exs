defmodule ThreadlineRetentionRunProvenance do
  use Ecto.Migration

  # `origin` is "scheduled" or "manual"; `cutoff_at` is the instant before
  # which the run deleted audit changes; `actor_ref` is who confirmed a
  # manual cleanup in the operator surface. All stay NULL for earlier runs.
  def up do
    execute("""
    ALTER TABLE "threadline"."threadline_retention_runs"
      ADD COLUMN IF NOT EXISTS origin text,
      ADD COLUMN IF NOT EXISTS cutoff_at timestamptz,
      ADD COLUMN IF NOT EXISTS actor_ref jsonb
    """)
  end

  def down do
    execute("""
    ALTER TABLE "threadline"."threadline_retention_runs"
      DROP COLUMN IF EXISTS origin,
      DROP COLUMN IF EXISTS cutoff_at,
      DROP COLUMN IF EXISTS actor_ref
    """)
  end
end
