# Regenerate the operator-surface evidence fixtures from the current source.
#
#   mix run scripts/regenerate_operator_inventory.exs
#
# `test/fixtures/operator_surface/route-inventory.json` and
# `source-surface-checklist.json` are a completeness contract: every route,
# control, primitive, seam, and browser-test declaration must have exactly one
# owner. Run this after an intentional change to the operator surface, review
# the diff, and commit it with the change. Existing item IDs and reasoned
# exclusions are preserved where the declaration still exists; new declarations
# get deterministic IDs from a SHA-256 of their key.
#
# The scan itself lives in the evidence contract test so there is one parser.

ExUnit.start(autorun: false)
Code.require_file("test/threadline/operator_surface/operator_evidence_contract_test.exs")

alias Threadline.OperatorSurface.EvidenceContract, as: Contract

root = File.cwd!()
inv_path = "test/fixtures/operator_surface/route-inventory.json"
chk_path = "test/fixtures/operator_surface/source-surface-checklist.json"
inv = Jason.decode!(File.read!(inv_path))
chk = Jason.decode!(File.read!(chk_path))
sources = Contract.sources(root)
decls = Contract.declarations(sources)

old_by_key =
  for item <- chk["items"],
      anchor <- item["anchors"],
      into: %{},
      do: {Contract.key(anchor), item}

old_inv_by_id = Map.new(inv["routes"] ++ inv["items"] ++ inv["extraStates"], &{&1["id"], &1})
pattern_to_route_id = Map.new(inv["routes"], &{&1["pattern"], &1["id"]})
extra_ids = MapSet.new(inv["extraStates"], & &1["id"])

hash = fn key ->
  :crypto.hash(:sha256, key) |> Base.encode16(case: :lower) |> binary_part(0, 10)
end

file_stem = fn path ->
  path
  |> Path.basename()
  |> Path.rootname()
  |> Path.rootname()
  |> String.replace(~r/[^a-z0-9]+/i, "-")
end

