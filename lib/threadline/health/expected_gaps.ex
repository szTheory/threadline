defmodule Threadline.Health.ExpectedGaps do
  @moduledoc false

  # The tables a host chose not to record: `baseline` plus
  # `config :threadline, :health, expected_uncovered_tables: [...]`, with
  # `:audit_anyway` removing entries. Matched by table name in every schema.
  @spec with_config([String.t()]) :: [String.t()]
  def with_config(baseline) do
    health_cfg = Application.get_env(:threadline, :health, [])
    configured = Keyword.get(health_cfg, :expected_uncovered_tables, [])
    audit_anyway = Keyword.get(health_cfg, :audit_anyway, [])

    (baseline ++ configured)
    |> Enum.uniq()
    |> Enum.reject(&(&1 in audit_anyway))
  end
end
