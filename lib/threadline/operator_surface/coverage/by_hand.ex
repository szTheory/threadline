defmodule Threadline.OperatorSurface.Coverage.ByHand do
  @moduledoc false

  # What a Coverage row says when it offers no fix. The words are
  # `CaptureDecision`'s, so finding messages say the same.

  @doc false
  # Why a table's triggers are changed by hand only.
  defdelegate sentence(row, reason),
    to: Threadline.Health.CaptureDecision,
    as: :by_hand_sentence
end
