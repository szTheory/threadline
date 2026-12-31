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
          [
            {not is_nil(run.completed_at), "an end time"},
            {is_integer(run.duration_ms), "a duration"},
            {run.error_message == "prune_error", ~s(the error code "prune_error")},
            {in_order?(run.started_at, run.completed_at), "an end after its start"},
            {is_integer(run.deleted_count), "a deletion count"},
            {duration_matches?(run), "a duration that matches its start and end"}
          ]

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
            {is_nil(job.error_message), "no error"}
          ]

        "failed" ->
          [
            # `mark_failed` records why, never a completion time.
            {is_nil(job.completed_at), "no completion time"},
            {is_binary(job.error_message), "an error"}
          ]

        _other ->
          [{false, "a status the library writes: #{Enum.join(@job_statuses, ", ")}"}]
      end

    broken("export", job, rules)
  end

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
