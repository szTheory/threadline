if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.StaticPreviewControlsTest do
    @moduledoc """
    A static preview shows the controls its screen has in that state,
    enabled-looking and inert (SWP-01). The rule is in `DESIGN-SYSTEM.md`.
    """
    use ExUnit.Case, async: true

    import Phoenix.LiveViewTest

    alias Threadline.OperatorSurface.Live.EvidenceLive

    describe "Results load error" do
      test "a preview keeps Retry and its next step, inert" do
        html = results_load_error(true)

        assert [{"Threadline couldn’t load the saved results. Try again.", _}] =
                 find(html, ".tl-page-state__body")

        assert [{"Retry", retry}] = find(html, ".tl-page-state__actions button")
        assert_inert(retry)
      end

      test "the mounted screen binds Retry" do
        assert [{"Retry", %{"phx-click" => "retry"}}] =
                 find(results_load_error(false), ".tl-page-state__actions button")
      end
    end

    defp results_load_error(static_preview) do
      render_component(&EvidenceLive.presentation/1, %{
        base_path: "/audit",
        request: %{subject: "retention_run", subject_ref: %{"run_id" => "run-1"}, mode: :latest},
        read_unavailable: true,
        static_preview: static_preview
      })
    end

    # Each element matching `selector`, as its text and its attributes.
    defp find(html, selector) do
      for node <- html |> LazyHTML.from_fragment() |> LazyHTML.query(selector) do
        [attributes] = LazyHTML.attributes(node)
        {node |> LazyHTML.text() |> String.split() |> Enum.join(" "), Map.new(attributes)}
      end
    end

    # A button that looks enabled and does nothing when pressed.
    defp assert_inert(attributes) do
      refute Map.has_key?(attributes, "disabled")
      assert bindings(attributes) == []
    end

    defp bindings(attributes) do
      for {name, _value} <- attributes,
          String.starts_with?(name, "phx-") or name in ["href", "data-phx-link"],
          name not in ["phx-disable-with", "phx-debounce"],
          do: name
    end
  end
end
