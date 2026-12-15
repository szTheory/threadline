defmodule Threadline.Governance.RetentionRun do
  @moduledoc false

  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "threadline_retention_runs" do
    field(:status, :string)
    field(:deleted_count, :integer)
    field(:duration_ms, :integer)
    field(:error_message, :string)
    field(:started_at, :utc_datetime_usec)
    field(:completed_at, :utc_datetime_usec)
    # "scheduled" (the pruner's timer) or "manual" (an administrator, the mix task
    # or a direct call). nil on runs recorded before this was tracked.
    field(:origin, :string)
    # Audit changes captured before this instant were eligible for deletion.
    field(:cutoff_at, :utc_datetime_usec)
    # Who confirmed a manual cleanup in the operator surface. nil for scheduled
    # runs, direct calls and runs recorded before this was tracked.
    field(:actor_ref, Threadline.Semantics.ActorRef)

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(run \\ %__MODULE__{}, attrs) do
    run
    |> cast(attrs, [
      :status,
      :deleted_count,
      :duration_ms,
      :error_message,
      :started_at,
      :completed_at,
      :origin,
      :cutoff_at,
      :actor_ref
    ])
    |> validate_required([:status])
    |> validate_inclusion(:origin, ["scheduled", "manual"])
  end
end
