defmodule ThreadlinePhoenix.RecordCoherence do
  @moduledoc """
  What a cleanup or export record looks like when the library wrote it.

  The writers are the source of truth: `Threadline.Retention.Pruner` and
  `Threadline.Retention` for cleanups, `Threadline.Export.Orchestrator` for exports.
  """

  @run_statuses ~w(queued running completed failed)
  @job_statuses ~w(pending running completed failed)

  def run_statuses, do: @run_statuses
  def job_statuses, do: @job_statuses

  @doc "The rules a cleanup record breaks, as sentences. Empty when it breaks none."
  def run_problems(run) do
    rules =
      case run.status do
        "queued" ->
          [
            {run.deleted_count == 0, "a deletion count of 0"},
            {run.origin in ~w(scheduled manual), "an origin"},
            {is_nil(run.started_at), "no start time"},
            {is_nil(run.completed_at), "no end time"},
            {is_nil(run.duration_ms), "no duration"},
            {is_nil(run.cutoff_at), "no cutoff, which is set when a run starts"},
            {is_nil(run.error_message), "no error"}
          ]

        "running" ->
          [
            {not is_nil(run.started_at), "a start time"},
            {is_nil(run.completed_at), "no end time"},
            {is_nil(run.error_message), "no error"}
          ]

        "completed" ->
          [
            {not is_nil(run.started_at), "a start time"},
            {not is_nil(run.completed_at), "an end time"},
            {in_order?(run.started_at, run.completed_at), "an end after its start"},
            {is_integer(run.deleted_count), "a deletion count"},
            {duration_matches?(run), "a duration that matches its start and end"},
            {is_nil(run.error_message), "no error"}
          ]

        "failed" ->
          failed_rules(run)

        _other ->
          [{false, "a status the library writes: #{Enum.join(@run_statuses, ", ")}"}]
      end

    broken("cleanup", run, rules)
  end

  @doc "The rules an export record breaks, as sentences. Empty when it breaks none."
  def job_problems(job) do
    rules =
      case job.status do
        "pending" ->
          [
            {is_nil(job.started_at), "no start time"},
            {is_nil(job.completed_at), "no end time"},
            {is_nil(job.file_path), "no file"},
            {is_nil(job.error_message), "no error"}
          ]

        "running" ->
          [
            {not is_nil(job.started_at), "a start time"},
            {is_nil(job.completed_at), "no end time"},
            {is_nil(job.error_message), "no error"}
          ]

        "completed" ->
          [
            {not is_nil(job.started_at), "a start time"},
            {not is_nil(job.completed_at), "an end time"},
            {in_order?(job.started_at, job.completed_at), "an end after its start"},
            {is_nil(job.error_message), "no error"},
            expiry_rule(job)
          ]

        "failed" ->
          [
            # `mark_failed` records why, never a completion time.
            {is_nil(job.completed_at), "no completion time"},
            {is_binary(job.error_message), "an error"},
            expiry_rule(job)
          ]

        _other ->
          [{false, "a status the library writes: #{Enum.join(@job_statuses, ", ")}"}]
      end

    broken("export", job, rules)
  end

  # Every writer of a finished export also writes when it is cleared away:
  # `mark_completed`, `mark_failed`, the cleanup task and the Exports page.
  defp expiry_rule(job),
    do:
      {match?(%DateTime{}, job.expires_at),
       "an expiry, which every writer of a finished one sets"}

  # A failed run is written in one of four ways, told apart by its error code.
  #
  #   prune_error              `Retention.persist_failed_run`, after it started,
  #                            and the Pruner's `mark_worker_start_failed`, for a
  #                            run that never did
  #   invalid_policy, disabled `Retention.mark_accepted_run_failed`, which refuses
  #                            a queued run before it starts
  #   Abandoned                the Pruner's start-up sweep of runs that have been
  #                            running or queued for more than a day
  defp failed_rules(%{error_message: "prune_error"} = run) do
    rules = [
      {not is_nil(run.completed_at), "an end time"},
      {is_integer(run.duration_ms), "a duration"},
      {in_order?(run.started_at, run.completed_at), "an end after its start"},
      {is_integer(run.deleted_count), "a deletion count"},
      {duration_matches?(run), "a duration that matches its start and end"}
    ]

    if run.started_at, do: rules, else: rules ++ never_started(run) ++ took_no_time(run)
  end

  defp failed_rules(%{error_message: code} = run) when code in ~w(invalid_policy disabled) do
    [
      {is_nil(run.started_at), "no start time, as it is refused before it starts"},
      {not is_nil(run.completed_at), "an end time"}
    ] ++ never_started(run) ++ took_no_time(run)
  end

  defp failed_rules(%{error_message: "Abandoned"} = run) do
    swept = [
      {not is_nil(run.completed_at), "an end time"},
      {is_nil(run.duration_ms), "no duration, which the sweep does not record"}
    ]

    if run.started_at do
      swept ++
        [
          {is_integer(run.deleted_count), "a deletion count"},
          {not is_nil(run.cutoff_at), "a cutoff, which is set when a run starts"},
          {a_day_apart?(run.started_at, run.completed_at), "an end a day or more after its start"}
        ]
    else
      swept ++
        never_started(run) ++
        [{a_day_apart?(run.inserted_at, run.completed_at), "an end a day or more after queuing"}]
    end
  end

  defp failed_rules(_run),
    do: [{false, "an error code the library writes for a failed cleanup"}]

  defp never_started(run) do
    [
      {run.deleted_count == 0, "a deletion count of 0, as it never started"},
      {is_nil(run.cutoff_at), "no cutoff, which is set when a run starts"}
    ]
  end

  defp took_no_time(run), do: [{run.duration_ms == 0, "a duration of 0, as it never started"}]

  defp a_day_apart?(%DateTime{} = from, %DateTime{} = to), do: DateTime.diff(to, from) >= 86_400
  defp a_day_apart?(_from, _to), do: false

  defp broken(kind, record, rules) do
    for {false, rule} <- rules do
      "#{kind} #{record.id} (#{record.status}) needs #{rule}"
    end
  end

  defp duration_matches?(%{started_at: %DateTime{} = from, completed_at: %DateTime{} = to} = run),
    do: run.duration_ms == DateTime.diff(to, from, :millisecond)

  defp duration_matches?(_run), do: true

  defp in_order?(%DateTime{} = from, %DateTime{} = to), do: DateTime.compare(from, to) != :gt
  defp in_order?(_from, _to), do: true
end
