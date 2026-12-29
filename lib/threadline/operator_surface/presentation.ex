defmodule Threadline.OperatorSurface.Presentation do
  @moduledoc false

  @month_names ~w(Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec)

  @spec human_time(DateTime.t() | nil, keyword()) :: String.t()
  def human_time(value, opts \\ [])
  def human_time(nil, opts), do: Keyword.get(opts, :empty, "Not recorded")

  def human_time(%DateTime{} = dt, opts) do
    now = Keyword.get_lazy(opts, :now, &DateTime.utc_now/0)
    dt = DateTime.shift_zone!(dt, "Etc/UTC")

    date_label =
      cond do
        Date.compare(DateTime.to_date(dt), DateTime.to_date(now)) == :eq ->
          "Today"

        dt.year == now.year ->
          "#{month_name(dt.month)} #{dt.day}"

        true ->
          "#{month_name(dt.month)} #{dt.day}, #{dt.year}"
      end

    "#{date_label}, #{clock(dt)} UTC"
  end

  @spec exact_time(DateTime.t() | nil) :: String.t()
  def exact_time(nil), do: ""
  def exact_time(%DateTime{} = dt), do: DateTime.to_iso8601(dt)

  @spec checked_label(DateTime.t() | nil) :: String.t()
  @doc """
  Plain-language label for a whole-second duration, such as `90 days` or `36 hours`.
  Uses the largest unit that divides the duration exactly.
  """
  def duration_label(seconds) when is_integer(seconds) and seconds > 0 do
    cond do
      rem(seconds, 86_400) == 0 -> pluralize(div(seconds, 86_400), "day")
      rem(seconds, 3_600) == 0 -> pluralize(div(seconds, 3_600), "hour")
      rem(seconds, 60) == 0 -> pluralize(div(seconds, 60), "minute")
      true -> pluralize(seconds, "second")
    end
  end

  def duration_label(_seconds), do: nil

  @doc """
  Reads a recurring interval for "every ..." copy: `"hour"`, `"15 minutes"`.
  """
  @spec interval_label(term()) :: String.t() | nil
  def interval_label(seconds) when is_integer(seconds) and seconds > 0 do
    case duration_label(seconds) do
      "1 " <> unit -> unit
      label -> label
    end
  end

  def interval_label(_seconds), do: nil

  defp pluralize(1, unit), do: "1 #{unit}"
  defp pluralize(count, unit), do: "#{count} #{unit}s"

  def checked_label(nil), do: "Not checked yet"

  def checked_label(%DateTime{} = ts) do
    seconds = max(DateTime.diff(DateTime.utc_now(), ts, :second), 0)

    cond do
      seconds < 5 -> "Checked just now"
      seconds < 60 -> "Checked #{seconds}s ago"
      seconds < 3_600 -> "Checked #{div(seconds, 60)}m ago"
      seconds < 86_400 -> "Checked #{div(seconds, 3_600)}h ago"
      true -> "Checked #{human_time(ts)}"
    end
  end

  @spec short_id(term(), pos_integer()) :: String.t()
  def short_id(value, max_length \\ 12) do
    value = to_string(value || "")

    if String.length(value) <= max_length do
      value
    else
      String.slice(value, 0, max_length)
    end
  end

  @spec truncate_middle(term(), pos_integer()) :: String.t()
  @spec truncate_middle(term(), pos_integer(), keyword()) :: String.t()
  def truncate_middle(value, max_length \\ 34, opts \\ []) do
    value = to_string(value || "")

    if String.length(value) <= max_length do
      value
    else
      # Preserve the established default split when :tail_min is absent.
      default_keep = max(div(max_length - 3, 2), 4)
      tail_min = Keyword.get(opts, :tail_min)

      # When :tail_min is requested, guarantee at least that many trailing chars
      # of the ORIGINAL value survive verbatim (the forensic discriminating tail).
      tail = if tail_min, do: max(default_keep, tail_min), else: default_keep
      head = default_keep

      String.slice(value, 0, head) <> "..." <> String.slice(value, -tail, tail)
    end
  end

  # The valid per-kind truncation kinds. Listed as literal atoms so they are
  # interned at compile time — UI.Display.ref/1 resolves a kind STRING against this list
  # instead of String.to_existing_atom/1, which would raise for a kind whose atom
  # had not yet been referenced at runtime (e.g. :correlation, :arn, :actor, :email).
  @ref_kinds [:uuid, :correlation, :arn, :actor, :hash, :path, :email, :url, :timestamp, :table]

  @type ref_kind ::
          :uuid
          | :correlation
          | :arn
          | :actor
          | :hash
          | :path
          | :email
          | :url
          | :timestamp
          | :table

  @spec kinds() :: nonempty_list(ref_kind())
  def kinds, do: @ref_kinds

  @spec kind_from_string(String.t() | nil) :: atom() | nil
  def kind_from_string(nil), do: nil

  def kind_from_string(kind) when is_binary(kind) do
    Enum.find(@ref_kinds, fn k -> Atom.to_string(k) == kind end)
  end

  @spec ref(term(), keyword()) :: %{visible: String.t(), title: String.t(), full: String.t()}
  def ref(value, opts \\ []) do
    full = secondary_ref_value(value)

    %{
      visible: truncate_for(full, opts),
      title: full,
      full: full
    }
  end

  # Per-kind truncation rules guarantee the discriminating
  # tail survives; :timestamp is never truncated.
  defp truncate_for(full, opts) do
    case Keyword.get(opts, :kind) do
      :timestamp ->
        full

      :hash ->
        truncate_middle(full, 24, tail_min: 8)

      :table ->
        truncate_middle(full, 30)

      :path ->
        truncate_tail(full, 42)

      :email ->
        truncate_email(full, 42)

      :url ->
        truncate_url(full)

      kind when kind in [:arn, :actor] ->
        truncate_middle(full, 34, tail_min: 12)

      _ ->
        # uuid / correlation / default
        truncate_middle(full, 34, tail_min: 8)
    end
  end

  # Keep the trailing `max` characters (filename / last-segment tail).
  defp truncate_tail(value, max) do
    if String.length(value) <= max do
      value
    else
      "..." <> String.slice(value, -max, max)
    end
  end

  # Truncate the localpart but keep the full domain verbatim.
  defp truncate_email(value, max) do
    case String.split(value, "@", parts: 2) do
      [local, domain] ->
        if String.length(value) <= max do
          value
        else
          budget = max(max - String.length(domain) - 4, 4)
          head = String.slice(local, 0, budget)
          head <> "...@" <> domain
        end

      _ ->
        truncate_middle(value, max, tail_min: 8)
    end
  end

  # Keep scheme+host head and the last path segment tail.
  defp truncate_url(value) do
    case URI.parse(value) do
      %URI{scheme: scheme, host: host} when is_binary(scheme) and is_binary(host) ->
        head = "#{scheme}://#{host}"
        last_segment = value |> String.split("/") |> List.last() |> to_string()

        cond do
          String.length(value) <= 56 ->
            value

          last_segment == "" ->
            truncate_middle(value, 56, tail_min: 8)

          true ->
            head <> "/..." <> last_segment
        end

      _ ->
        truncate_middle(value, 56, tail_min: 8)
    end
  end

  @spec status_modifier(String.t() | atom() | nil) :: String.t()
  def status_modifier(status) do
    case normalize_status(status) do
      status when status in ~w(completed covered proven configured config_matches_deployed) ->
        "tl-chip--success"

      status when status in ~w(failed error uncovered unsupported invalid) ->
        "tl-chip--danger"

      status when status in ~w(drift_detected could_not_introspect stale expired) ->
        "tl-chip--warning"

      status when status in ~w(pending running queued processing inferred_posture) ->
        "tl-chip--info"

      _ ->
        "tl-chip--neutral"
    end
  end

  @status_labels %{
    "inferred_posture" => "Inferred",
    "config_matches_deployed" => "Deployed matches config",
    "could_not_introspect" => "Could not introspect",
    "drift_detected" => "Drift detected",
    "expected_uncovered" => "Expected gap",
    "uncovered" => "Needs capture",
    "covered" => "Captured",
    "completed" => "Completed",
    "failed" => "Failed",
    "pending" => "Queued",
    "running" => "Running",
    "proven" => "Proven",
    "unsupported" => "Unsupported"
  }

  @spec status_label(String.t() | atom() | nil) :: String.t()
  def status_label(status) do
    case normalize_status(status) do
      nil -> "Unknown"
      "" -> "Unknown"
      status -> Map.get_lazy(@status_labels, status, fn -> humanize_status(status) end)
    end
  end

  defp humanize_status(status), do: status |> String.replace("_", " ") |> String.capitalize()

  @spec operation_modifier(String.t() | atom() | nil) :: String.t()
  def operation_modifier(operation) do
    case normalize_operation(operation) do
      "insert" -> "tl-change__op--insert"
      "update" -> "tl-change__op--update"
      "delete" -> "tl-change__op--delete"
      _ -> ""
    end
  end

  @spec operation_label(String.t() | atom() | nil) :: String.t()
  def operation_label(operation) do
    case normalize_operation(operation) do
      nil -> "UNKNOWN"
      "" -> "UNKNOWN"
      operation -> String.upcase(operation)
    end
  end

  @spec query_pairs(map() | nil) :: [{String.t(), String.t()}]
  def query_pairs(nil), do: []

  def query_pairs(params) when is_map(params) do
    params
    |> Enum.map(fn {key, value} -> {to_string(key), to_string(value)} end)
    |> Enum.reject(fn {_key, value} -> value == "" end)
    |> Enum.sort_by(fn {key, _value} -> filter_rank(key) end)
  end

  @spec export_summary(map() | nil) :: String.t()
  def export_summary(params) when is_map(params) do
    scope =
      cond do
        table = params["table"] || params[:table] ->
          String.replace(table, "_", " ")

        correlation = params["correlation_id"] || params[:correlation_id] ->
          truncate_middle(correlation, 36)

        query_pairs(params) == [] ->
          "all changes"

        true ->
          "filtered changes"
      end

    "Timeline export for #{scope}"
  end

  def export_summary(_), do: export_summary(%{})

  @spec export_readiness(map(), keyword()) ::
          :ready | :preparing | :needs_attention | :unavailable
  def export_readiness(job, opts \\ []) when is_map(job) do
    status = job |> Map.get(:status, Map.get(job, "status")) |> normalize_status()
    file_path = Map.get(job, :file_path, Map.get(job, "file_path"))
    expires_at = Map.get(job, :expires_at, Map.get(job, "expires_at"))

    cond do
      status == "completed" and has_file_path?(file_path) and not expired?(expires_at, opts) ->
        :ready

      status in ~w(pending running queued processing) ->
        :preparing

      status in ~w(failed error) ->
        :needs_attention

      true ->
        :unavailable
    end
  end

  @spec export_readiness_title(map(), keyword()) :: String.t()
  def export_readiness_title(job, opts \\ []) do
    case export_readiness(job, opts) do
      :ready -> "Ready to download"
      :preparing -> "Preparing"
      :needs_attention -> "Needs attention"
      :unavailable -> "Unavailable"
    end
  end

  @spec export_readiness_rank(map(), keyword()) :: 0 | 1 | 2 | 3
  def export_readiness_rank(job, opts \\ []) do
    case export_readiness(job, opts) do
      :ready -> 0
      :preparing -> 1
      :needs_attention -> 2
      :unavailable -> 3
    end
  end

  @spec export_downloadable?(map(), keyword()) :: boolean()
  def export_downloadable?(job, opts \\ []), do: export_readiness(job, opts) == :ready

  @doc """
  Returns **action**-shaped copy for an export job's next step
  ("Download export", "Preparing download", "View in Timeline", "Export
  expired", "File unavailable").

  This is deliberately distinct from `export_status_label/2`, which renders
  **status**-shaped copy ("Queued", "Processing", "Failed", ...) for a
  `role="status"` element. Keeping those responsibilities separate lets
  operator views request action copy without coupling it to status rendering.
  """
  @spec export_action_label(map(), keyword()) :: String.t()
  def export_action_label(job, opts \\ []) when is_map(job) do
    status = job |> Map.get(:status, Map.get(job, "status")) |> normalize_status()
    expires_at = Map.get(job, :expires_at, Map.get(job, "expires_at"))

    case export_readiness(job, opts) do
      :ready ->
        "Download export"

      :preparing ->
        "Preparing download"

      :needs_attention ->
        "View in Timeline"

      :unavailable ->
        if status == "completed" and expired?(expires_at, opts),
          do: "Export expired",
          else: "File unavailable"
    end
  end

  @doc """
  Canonical **status**-shaped copy for an export job, rendered into the
  `role="status"` hint span on the export status LiveView. `:now`-aware
  (accepts a `:now` option, defaulting to `DateTime.utc_now/0`, so the expiry
  boundary is testable at a frozen clock) and routed through
  `normalize_status/1` so an atom status and its string equivalent cannot
  diverge. A `nil` or unrecognised status, or a `nil`/absent `expires_at`,
  resolves to a named fallback label rather than raising or rendering an
  empty string.
  """
  @spec export_status_label(map(), keyword()) :: String.t()
  def export_status_label(job, opts \\ []) when is_map(job) do
    status = job |> Map.get(:status, Map.get(job, "status")) |> normalize_status()
    expires_at = Map.get(job, :expires_at, Map.get(job, "expires_at"))

    cond do
      status in ~w(pending queued) -> "Queued"
      status in ~w(running processing) -> "Processing"
      status in ~w(failed error) -> "Failed"
      status == "completed" and expired?(expires_at, opts) -> "Export expired"
      status == "completed" -> "File unavailable"
      true -> status_label(status)
    end
  end

  @spec secondary_ref(term(), pos_integer()) :: %{visible: String.t(), title: String.t()}
  def secondary_ref(value, max_length \\ 34) do
    full = secondary_ref_value(value)

    %{
      visible: truncate_middle(full, max_length),
      title: full
    }
  end

  @spec value_token(term()) :: %{
          required(:text) => String.t(),
          required(:modifier) => String.t(),
          optional(:title) => String.t()
        }
  def value_token(nil), do: %{text: "null", modifier: "tl-value--null"}

  def value_token(%DateTime{} = value) do
    %{
      text: human_time(value),
      title: exact_time(value),
      modifier: "tl-value--time"
    }
  end

  def value_token(value) when is_binary(value) do
    cond do
      value == "[REDACTED]" ->
        %{text: value, modifier: "tl-value--redacted"}

      timestamp = parse_iso8601(value) ->
        value_token(timestamp)

      true ->
        value_token_string(value, "tl-value--string")
    end
  end

  def value_token(value) when is_boolean(value) or is_number(value) do
    %{text: to_string(value), modifier: "tl-value--primitive"}
  end

  def value_token(value) when is_map(value) or is_list(value) do
    value_token_string(deterministic_json(value), "tl-value--json")
  end

  def value_token(value), do: value_token_string(to_string(value), "tl-value--string")

  @doc false
  def copyable_value(%{modifier: modifier})
      when modifier in ~w(tl-value--redacted tl-value--omitted tl-value--absent tl-value--null),
      do: nil

  def copyable_value(%{title: title}) when is_binary(title), do: title
  def copyable_value(%{text: text}), do: text

  # Truncate long machine values at about 56 characters, keeping the
  # complete value in :title so the rendered copy affordance can recover it.
  @value_token_max 56
  defp value_token_string(value, modifier) do
    if String.length(value) <= @value_token_max do
      %{text: value, modifier: modifier}
    else
      %{
        text: truncate_middle(value, @value_token_max, tail_min: 8),
        title: value,
        modifier: modifier
      }
    end
  end

  @spec change_value_token(map(), String.t() | atom()) :: %{
          required(:text) => String.t(),
          required(:modifier) => String.t(),
          optional(:title) => String.t()
        }
  def change_value_token(field, axis) when is_map(field) do
    case fetch_axis(field, axis) do
      {:ok, value} ->
        value_token(value)

      :error ->
        if normalize_axis(axis) == "before" do
          %{text: "(omitted)", modifier: "tl-value--omitted"}
        else
          %{text: "(absent)", modifier: "tl-value--absent"}
        end
    end
  end

  @spec expected_gap_count_label(non_neg_integer()) :: String.t()
  def expected_gap_count_label(1), do: "1 expected gap"
  def expected_gap_count_label(count), do: "#{count} expected gaps"

  @safe_generator_identifier ~r/\A[a-z_][a-z0-9_]{0,62}\z/

  @doc """
  Whether an identifier can be written into a command an operator will copy.
  """
  @spec copy_safe_identifier?(String.t()) :: boolean()
  def copy_safe_identifier?(value), do: Regex.match?(@safe_generator_identifier, value)

  @spec coverage_remediation(term(), keyword()) :: %{
          label: String.t(),
          command: String.t() | nil,
          follow_up: String.t()
        }
  def coverage_remediation(table_name, opts \\ []) do
    table_name = to_string(table_name)
    schema = opts |> Keyword.get(:schema, "public") |> to_string()
    safe? = copy_safe_identifier?(schema) and copy_safe_identifier?(table_name)
    command = "mix threadline.gen.triggers --tables #{schema}.#{table_name}"

    case Keyword.get(opts, :captured_below, []) do
      [] when safe? ->
        add_capture(
          command,
          "Run mix threadline.verify_coverage --schema=#{schema} after applying the migration."
        )

      [] ->
        add_capture(nil, manual_capture(schema, table_name))

      below ->
        add_capture(nil, replacing_capture(safe? && command, schema, table_name, below))
    end
  end

  defp add_capture(command, follow_up),
    do: %{label: "Add capture", command: command, follow_up: follow_up}

  defp manual_capture(schema, table_name) do
    verifier =
      if copy_safe_identifier?(schema) do
        "then run mix threadline.verify_coverage --schema=#{schema}"
      else
        "then verify coverage for schema #{schema}"
      end

    "Create and apply a host-owned trigger migration for #{schema}.#{table_name}, #{verifier}. " <>
      "No command is generated because an identifier is not safe to copy."
  end

  # The command alone would leave each partition below with two triggers, so it
  # is written out beside the drops instead of offered for copying.
  defp replacing_capture(command, schema, table_name, below) do
    drops =
      Enum.map_join(below, " ", fn %{schema: s, table: t, trigger: name} ->
        "DROP TRIGGER #{quote_sql(name)} ON #{quote_sql(s)}.#{quote_sql(t)};"
      end)

    how =
      if command do
        "Run #{command}, add this SQL to the migration it writes, then apply it:"
      else
        "Create and apply a host-owned trigger migration for #{schema}.#{table_name} " <>
          "that also runs:"
      end

    "Partitions below already have capture, so this command alone would record their " <>
      "writes twice. #{how} #{drops}"
  end

  defp quote_sql(name), do: ~s("#{String.replace(name, "\"", "\"\"")}")

  @spec actor_transaction_summary(nil | [map()]) :: String.t()
  def actor_transaction_summary(nil), do: "Changes unavailable"
  def actor_transaction_summary([]), do: "Changes unavailable"

  def actor_transaction_summary(changes) when is_list(changes) do
    first = List.first(changes)
    op = first |> change_value(:op, "op") |> to_string() |> String.upcase()
    table = first |> change_value(:table_name, "table_name") |> to_string()

    tables =
      changes
      |> Enum.map(fn change -> change_value(change, :table_name, "table_name") end)
      |> Enum.reject(&is_nil/1)
      |> Enum.map(&to_string/1)
      |> Enum.uniq()

    change_count =
      changes
      |> Enum.map(&field_change_count/1)
      |> Enum.sum()

    cond do
      op == "" or table == "" ->
        "Changes unavailable"

      length(tables) > 1 ->
        "#{op} #{table} + #{length(tables) - 1} tables - #{change_count} #{change_word(change_count)}"

      true ->
        "#{op} #{table} - #{change_count} #{change_word(change_count)}"
    end
  end

  defp secondary_ref_value(%Threadline.Semantics.ActorRef{type: type, id: id})
       when not is_nil(id),
       do: "#{type}/#{id}"

  defp secondary_ref_value(%{"type" => type, "id" => id}) when not is_nil(id), do: "#{type}/#{id}"
  defp secondary_ref_value(%{} = value), do: Jason.encode!(value)
  defp secondary_ref_value(nil), do: ""
  defp secondary_ref_value(value), do: to_string(value)

  defp has_file_path?(value) when is_binary(value), do: String.trim(value) != ""
  defp has_file_path?(_), do: false

  defp expired?(%DateTime{} = expires_at, opts) do
    now = Keyword.get_lazy(opts, :now, &DateTime.utc_now/0)
    DateTime.compare(expires_at, now) != :gt
  end

  defp expired?(_expires_at, _opts), do: false

  defp normalize_status(nil), do: nil
  defp normalize_status(status) when is_atom(status), do: Atom.to_string(status)
  defp normalize_status(status) when is_binary(status), do: status
  defp normalize_status(status), do: to_string(status)

  defp normalize_operation(nil), do: nil

  defp normalize_operation(operation) when is_atom(operation) do
    operation |> Atom.to_string() |> normalize_operation()
  end

  defp normalize_operation(operation) when is_binary(operation) do
    operation
    |> String.trim()
    |> String.downcase()
  end

  defp normalize_operation(operation), do: operation |> to_string() |> normalize_operation()

  defp parse_iso8601(value) do
    case DateTime.from_iso8601(value) do
      {:ok, dt, _offset} -> dt
      {:error, _reason} -> nil
    end
  end

  defp deterministic_json(value) when is_list(value) do
    "[" <> Enum.map_join(value, ",", &deterministic_json/1) <> "]"
  end

  defp deterministic_json(%{} = value) do
    entries =
      value
      |> Enum.sort_by(fn {key, _value} -> to_string(key) end)
      |> Enum.map(fn {key, nested} ->
        Jason.encode!(to_string(key)) <> ":" <> deterministic_json(nested)
      end)

    "{" <> Enum.join(entries, ",") <> "}"
  end

  defp deterministic_json(value), do: Jason.encode!(value)

  defp fetch_axis(field, axis) do
    axis = normalize_axis(axis)
    axis_atom = axis_atom(axis)

    cond do
      Map.has_key?(field, axis) -> {:ok, Map.fetch!(field, axis)}
      axis_atom && Map.has_key?(field, axis_atom) -> {:ok, Map.fetch!(field, axis_atom)}
      true -> :error
    end
  end

  defp normalize_axis(axis) when is_atom(axis), do: Atom.to_string(axis)
  defp normalize_axis(axis), do: to_string(axis)

  defp axis_atom("before"), do: :before
  defp axis_atom("after"), do: :after
  defp axis_atom(_), do: nil

  defp change_value(%{change_diff: %{} = diff}, atom_key, string_key),
    do: change_value(diff, atom_key, string_key)

  defp change_value(%{"change_diff" => %{} = diff}, atom_key, string_key),
    do: change_value(diff, atom_key, string_key)

  defp change_value(%{} = change, atom_key, string_key) do
    Map.get(change, atom_key, Map.get(change, string_key))
  end

  defp change_value(_change, _atom_key, _string_key), do: nil

  defp field_change_count(%{} = change) do
    case change_value(change, :field_changes, "field_changes") do
      values when is_list(values) -> length(values)
      nil -> 0
      _other -> 1
    end
  end

  defp field_change_count(_change), do: 0

  defp change_word(1), do: "change"
  defp change_word(_count), do: "changes"

  defp filter_rank("table"), do: {0, "table"}
  defp filter_rank("correlation_id"), do: {1, "correlation_id"}
  defp filter_rank("actor_kind"), do: {2, "actor_kind"}
  defp filter_rank("actor_id"), do: {3, "actor_id"}
  defp filter_rank("from"), do: {4, "from"}
  defp filter_rank("to"), do: {5, "to"}
  defp filter_rank(key), do: {9, key}

  defp month_name(month), do: Enum.at(@month_names, month - 1)

  defp clock(%DateTime{} = dt) do
    hour = rem(dt.hour + 11, 12) + 1
    suffix = if dt.hour < 12, do: "AM", else: "PM"
    minute = dt.minute |> Integer.to_string() |> String.pad_leading(2, "0")
    "#{hour}:#{minute} #{suffix}"
  end
end
