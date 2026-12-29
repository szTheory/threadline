defmodule Threadline.OperatorSurface.Coverage.Remediation do
  @moduledoc false

  # What one Coverage row says and offers, built from its Verdict entry: the
  # cause of each finding on the table, and text to copy that runs as written.
  # It reads finding codes and details, never a finding's message.

  alias Threadline.Health.{Finding, FixCommand}

  @typedoc "Sentence parts; `{:code, value}` renders as code."
  @type text :: [String.t() | {:code, String.t()}]

  @type block :: %{
          kind: :sql | :command,
          value: String.t(),
          copy?: boolean(),
          follow_up: text(),
          step: pos_integer() | nil
        }

  @type t :: %{causes: [text()], blocks: [block()]}

  @doc false
  @spec for_entry(String.t(), Threadline.Health.Verdict.entry()) :: t()
  def for_entry(schema, %{table: table, findings: findings}) do
    own = Enum.filter(findings, &match?(%Finding{schema: ^schema, table: ^table}, &1))

    %{
      causes: own |> Enum.map(&cause/1) |> Enum.uniq(),
      blocks: sql_blocks(own) ++ check_blocks(schema, own)
    }
  end

  defp cause(%{code: :capture_trigger_disabled, details: %{enabled_state: "D"}}) do
    [
      "Capture is switched off, so changes aren't recorded. " <>
        "Changes made while it was off are not in history."
    ]
  end

  defp cause(_finding), do: ["Threadline found a capture problem."]

  defp sql_blocks(findings) do
    case Enum.flat_map(findings, &Map.get(&1.details, :statements, [])) do
      [] ->
        []

      statements ->
        [
          %{
            kind: :sql,
            value: Enum.join(statements, "\n"),
            # A control character in a name would not survive a paste.
            copy?: not Enum.any?(statements, &String.match?(&1, ~r/\p{Cc}/u)),
            follow_up: ["Run this on the database, then select Check again."],
            step: nil
          }
        ]
    end
  end

  # A finding this module cannot turn into a fix sends the operator to the task
  # that prints it.
  defp check_blocks(schema, findings) do
    if Enum.all?(findings, &Map.has_key?(&1.details, :statements)) do
      []
    else
      [
        %{
          kind: :command,
          value: coverage_check(schema),
          copy?: true,
          follow_up: ["Run this to see what to change, then select Check again."],
          step: nil
        }
      ]
    end
  end

  defp coverage_check("public"), do: "mix threadline.health.coverage"

  defp coverage_check(schema) do
    if FixCommand.safe_name?(schema),
      do: "mix threadline.health.coverage --schema=#{schema}",
      else: "mix threadline.health.coverage --all-schemas"
  end
end
