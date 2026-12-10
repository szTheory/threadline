defmodule Threadline.Retention.Pruner do
  @moduledoc false

  use GenServer
  require Logger
  import Ecto.Query

  alias Ecto.Adapters.SQL
  alias Threadline.Governance.RetentionRun
  alias Threadline.Retention.Policy
  alias Threadline.StorageSchema

  @lock_key :erlang.phash2("threadline_retention_pruner")
  @acceptance_lock_prefix :erlang.phash2("threadline_retention_acceptance")
  @default_interval_ms :timer.minutes(60)
  @default_sleep_ms 50
  @lock_retry_ms 100
  @run_id_key {Threadline.Retention, :accepted_run_id}

  @doc """
  Starts the pruner GenServer.

  ## Options
  - `:repo` (required) - The Ecto.Repo to use for DB operations.
  - `:interval_ms` (optional) - Time between pruning attempts (default: 60 minutes).
  - `:sleep_ms` (optional) - Sleep time between batches to yield DB locks (default: 50 ms).
  """
  def start_link(opts) do
    GenServer.start_link(__MODULE__, opts, name: __MODULE__)
  end

  @doc """
  Triggers an immediate prune on the supervised runtime path.
  """
  def trigger do
    case Process.whereis(__MODULE__) do
      nil ->
        {:error, :not_started}

      pid ->
        try do
          GenServer.call(pid, :prune)
        catch
          :exit, {:noproc, _} -> {:error, :not_started}
        end
    end
  end

  @doc false
  def target_snapshot do
    case Process.whereis(__MODULE__) do
      nil -> {:error, :not_started}
      pid -> call_target(pid, :target_snapshot)
    end
  end

  @doc false
  # Read-only: how often the supervised pruner runs and when it next runs, for the
  # operator surface. The next time is for this process and resets when it restarts.
  def schedule_snapshot do
    case Process.whereis(__MODULE__) do
      nil -> {:error, :not_started}
      pid -> call_target(pid, :schedule_snapshot)
    end
  end

  @doc false
  # `actor:` is the operator who confirmed the cleanup; the run row keeps it.
  def trigger_if_target(target, opts \\ [])

  def trigger_if_target(%{pid: pid} = target, opts) when is_pid(pid),
    do: call_target(pid, {:prune_if_target, target, Keyword.get(opts, :actor)})

  def trigger_if_target(_target, _opts), do: {:error, :unavailable}

  defp call_target(pid, message) do
    GenServer.call(pid, message)
  catch
    :exit, {:noproc, _reason} ->
      {:error, :unavailable}

    :exit, _reason ->
      # Losing acknowledgement does not retract a message from the original
      # worker or prove that its acceptance transaction did not commit.
      case message do
        {:prune_if_target, _target, _actor} -> {:error, :acceptance_unknown}
        _ -> {:error, :unavailable}
      end
  end

  defp target(state) do
    %{
      pid: self(),
      repo: state.repo,
      storage_schema: state.storage_schema,
      sleep_ms: state.sleep_ms
    }
  end

  @doc """
  Returns whether the named pruner runtime is currently available.
  """
  def started? do
    Process.whereis(__MODULE__) != nil
  end

  @impl true
  def init(opts) do
    repo = Keyword.fetch!(opts, :repo)
    interval_ms = Keyword.get(opts, :interval_ms, @default_interval_ms)
    sleep_ms = Keyword.get(opts, :sleep_ms, @default_sleep_ms)
    storage_schema = StorageSchema.get(opts)
    storage_opts = StorageSchema.repo_opts(storage_schema: storage_schema)

    # Clean up abandoned accepted runs (e.g. from node crashes).
    cutoff = DateTime.utc_now() |> DateTime.add(-24, :hour) |> DateTime.truncate(:microsecond)

    from(r in RetentionRun,
      where:
        (r.status == "running" and r.started_at < ^cutoff) or
          (r.status == "queued" and r.inserted_at < ^cutoff)
    )
    |> repo.update_all(
      [
        set: [
          status: "failed",
          error_message: "Abandoned",
          completed_at: DateTime.utc_now(:microsecond),
          updated_at: DateTime.utc_now() |> DateTime.truncate(:second)
        ]
      ],
      storage_opts
    )

    schedule_next(interval_ms)

    {:ok,
     %{
       repo: repo,
       interval_ms: interval_ms,
       next_run_at: next_run_at(interval_ms),
       sleep_ms: sleep_ms,
       storage_schema: storage_schema,
       storage_opts: storage_opts,
       task_start: &Task.start/1
     }}
  end

  @impl true
  def handle_call(:target_snapshot, _from, state), do: {:reply, {:ok, target(state)}, state}

  def handle_call(:schedule_snapshot, _from, state),
    do: {:reply, {:ok, %{interval_ms: state.interval_ms, next_run_at: state.next_run_at}}, state}

  def handle_call({:prune_if_target, expected, actor}, _from, state) do
    reply =
      if expected == target(state),
        do: accept_or_coalesce(state, "manual", actor),
        else: {:error, :unavailable}

    {:reply, reply, state}
  end

  @impl true
  def handle_call(:prune, _from, state) do
    reply =
      case accept_or_coalesce(state, "manual") do
        {:ok, :already_active} -> :ok
        other -> other
      end

    {:reply, reply, state}
  end

  @impl true
  def handle_info(:run_purge, state) do
    # A scheduled tick while retention is turned off would only record a failed
    # "disabled" run every interval. An invalid policy still runs so that failure
    # is recorded where the operator can see it.
    _ = if not retention_turned_off?(), do: accept_or_coalesce(state, "scheduled")

    schedule_next(state.interval_ms)
    {:noreply, %{state | next_run_at: next_run_at(state.interval_ms)}}
  end

  def handle_info({:execute, run_id}, state) do
    %{
      repo: repo,
      sleep_ms: sleep_ms,
      storage_schema: storage_schema,
      storage_opts: storage_opts,
      task_start: task_start
    } = state

    case task_start.(fn ->
           execute_when_lock_available(repo, run_id, sleep_ms, storage_schema, storage_opts)
         end) do
      {:ok, _pid} ->
        :ok

      {:error, reason} ->
        Logger.warning("threadline retention worker could not start", reason: inspect(reason))
        mark_worker_start_failed(repo, run_id, storage_opts)
    end

    {:noreply, state}
  end

  defp accept_or_coalesce(state, origin, actor \\ nil) do
    %{repo: repo, storage_schema: storage_schema, storage_opts: storage_opts} = state

    result =
      repo.transaction(
        fn ->
          _ =
            SQL.query!(repo, "SELECT pg_advisory_xact_lock($1)", [
              acceptance_lock_key(storage_schema)
            ])

          active =
            repo.one(
              from(r in RetentionRun,
                where: r.status in ["queued", "running"],
                order_by: [desc: r.inserted_at],
                limit: 1
              ),
              storage_opts
            )

          case active do
            %RetentionRun{} = run ->
              {:active, run}

            nil ->
              run =
                repo.insert!(
                  RetentionRun.changeset(%RetentionRun{}, %{
                    status: "queued",
                    deleted_count: 0,
                    origin: origin,
                    actor_ref: actor
                  }),
                  storage_opts
                )

              {:created, run}
          end
        end,
        storage_opts
      )

    case result do
      {:ok, {:created, run}} ->
        send(self(), {:execute, run.id})
        :ok

      {:ok, {:active, _run}} ->
        {:ok, :already_active}

      {:error, _reason} ->
        {:error, :unavailable}
    end
  rescue
    exception ->
      Logger.warning("threadline retention acceptance failed",
        reason: inspect(exception.__struct__)
      )

      {:error, :unavailable}
  end

  defp retention_turned_off? do
    match?(
      %Policy{enabled: false},
      Policy.resolve!(Application.get_env(:threadline, :retention) || [])
    )
  rescue
    _error -> false
  end

  defp execute_when_lock_available(repo, run_id, sleep_ms, storage_schema, storage_opts) do
    acquired? =
      repo.checkout(fn ->
        if acquire_lock(repo) do
          previous_run_id = Process.put(@run_id_key, run_id)

          _ =
            try do
              _ =
                Threadline.Retention.purge(
                  repo: repo,
                  sleep_ms: sleep_ms,
                  storage_schema: storage_schema
                )
            rescue
              _exception ->
                Logger.warning("threadline retention run failed")
            catch
              _kind, _reason ->
                Logger.warning("threadline retention run failed")
            after
              restore_run_id(previous_run_id)
              release_lock(repo)
            end

          true
        else
          false
        end
      end)

    if acquired? == false do
      Logger.debug("threadline_retention_pruner lock held elsewhere, waiting")
      Process.sleep(@lock_retry_ms)
      execute_when_lock_available(repo, run_id, sleep_ms, storage_schema, storage_opts)
    end
  end

  defp mark_worker_start_failed(repo, run_id, storage_opts) do
    completed_at = DateTime.utc_now(:microsecond)
    updated_at = DateTime.utc_now() |> DateTime.truncate(:second)

    result =
      from(r in RetentionRun, where: r.id == ^run_id and r.status == "queued")
      |> repo.update_all(
        [
          set: [
            status: "failed",
            deleted_count: 0,
            duration_ms: 0,
            error_message: "prune_error",
            completed_at: completed_at,
            updated_at: updated_at
          ]
        ],
        storage_opts
      )

    case result do
      {1, _} ->
        :ok

      {0, _} ->
        Logger.warning("threadline retention worker start failure did not find a queued run")
    end
  rescue
    exception ->
      Logger.error("threadline retention worker failure could not be persisted",
        reason: inspect(exception.__struct__)
      )
  end

  defp restore_run_id(nil), do: Process.delete(@run_id_key)
  defp restore_run_id(value), do: Process.put(@run_id_key, value)

  defp acceptance_lock_key(storage_schema) do
    :erlang.phash2({@acceptance_lock_prefix, storage_schema})
  end

  defp next_run_at(interval_ms) do
    DateTime.utc_now() |> DateTime.add(interval_ms, :millisecond) |> DateTime.truncate(:second)
  end

  defp schedule_next(interval_ms) do
    Process.send_after(self(), :run_purge, interval_ms)
  end

  defp acquire_lock(repo) do
    %{rows: [[acquired]]} =
      SQL.query!(repo, "SELECT pg_try_advisory_lock($1)", [@lock_key])

    acquired
  end

  defp release_lock(repo) do
    SQL.query!(repo, "SELECT pg_advisory_unlock($1)", [@lock_key])
  end
end
