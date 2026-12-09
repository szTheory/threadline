defmodule ThreadlineRetentionRunProvenance do
  use Ecto.Migration

  # `origin` is "scheduled" or "manual"; `cutoff_at` is the instant before
  # which the run deleted audit changes. Both stay NULL for earlier runs.
  def up do
    execute("""
    ALTER TABLE "threadline"."threadline_retention_runs"
      ADD COLUMN IF NOT EXISTS origin text,
      ADD COLUMN IF NOT EXISTS cutoff_at timestamptz
    """)
  end

  def down do
    execute("""
    ALTER TABLE "threadline"."threadline_retention_runs"
      DROP COLUMN IF EXISTS origin,
      DROP COLUMN IF EXISTS cutoff_at
    """)
  end
end
