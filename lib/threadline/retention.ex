defmodule Threadline.Retention do
  @moduledoc """
  `Threadline.Retention` batches expiry of `AuditChange` rows and optionally
  removes empty `AuditTransaction` rows.

  Requires **`config :threadline, :retention`** with **`enabled: true`** before any
  destructive run (see `Threadline.Retention.Policy`). Callers must pass **`repo:`**
  explicitly, matching the `Threadline` read functions.

  Cutoff is derived from `Threadline.Retention.Policy.cutoff_utc_datetime_usec!/0`
  unless you pass **`cutoff:`** (UTC `DateTime`, microsecond) for a stricter window
  than policy alone (operators only — must be **older** than the policy cutoff).
  """

  require Logger

  import Ecto.Query

  alias Threadline.Capture.{AuditChange, AuditTransaction}
  alias Threadline.Governance.RetentionRun
  alias Threadline.Retention.Policy
  alias Threadline.StorageSchema

  @accepted_run_id_key {__MODULE__, :accepted_run_id}

  @typedoc "Accumulator returned by `purge/1` on success (counts are cumulative)."
  @type purge_result :: %{
          deleted_changes: non_neg_integer(),
          deleted_transactions: non_neg_integer(),
          batches_run: non_neg_integer(),
          dry_run: boolean()
        }

  @typedoc "An option accepted by `purge/1`."
  @type purge_opt ::
          Threadline.repo_opt()
          | Threadline.storage_schema_opt()
          | {:batch_size, pos_integer()}
          | {:max_batches, pos_integer()}
          | {:dry_run, boolean()}
          | {:sleep_ms, non_neg_integer()}
          | {:cutoff, DateTime.t()}

  @doc """
  Returns `purge_result()` after deleting expired `AuditChange` rows, or
  `{:error, :disabled}` when retention is disabled. Raises `ArgumentError` for
  invalid policy or a cutoff newer than the policy cutoff; repository errors
  are reraised.

  The cutoff comes from `Threadline.Retention.Policy`; an explicit cutoff must
  be older than or equal to that policy cutoff.

  ## Options

  - `:repo` — `Ecto.Repo` module. Required.
  - `:storage_schema` — string. Optional. Selects the Threadline storage schema.
  - `:batch_size` — positive integer. Defaults to `500`; maximum rows per delete pass.
  - `:max_batches` — positive integer. Defaults to `10_000`; maximum change batches plus orphan draining.
  - `:dry_run` — boolean. Defaults to `false`; when true, no deletes and returns counts of rows that **would**
    match delete predicates (`:deleted_changes` / `:deleted_transactions` are
    those counts, `:batches_run` is `0`). The preview assumes the run completes;
    a run cut short by `:max_batches` deletes fewer. **`:batch_size` and
    `:max_batches` are ignored in dry-run mode** — the preview is a single
    full-table count, not a batched simulation, so passing either alongside
    `dry_run: true` has no effect on the returned counts.
  - `:sleep_ms` — non-negative integer. Defaults to `50`; delay between delete batches.
  - `:cutoff` — UTC `DateTime`. Optional. Must be at or before the policy cutoff.

  Other option keys are ignored.

  ## Returns

  - `purge_result()` — cumulative deletion counts and whether the run was a dry run.
  - `{:error, :disabled}` — the retention policy does not have `enabled: true`.
  - Raises `ArgumentError` for invalid policy or a cutoff newer than the policy cutoff; repository errors are reraised.
  """
  @spec purge([purge_opt()]) :: purge_result() | {:error, :disabled}
  def purge(opts) when is_list(opts) do
    repo = Keyword.fetch!(opts, :repo)
    batch_size = Keyword.get(opts, :batch_size, 500)
    max_batches = Keyword.get(opts, :max_batches, 10_000)
    dry_run? = Keyword.get(opts, :dry_run, false)
    sleep_ms = Keyword.get(opts, :sleep_ms, 50)
    storage_opts = StorageSchema.repo_opts(opts)

    retention_kw = Application.get_env(:threadline, :retention) || []

    policy =
      try do
        Policy.resolve!(retention_kw)
      rescue
        exception ->
          mark_accepted_run_failed(repo, storage_opts, "invalid_policy")
          reraise exception, __STACKTRACE__
      end

    if policy.enabled != true do
      mark_accepted_run_failed(repo, storage_opts, "disabled")
      {:error, :disabled}
    else
      policy_cutoff = Policy.cutoff_utc_datetime_usec!()

      cutoff =
        try do
          resolve_cutoff(Keyword.get(opts, :cutoff), policy_cutoff)
        rescue
          exception ->
            mark_accepted_run_failed(repo, storage_opts, "invalid_policy")
            reraise exception, __STACKTRACE__
        end

      span_dry_run? = dry_run? not in [false, nil]

      Threadline.Telemetry.purge_span(span_dry_run?, fn ->
        run_purge(dry_run?, repo, cutoff, batch_size, max_batches, policy, sleep_ms, storage_opts)
      end)
    end
  end

  defp run_purge(dry_run?, repo, cutoff, batch_size, max_batches, policy, sleep_ms, storage_opts) do
    if dry_run? do
      dry_run_result(repo, cutoff, policy, storage_opts)
    else
      run_with_tracking(
        repo,
        cutoff,
        batch_size,
        max_batches,
        policy.delete_empty_transactions,
        sleep_ms,
        storage_opts
      )
    end
  end

  defp run_with_tracking(
         repo,
         cutoff,
         batch_size,
         max_batches,
         delete_empty?,
         sleep_ms,
         storage_opts
       ) do
    started_at = DateTime.utc_now(:microsecond)

    run_record = accepted_run(repo, storage_opts, started_at, cutoff)
    previous_run_id = Process.put(@accepted_run_id_key, run_record.id)

    try do
      result =
        purge_loop(repo, cutoff, batch_size, max_batches, delete_empty?, sleep_ms, storage_opts)

      completed_at = DateTime.utc_now(:microsecond)
      duration_ms = DateTime.diff(completed_at, started_at, :millisecond)

      repo.update!(
        RetentionRun.changeset(run_record, %{
          status: "completed",
          deleted_count: result.deleted_changes + result.deleted_transactions,
          duration_ms: duration_ms,
          completed_at: completed_at
        }),
        storage_opts
      )

      result
    rescue
      exception ->
        persist_failed_run(repo, storage_opts, run_record.id, started_at, exception)
        reraise exception, __STACKTRACE__
    catch
      kind, reason ->
        persist_failed_run(repo, storage_opts, run_record.id, started_at, reason)
        :erlang.raise(kind, reason, __STACKTRACE__)
    after
      restore_run_id(previous_run_id)
    end
  end

  defp accepted_run(repo, storage_opts, started_at, cutoff) do
    case Process.get(@accepted_run_id_key) do
      nil ->
        repo.insert!(
          RetentionRun.changeset(%RetentionRun{}, %{
            status: "running",
            started_at: started_at,
            deleted_count: 0,
            origin: "manual",
            cutoff_at: cutoff
          }),
          storage_opts
        )

      run_id ->
        run = repo.get!(RetentionRun, run_id, storage_opts)

        repo.update!(
          RetentionRun.changeset(run, %{
            status: "running",
            started_at: started_at,
            deleted_count: 0,
            error_message: nil,
            cutoff_at: cutoff
          }),
          storage_opts
        )
    end
  end

  defp mark_accepted_run_failed(repo, storage_opts, category) do
    case Process.get(@accepted_run_id_key) do
      nil ->
        :ok

      run_id ->
        completed_at = DateTime.utc_now(:microsecond)
        run = repo.get!(RetentionRun, run_id, storage_opts)

        repo.update!(
          RetentionRun.changeset(run, %{
            status: "failed",
            deleted_count: 0,
            duration_ms: 0,
            error_message: category,
            completed_at: completed_at
          }),
          storage_opts
        )
    end
  end

  defp persist_failed_run(repo, storage_opts, run_id, started_at, _failure) do
    completed_at = DateTime.utc_now(:microsecond)
    duration_ms = DateTime.diff(completed_at, started_at, :millisecond)
    run = repo.get!(RetentionRun, run_id, storage_opts)

    repo.update!(
      RetentionRun.changeset(run, %{
        status: "failed",
        duration_ms: duration_ms,
        error_message: "prune_error",
        completed_at: completed_at
      }),
      storage_opts
    )
  rescue
    tracking_error ->
      Logger.error("threadline retention failure could not be persisted",
        reason: inspect(tracking_error.__struct__)
      )
  end

  defp restore_run_id(nil), do: Process.delete(@accepted_run_id_key)
  defp restore_run_id(value), do: Process.put(@accepted_run_id_key, value)

  defp resolve_cutoff(nil, policy_cutoff), do: policy_cutoff

  defp resolve_cutoff(%DateTime{} = requested, policy_cutoff) do
    if DateTime.compare(requested, policy_cutoff) == :gt do
      raise ArgumentError,
            "retention: optional :cutoff must be at or before the policy cutoff (stricter retention only), got a newer timestamp"
    end

    requested
  end

  defp dry_run_result(repo, cutoff, policy, storage_opts) do
    eligible_changes =
      repo.one(
        from(ac in AuditChange, where: ac.captured_at < ^cutoff, select: count(ac.id)),
        storage_opts
      )

    eligible_txns =
      if policy.delete_empty_transactions do
        repo.one(
          from(at in AuditTransaction,
            as: :audit_transaction,
            where:
              not exists(
                from(c in AuditChange,
                  where:
                    c.transaction_id == parent_as(:audit_transaction).id and
                      c.captured_at >= ^cutoff,
                  select: 1
                )
              ),
            select: count(at.id)
          ),
          storage_opts
        )
      else
        0
      end

    %{
      deleted_changes: eligible_changes,
      deleted_transactions: eligible_txns,
      batches_run: 0,
      dry_run: true
    }
  end

  defp purge_loop(repo, cutoff, batch_size, max_batches, delete_empty?, sleep_ms, storage_opts) do
    {total_changes, total_txns, batches} =
      Enum.reduce_while(1..max_batches, {0, 0, 0}, fn idx, {tc, tt, _} ->
        step_started_at = System.monotonic_time()
        n1 = delete_change_batch(repo, cutoff, batch_size, storage_opts)
        tc = tc + n1
        checkpoint_progress(repo, storage_opts, tc + tt)

        n2 =
          if delete_empty? do
            drain_orphan_batches(repo, batch_size, storage_opts, tc + tt)
          else
            0
          end

        Threadline.Telemetry.emit_batch_purged(n1, n2, step_started_at)

        tt = tt + n2

        Logger.info("threadline retention purge batch",
          deleted_changes: n1,
          deleted_transactions: n2,
          batch: idx,
          total_changes: tc,
          total_transactions: tt
        )

        cond do
          n1 == 0 and n2 == 0 ->
            {:halt, {tc, tt, idx}}

          sleep_ms > 0 ->
            Process.sleep(sleep_ms)
            {:cont, {tc, tt, idx}}

          true ->
            {:cont, {tc, tt, idx}}
        end
      end)

    %{
      deleted_changes: total_changes,
      deleted_transactions: total_txns,
      batches_run: batches,
      dry_run: false
    }
  end

  defp delete_change_batch(repo, cutoff, batch_size, storage_opts) do
    subq =
      from(ac in AuditChange,
        where: ac.captured_at < ^cutoff,
        select: ac.id,
        limit: ^batch_size
      )

    {n, _} =
      repo.delete_all(
        from(ac in AuditChange,
          where: ac.id in subquery(subq)
        ),
        storage_opts
      )

    n
  end

  defp drain_orphan_batches(repo, batch_size, storage_opts, completed_count) do
    drain_orphans(0, repo, batch_size, storage_opts, completed_count)
  end

  defp drain_orphans(acc, repo, batch_size, storage_opts, completed_count) do
    subq =
      from(at in AuditTransaction,
        as: :audit_transaction,
        where:
          not exists(
            from(c in AuditChange,
              where: c.transaction_id == parent_as(:audit_transaction).id,
              select: 1
            )
          ),
        select: at.id,
        limit: ^batch_size
      )

    case repo.delete_all(
           from(at in AuditTransaction, where: at.id in subquery(subq)),
           storage_opts
         ) do
      {0, _} ->
        acc

      {n, _} ->
        checkpoint_progress(repo, storage_opts, completed_count + acc + n)
        drain_orphans(acc + n, repo, batch_size, storage_opts, completed_count)
    end
  end

  defp checkpoint_progress(repo, storage_opts, deleted_count) do
    case Process.get(@accepted_run_id_key) do
      nil ->
        :ok

      run_id ->
        now = DateTime.utc_now() |> DateTime.truncate(:second)

        repo.update_all(
          from(r in RetentionRun, where: r.id == ^run_id and r.status == "running"),
          [set: [deleted_count: deleted_count, updated_at: now]],
          storage_opts
        )

        :ok
    end
  end
end