test_title = fn anchor ->
  case Regex.run(~r/test(?:\.skip|\.fixme)?\(\s*"(?:[^"\\]|\\.)*"/, anchor) do
    [match] ->
      match
      |> String.replace(~r/^test(?:\.skip|\.fixme)?\(\s*"/, "")
      |> String.trim_trailing("\"")

    _ ->
      nil
  end
end

label = fn declaration ->
  case declaration["kind"] do
    "state" ->
      test_title.(declaration["anchor"]) || declaration["anchor"]

    "primitive" ->
      Regex.replace(~r/^def ([a-z_][a-z_0-9]*)\(.*$/, declaration["anchor"], "\\1")

    _ ->
      "#{file_stem.(declaration["path"])} #{declaration["anchor"]}" |> String.slice(0, 80)
  end
end

new_id = fn declaration ->
  base =
    case declaration["kind"] do
      "route" ->
        Enum.find_value(pattern_to_route_id, fn {pattern, id} ->
          if String.contains?(declaration["anchor"], "\"#{pattern}\""), do: id
        end)

      "primitive" ->
        name = Regex.replace(~r/^def ([a-z_][a-z_0-9]*)\(.*$/, declaration["anchor"], "\\1")
        "primitive.#{file_stem.(declaration["path"])}.#{name}"

      _ ->
        "#{declaration["kind"]}.#{file_stem.(declaration["path"])}.#{hash.("#{declaration["path"]}|#{declaration["kind"]}|#{declaration["anchor"]}|#{declaration["occurrence"]}")}"
    end

  base ||
    "#{declaration["kind"]}.#{file_stem.(declaration["path"])}.#{hash.("#{declaration["path"]}|#{declaration["anchor"]}|#{declaration["occurrence"]}")}"
end

route_decls = Enum.filter(decls, &(&1["kind"] == "route"))

ordered_routes =
  Enum.sort_by(route_decls, fn declaration ->
    Enum.find_index(
      inv["routes"],
      &String.contains?(declaration["anchor"], "\"#{&1["pattern"]}\"")
    ) ||
      999
  end)

ordered_others =
  Enum.reject(decls, &(&1["kind"] == "route"))
  |> Enum.sort_by(fn declaration ->
    {declaration["path"], declaration["kind"], declaration["anchor"], declaration["occurrence"]}
  end)

{checklist_items, inventory_items, used} =
  Enum.reduce(ordered_routes ++ ordered_others, {[], [], MapSet.new()}, fn declaration,
                                                                           {checklist, inventory,
                                                                            used} ->
    key = Contract.key(declaration)

    {id, kind, exclusion} =
      case Map.get(old_by_key, key) do
        %{"id" => id, "kind" => kind, "exclusion" => exclusion} ->
          {id, kind, exclusion}

        nil ->
          id = new_id.(declaration)

          id =
            if MapSet.member?(used, id) or MapSet.member?(extra_ids, id) do
              "#{id}-#{hash.("#{id}|#{inspect(key)}")}"
            else
              id
            end

          {id, declaration["kind"], ""}
      end

    old_item = Map.get(old_inv_by_id, id)

    inventory_item =
      cond do
        declaration["kind"] == "route" ->
          old_item || %{"id" => id, "pattern" => nil, "kind" => "route"}

        old_item ->
          old_item

        true ->
          %{"id" => id, "kind" => declaration["kind"], "label" => label.(declaration)}
      end

    checklist_item = %{
      "id" => id,
      "kind" => kind,
      "anchors" => [declaration],
      "exclusion" => exclusion
    }

    {[checklist_item | checklist], [inventory_item | inventory], MapSet.put(used, id)}
  end)

extra_checklist =
  for extra <- inv["extraStates"] do
    Enum.find(chk["items"], &(&1["id"] == extra["id"])) ||
      %{"id" => extra["id"], "kind" => "state", "anchors" => [], "exclusion" => ""}
  end

# Reasoned exclusions own no declaration; keep their items so IDs stay paired.
orphan_exclusions =
  Enum.filter(chk["items"], fn item ->
    item["exclusion"] != "" and not MapSet.member?(used, item["id"]) and
      not MapSet.member?(extra_ids, item["id"])
  end)

route_ids = MapSet.new(inv["routes"], & &1["id"])
routes = Enum.filter(inventory_items, &MapSet.member?(route_ids, &1["id"]))
items = Enum.reject(inventory_items, &MapSet.member?(route_ids, &1["id"]))

orphan_inventory =
  orphan_exclusions
  |> Enum.map(&Map.get(old_inv_by_id, &1["id"]))
  |> Enum.reject(&is_nil/1)

items = Enum.uniq_by(items ++ orphan_inventory, & &1["id"])

merged_checklist =
  (checklist_items ++ extra_checklist ++ orphan_exclusions)
  |> Enum.group_by(& &1["id"])
  |> Enum.map(fn {id, group} ->
    %{
      "id" => id,
      "kind" => hd(group)["kind"],
      "anchors" => Enum.flat_map(group, & &1["anchors"]),
      "exclusion" => Enum.find_value(group, "", & &1["exclusion"])
    }
  end)
  |> Enum.sort_by(& &1["id"])

new_inv = %{
  "routes" =>
    Enum.sort_by(routes, fn route ->
      Enum.find_index(inv["routes"], &(&1["id"] == route["id"])) || 999
    end),
  "items" => Enum.sort_by(items, & &1["id"]),
  "extraStates" => inv["extraStates"]
}

new_chk = %{"items" => merged_checklist}

File.write!(inv_path, Jason.encode!(new_inv, pretty: true) <> "\n")
File.write!(chk_path, Jason.encode!(new_chk, pretty: true) <> "\n")

IO.puts(
  "operator inventory: #{length(decls)} declarations, " <>
    "#{length(new_inv["routes"]) + length(new_inv["items"]) + length(new_inv["extraStates"])} inventory items, " <>
    "#{length(new_chk["items"])} checklist items"
)
