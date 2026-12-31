if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.DisclosurePatchTest do
    @moduledoc """
    The 30-second coverage poll patches every operator page, and a patch removes
    `open` from a `<details>` the server rendered closed. Disclosures whose
    content never changes under one id ignore the patch.
    """
    use ExUnit.Case, async: true

    import Phoenix.LiveViewTest

    alias Threadline.OperatorSurface.Components.SurfaceHeader
    alias Threadline.OperatorSurface.Live.TransactionLive
    alias Threadline.OperatorSurface.UI.Display

    @nav "details.tl-shell-nav__disclosure"
    @full "details.tl-full-value"

    describe "phone navigation" do
      test "ignores patches under an id that names the current page" do
        assert [{"tl-shell-nav-disclosure-timeline", "ignore"}] =
                 disclosures(header(current: :timeline), @nav)
      end

      test "is a new element, so closed, on another page" do
        assert [{coverage, _}] = disclosures(header(current: :coverage), @nav)
        assert [{timeline, _}] = disclosures(header(current: :timeline), @nav)
        refute coverage == timeline
      end

      test "keeps its id when no page is current, and follows the id prefix" do
        assert [{"story-shell-nav-disclosure-page", "ignore"}] =
                 disclosures(header(current: nil, id_prefix: "story"), @nav)
      end
    end

    describe "a full value" do
      test "ignores patches under an id that does not hold the value" do
        value = "tenant-4521/reply-import/" <> String.duplicate("a", 60)

        assert [{id, "ignore"}] = disclosures(full_value(value: value), @full)
        assert id =~ ~r/\Atl-full-value-[0-9a-f]+\z/
        refute id =~ "4521"
      end

      test "keeps its id for the same value and label, and changes it with either" do
        id = full_value_id(value: "first", label: "note")

        assert full_value_id(value: "first", label: "note") == id
        refute full_value_id(value: "second", label: "note") == id
        refute full_value_id(value: "first", label: "body") == id
      end

      test "can be told apart where one page shows the same value twice" do
        refute full_value_id(value: "same", label: "note", id_scope: "change-1") ==
                 full_value_id(value: "same", label: "note", id_scope: "change-2")
      end

      test "is different for two changes that hold the same value in one transaction" do
        value = String.duplicate("same long value ", 8)

        html =
          render_component(&TransactionLive.change_list/1,
            changes: [change("change-1", "4521", value), change("change-2", "4522", value)],
            static_preview: true
          )

        ids = for {id, _} <- disclosures(html, @full), do: id

        assert length(ids) == 4
        assert ids == Enum.uniq(ids)
      end
    end

    describe "a full value under a caller's own id" do
      # Nothing ties that id to the value, so keeping the element through a
      # patch could keep a value that has since changed.
      test "keeps the id once and takes patches" do
        html = full_value(value: "first", id: "reference-value")

        assert [{"reference-value", nil}] = disclosures(html, @full)
        assert length(Regex.scan(~r/ id="/, html)) == 1
      end
    end

    defp header(opts) do
      render_component(
        &SurfaceHeader.surface_header/1,
        Keyword.merge([coverage: %{uncovered_count: 0}, base_path: "/audit"], opts)
      )
    end

    defp full_value(opts) do
      render_component(&Display.full_value/1, Keyword.merge([label: "value"], opts))
    end

    defp full_value_id(opts) do
      assert [{id, "ignore"}] = disclosures(full_value(opts), @full)
      id
    end

    defp change(id, ticket_id, value) do
      {id,
       %{
         change_diff: %{
           "id" => id,
           "op" => "UPDATE",
           "table_name" => "tickets",
           "table_pk" => %{"id" => ticket_id},
           "captured_at" => "2026-05-26T14:30:00Z",
           "field_changes" => [%{"name" => "body", "before" => value, "after" => value}]
         }
       }}
    end

    # `{id, phx-update}` for each element the selector finds.
    defp disclosures(html, selector) do
      html
      |> LazyHTML.from_fragment()
      |> LazyHTML.query(selector)
      |> LazyHTML.attributes()
      |> Enum.map(fn attrs ->
        attrs = Map.new(attrs)
        {attrs["id"], attrs["phx-update"]}
      end)
    end
  end
end
