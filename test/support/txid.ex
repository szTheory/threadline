defmodule Threadline.Test.Txid do
  @moduledoc false

  # `System.unique_integer/1` is unique per BEAM VM, but CI runs the test suite
  # as several concurrent partitions, each its own OS process, against one
  # database. Two partitions can therefore mint the same txid and collide on
  # `audit_transactions_txid_key`. Seed each VM with its own offset so a txid is
  # unique across processes and across runs.
  @offset rem(:erlang.phash2(System.pid()), 1_000_000) * 1_000_000

  @spec next() :: pos_integer()
  def next, do: @offset + System.unique_integer([:positive])
end
