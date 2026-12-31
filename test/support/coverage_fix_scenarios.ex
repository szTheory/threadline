defmodule Threadline.Test.CoverageFixScenarios do
  @moduledoc """
  The trigger setups `Threadline.Test.CoverageFixMatrix` holds the Coverage
  fixes to: what recorded a table, how it was changed by hand, how partitions
  and shared capture functions are laid out, and which names are involved.

  `expect: :ready` marks the setups whose rows must still lead to a Ready
  schema. Every other setup only has to stay within the bar.

  `partition_cross/0` is every state of a partitioned table's trigger against
  every state of its two partitions.
  """

  alias Threadline.Capture.{Naming, TriggerSQL}
  alias Threadline.StorageSchema
  alias Threadline.Test.LegacyTriggerSQL

  @schema "fix_matrix"
  @other "fix_matrix_b"
  @never " WHEN (current_setting('session_replication_role') = 'replica')"

  def all,
    do:
      plain() ++
        names() ++
        functions() ++
        replication() ++
        dropped_redaction() ++
        keys() ++
        partitions() ++
        partition_replication() ++ shared() ++ shared_index() ++ borrowed_functions()

  # One table, how its own trigger stands, and what was added beside it. Each
  # of `:none`, `:on` and `:off` meets every kind of added trigger; the other
  # states meet none and one.
  defp plain do
    full = [:copy, :copy_off, :two, :other, :when_copy]
    odd = [:two_off, :copy_replica, :copy_always, :dollar, :quoted, :long, :in_migrations]
    modes = [:copy_replica, :copy_always]
    partial = [:when_never, :update_of, :insert_only, :per_statement]
    old_name = [:old_insert_only, :old_insert_only_off, :old_update_of, :old_when]

    pairs =
      for(canonical <- [:none, :on, :off], hand <- [:none | full], do: {canonical, hand}) ++
        for(canonical <- [:on, :off], hand <- modes, do: {canonical, hand}) ++
        for(
          canonical <- [:replica, :always],
          hand <- [:none, :copy, :copy_off, :two, :other | modes],
          do: {canonical, hand}
        ) ++
        for(
          canonical <- [:hand_made | partial] ++ old_name,
          hand <- [:none, :copy],
          do: {canonical, hand}
        ) ++
        for(hand <- odd, do: {:none, hand}) ++
        for(hand <- [:dollar, :quoted], do: {:on, hand})

    for {canonical, hand} <- pairs do
      ready? = canonical not in partial and hand not in [:other, :when_copy]

      plain_case("plain: own #{canonical}, added #{hand}", "orders", canonical, hand, ready?)
    end
  end

  # The same shapes under names that need care in SQL, a shell or a config key.
  defp names do
    named = [
      {"OrderLines", true},
      {"user", true},
      {"_staging", true},
      {"an_exceptionally_long_table_name_for_partner_reply_events", true},
      {"audit_actions", false}
    ]

    for {table, command?} <- named,
        canonical <- [:none, :off],
        hand <- [:none, :copy] do
      ready? = command? or canonical != :none

      plain_case("name #{table}: own #{canonical}, added #{hand}", table, canonical, hand, ready?)
    end ++
      for hand <- [:copy, :two_off, :other] do
        plain_case("name order-items: added #{hand}", "order-items", :none, hand, false)
      end
  end

  defp plain_case(name, table, canonical, hand, ready?) do
    steps =
      [both(table(table))] ++
        canonical(canonical, table) ++ hand(hand, table)

    scenario(name, steps, %{}, ready?)
  end

  # Which function the table records through, whether config can rebuild it,
  # and whether its key has moved since the trigger was made.
  defp functions do
    variants = [
      {:global, [], nil},
      {:before_values_by_flag, [store_changed_from: true], nil},
      {:before_values_in_config, [store_changed_from: true], [store_changed_from: true]},
      {:mask_in_config, [mask: ["note"]], [mask: ["note"]]},
      {:mask_and_flag, [mask: ["note"], store_changed_from: true], [mask: ["note"]]},
      {:older_trigger, :older_trigger, nil},
      {:older_function, :older, nil},
      {:older_function_in_config, :older, [store_changed_from: true]},
      {:older_masking_function, :older_mask, [mask: ["note"]]}
    ]

    for {variant, function, config} <- variants,
        drift? <- [false, true],
        hand <- [:none, :copy] do
      name = "function #{variant}, key moved #{drift?}, added #{hand}"

      steps =
        [both(table("orders"))] ++
          capture_through(function, "orders") ++
          if(drift?, do: moved_key("orders"), else: []) ++
          hand(hand, "orders")

      ready? =
        variant in [
          :global,
          :before_values_in_config,
          :mask_in_config,
          :older_trigger,
          :older_function_in_config,
          :older_masking_function
        ]

      scenario(name, steps, config_for(%{"orders" => config}), ready?)
    end
  end

  # Replica sessions: a trigger set to run in them has to keep doing so through
  # whatever replaces, removes or turns on capture.
  defp replication do
    for mode <- [:always, :replica, :off],
        drift? <- [false, true],
        hand <- [:none, :copy, :copy_always, :copy_replica] do
      steps =
        [both(table("orders"))] ++
          canonical(mode, "orders") ++
          if(drift?, do: moved_key("orders"), else: []) ++
          hand(hand, "orders")

      name = "replication: own #{mode}, key moved #{drift?}, added #{hand}"

      scenario(name, steps, %{}, true)
    end
  end

  # A capture function that hides a column config no longer lists, and one whose
  # body was changed by hand: regenerating would store the value in clear.
  defp dropped_redaction do
    variants = [
      {:mask_dropped, [mask: ["note"]]},
      {:exclude_dropped, [exclude: ["note"]]},
      {:older_mask_dropped, :older_mask}
    ]

    dropped =
      for {variant, function} <- variants, drift? <- [false, true], hand <- [:none, :copy] do
        steps =
          [both(table("orders"))] ++
            capture_through(function, "orders") ++
            if(drift?, do: moved_key("orders"), else: []) ++
            hand(hand, "orders")

        scenario("redaction #{variant}, key moved #{drift?}, added #{hand}", steps, %{}, true)
      end

    edited =
      for drift? <- [false, true] do
        steps =
          [both(table("orders"))] ++
            capture_through([mask: ["note"]], "orders") ++
            [both(edited_function("orders"))] ++
            if(drift?, do: moved_key("orders"), else: [])

        config = config_for(%{"orders" => [mask: ["note"]]})

        scenario("redaction edited by hand, key moved #{drift?}", steps, config, not drift?)
      end

    dropped ++ edited ++ unlisted()
  end

  # Two edits the generator never writes, over a column config doesn't list: a
  # reading that missed either would offer a command that stores it.
  defp unlisted do
    forms = [with_equals: &assigned_with_equals/1, in_the_values: &changed_in_the_values/1]

    for {form, function} <- forms, drift? <- [false, true] do
      steps =
        [both(table("orders"))] ++
          capture_through([mask: ["note"]], "orders") ++
          [both(function.("orders"))] ++
          if(drift?, do: moved_key("orders"), else: [])

      scenario("redaction edited by hand #{form}, key moved #{drift?}", steps, %{}, not drift?)
    end
  end

  defp assigned_with_equals(table),
    do: edited_masking(table, "v_data_after = v_data_after - 'note';")

  # The removal moves from a statement of its own into the row as it is recorded.
  defp changed_in_the_values(table) do
    table
    |> edited_masking("")
    |> String.replace(
      "v_data_after, v_changed_fields",
      "v_data_after - 'note', v_changed_fields"
    )
  end

  # The generated masking function with the mask swapped for a removal written
  # by hand, which the page cannot read.
  defp edited_function(table),
    do: edited_masking(table, "v_data_after := v_data_after #- '{note}';")

  # The generated masking function with each statement that masks replaced by
  # `statement`.
  defp edited_masking(table, statement) do
    generated = TriggerSQL.install_function_for_table("#{@schema}.#{table}", mask: ["note"])

    Regex.replace(
      ~r/v_data_after := v_data_after \|\| jsonb_build_object\([^\n]*\);/,
      generated,
      statement
    )
  end

  # Two tables on one function, both lacking the index their `primary_key:`
  # entry needs: neither migration runs without the other's index.
  defp shared_index do
    for missing <- [:both, :one], own <- [:orders, :accounts] do
      indexes =
        for table <- ["accounts", "orders"],
            do: both("CREATE UNIQUE INDEX #{table}_was ON #{q(table)} (id)")

      dropped =
        if missing == :both,
          do: ["accounts", "orders"],
          else: [Atom.to_string(own)]

      steps =
        [both(table("accounts", "")), both(table("orders", ""))] ++
          indexes ++
          [
            both(TriggerSQL.install_function_for_table("#{@schema}.accounts", mask: ["note"])),
            both(
              TriggerSQL.create_trigger("#{@schema}.accounts", :per_table,
                primary_key: ["id"],
                redacted_columns: ["note"]
              )
            ),
            both(
              trigger(canonical_name("orders"), "orders", function_of("accounts"), args: "'id'")
            )
          ] ++
          for(table <- dropped, do: both(~s|DROP INDEX "#{@schema}".#{table}_was|))

      entry = [primary_key: ["id"], mask: ["note"]]
      config = config_for(%{"accounts" => entry, "orders" => entry})

      scenario("shared without indexes: #{missing}, #{own}", steps, config, true)
    end
    |> Enum.uniq_by(& &1.steps)
  end

  # What `primary_key:`, mask and key types ask of the migration.
  defp keys do
    variants = [
      {:override_without_index, "", [primary_key: ["id"]], :safe},
      {:override_with_index, "", [primary_key: ["id"]], :ready},
      {:no_key, "", nil, :safe},
      {:override_not_needed, "PRIMARY KEY (id)", [primary_key: ["id"]], :safe},
      {:mask_names_missing_column, "PRIMARY KEY (id)", [mask: ["gone"]], :safe},
      {:mask_names_key, "PRIMARY KEY (id)", [mask: ["id"]], :safe},
      {:unsupported_key_type, "ref numeric NOT NULL DEFAULT 1, PRIMARY KEY (ref)", nil, :safe}
    ]

    for {variant, key, config, expect} <- variants, triggers <- [:none, :copy, :own] do
      index =
        if variant == :override_with_index,
          do: [both("CREATE UNIQUE INDEX orders_key ON #{q("orders")} (id)")],
          else: []

      steps =
        [both(table("orders", key))] ++ index ++ key_triggers(triggers, variant, "orders")

      ready? = expect == :ready or (variant == :override_without_index and triggers == :none)

      scenario("key #{variant}: #{triggers}", steps, config_for(%{"orders" => config}), ready?)
    end ++ expression_partitions()
  end

  # Partitioned by an expression, so no unique index can identify its rows.
  defp expression_partitions do
    steps = [
      both(
        "CREATE TABLE #{q("events")} (id bigint NOT NULL, region text NOT NULL DEFAULT 'eu', " <>
          "note text) PARTITION BY LIST ((lower(region)))"
      ),
      both("CREATE TABLE #{q("events_eu")} PARTITION OF #{q("events")} FOR VALUES IN ('eu')")
    ]

    for config <- [nil, [primary_key: ["id"]]] do
      name = "key partitioned by an expression: #{if config, do: "override", else: "none"}"

      scenario(name, steps, config_for(%{"events" => config}), false)
    end
  end

  defp key_triggers(:none, _variant, _table), do: []
  defp key_triggers(:copy, _variant, table), do: hand(:copy, table)

  # A trigger made while the table still had what it needed, which it then lost.
  defp key_triggers(:own, :override_without_index, table) do
    [
      both("CREATE UNIQUE INDEX orders_was ON #{q(table)} (id)"),
      both(create(table, primary_key: ["id"])),
      both("DROP INDEX \"#{@schema}\".orders_was")
    ]
  end

  defp key_triggers(:own, :override_with_index, table),
    do: [both(create(table, primary_key: ["id"]))]

  defp key_triggers(:own, :no_key, table) do
    [
      both("ALTER TABLE #{q(table)} ADD CONSTRAINT orders_was PRIMARY KEY (id)"),
      both(create(table)),
      both("ALTER TABLE #{q(table)} DROP CONSTRAINT orders_was")
    ]
  end

  defp key_triggers(:own, :unsupported_key_type, table),
    do: [both(trigger(canonical_name(table), table, global()))]

  defp key_triggers(:own, _variant, table), do: [both(create(table))]

  # A list-partitioned table with an `eu` and a `us` partition: what records at
  # the top, and what records on the `eu` partition.
  defp partitions do
    roots = [:none, :on, :off, :copy, :copy_off, :on_copy, :hand_made]
    leaves = [:none, :own, :own_off, :copy_off, :clone_off, :copy, :own_before_values]

    matrix =
      for root <- roots, leaf <- leaves, not (leaf == :clone_off and root == :none) do
        steps = tree() ++ root(root) ++ leaf(leaf, root)

        scenario("partitions: top #{root}, eu #{leaf}", steps, %{}, tree_ready?(root, leaf))
      end

    matrix ++ combined_states() ++ other_trees()
  end

  @doc """
  Every parent state against every state of a partition. A second partition
  takes each of its states under the parents that are switched off, where the
  rows of two partitions depend on each other; elsewhere it takes them in turn,
  so every pair of states still occurs.
  """
  def partition_cross do
    roots = [:none, :on, :off, :replica, :always, :copy, :copy_off]
    clones = [:clone_off, :clone_replica, :clone_always]

    first =
      [:none, :own, :own_off, :own_replica, :own_always] ++
        [:copy, :copy_off, :copy_replica, :copy_always] ++ clones

    for {root, r} <- Enum.with_index(roots),
        {eu, e} <- Enum.with_index(first),
        root != :none or eu not in clones,
        us <- second_partition(root, r + e) do
      steps =
        tree() ++
          root(root) ++ partition(eu, "events_eu", root) ++ partition(us, "events_us", root)

      scenario("cross: top #{root}, eu #{eu}, us #{us}", steps, %{}, false)
    end
  end

  defp second_partition(root, turn) do
    states = [:none, :own_off, :clone_off, :clone_always]

    cond do
      root in [:off, :replica] -> states
      # A partition of a table with no trigger has no copy of one.
      root == :none -> [Enum.at(states, rem(turn, 2))]
      true -> [Enum.at(states, rem(turn, length(states)))]
    end
  end

  # A whole tree under a parent in less common states, so the fixes above and
  # below a partitioned table are both walked with replica modes set.
  defp partition_replication do
    for root <- [:on, :off, :replica, :always], leaf <- [:none, :own, :own_off, :clone_off] do
      steps =
        nested_tree() ++
          root(root) ++
          case leaf do
            :clone_off -> [here(disable("events_eu_1", canonical_name("events")))]
            state -> partition_trigger(state, "events_eu_1")
          end ++
          [mode("events_eu", canonical_name("events"), "ALWAYS")]

      name = "nested replication: top #{root}, leaf #{leaf}"

      scenario(name, steps, %{}, false)
    end
  end

  # A switched-off copy together with the partition's own trigger, and a parent
  # in less common states.
  defp combined_states do
    off_copy =
      for root <- [:on, :copy, :on_copy], own <- [:own, :own_off, :copy, :copy_off] do
        steps =
          tree() ++ root(root) ++ leaf(:clone_off, root) ++ partition_trigger(own, "events_eu")

        ready? = root == :on

        scenario("partitions: top #{root}, eu clone_off and #{own}", steps, %{}, ready?)
      end

    parents =
      for root <- [:replica, :off_copy, :on_copy_off], leaf <- [:none, :own, :copy, :clone_off] do
        steps = tree() ++ root(root) ++ leaf(leaf, :on)
        # A second trigger on the partitioned table itself is removed by hand.
        ready? = root == :replica and leaf in [:none, :copy]

        scenario("partitions: top #{root}, eu #{leaf}", steps, %{}, ready?)
      end

    off_copy ++ parents
  end

  defp tree_ready?(:none, leaf), do: leaf in [:none, :own]
  defp tree_ready?(:on, leaf), do: leaf in [:none, :own, :own_off, :clone_off, :copy]
  defp tree_ready?(root, leaf), do: root in [:off, :copy] and leaf == :none

  defp other_trees do
    siblings =
      for root <- [:none, :on, :off], us <- [:own, :copy] do
        steps = tree() ++ root(root) ++ leaf(:own, root) ++ partition_trigger(us, "events_us")
        scenario("partitions: top #{root}, eu own, us #{us}", steps, %{}, root == :none)
      end

    drifted_root =
      for leaf <- [:none, :own, :copy, :clone_off] do
        steps = tree() ++ root(:on) ++ leaf(leaf, :on) ++ moved_partition_key()

        scenario("partitions: top key moved, eu #{leaf}", steps, %{}, leaf == :none)
      end

    siblings ++ drifted_root ++ colliding_names() ++ three_levels() ++ across_schemas()
  end

  # Both names cut to the same 63 bytes, so the two triggers share one.
  defp colliding_names do
    top = "account_membership_event_stream"
    part = top <> "_2026"

    for root <- [:none, :on], leaf <- [:own, :copy, :own_off] do
      steps =
        [
          both(partitioned(top)),
          both("CREATE TABLE #{q(part)} PARTITION OF #{q(top)} FOR VALUES IN ('eu')")
        ] ++
          if(root == :on, do: [both(create(top))], else: []) ++ partition_trigger(leaf, part)

      scenario("long names: top #{root}, partition #{leaf}", steps, %{}, root == :none)
    end
  end

  # events -> events_eu (partitioned again) -> events_eu_1.
  defp three_levels do
    for root <- [:none, :on],
        middle <- [:none, :own, :copy, :clone_off],
        leaf <- [:none, :own, :clone_off],
        leaf != :clone_off or root == :on or middle == :own,
        middle != :clone_off or root == :on do
      steps =
        nested_tree() ++
          if(root == :on, do: [both(create("events"))], else: []) ++
          middle(middle) ++ lowest(leaf, root)

      ready? = root == :none and middle == :none and leaf in [:none, :own]

      scenario("three levels: top #{root}, middle #{middle}, leaf #{leaf}", steps, %{}, ready?)
    end
  end

  defp middle(:clone_off), do: [here(disable("events_eu", canonical_name("events")))]
  defp middle(state), do: partition_trigger(state, "events_eu")

  defp nested_tree do
    [
      both(partitioned("events")),
      both(
        "CREATE TABLE #{q("events_eu")} PARTITION OF #{q("events")} " <>
          "FOR VALUES IN ('eu') PARTITION BY RANGE (id)"
      ),
      both(
        "CREATE TABLE #{q("events_eu_1")} PARTITION OF #{q("events_eu")} " <>
          "FOR VALUES FROM (0) TO (1000)"
      )
    ]
  end

  # On the lowest partition, `:clone_off` switches off its copy of whatever is
  # nearest the top.
  defp lowest(:clone_off, :on), do: [here(disable("events_eu_1", canonical_name("events")))]
  defp lowest(:clone_off, :none), do: [here(disable("events_eu_1", canonical_name("events_eu")))]
  defp lowest(leaf, _root), do: partition_trigger(leaf, "events_eu_1")

  defp across_schemas do
    for root <- [:none, :on, :copy], leaf <- [:none, :own, :copy] do
      part = ~s("#{@other}".events_eu)

      steps =
        [
          both(partitioned("events")),
          both("CREATE TABLE #{part} PARTITION OF #{q("events")} FOR VALUES IN ('eu')")
        ] ++
          root(root) ++
          case leaf do
            :none -> []
            :own -> [both(TriggerSQL.create_trigger("#{@other}.events_eu"))]
            :copy -> [here(trigger("audit_copy", part, global(), raw: true))]
          end

      ready? = (root == :none and leaf != :copy) or (root == :on and leaf != :copy)

      scenario("schemas: top #{root}, partition elsewhere #{leaf}", steps, %{}, ready?)
    end
  end

  # `accounts` records through its own function, and a second table calls it.
  defp shared do
    owners = [
      {:before_values_by_flag, [store_changed_from: true], %{}},
      {:before_values_in_config, [store_changed_from: true],
       %{"accounts" => [store_changed_from: true], "orders" => [store_changed_from: true]}},
      {:before_values_in_owner_config, [store_changed_from: true],
       %{"accounts" => [store_changed_from: true]}},
      {:mask_in_config, [mask: ["note"]], %{"accounts" => [mask: ["note"]]}},
      {:older_function, :older, %{}},
      {:older_function_in_config, :older,
       %{"accounts" => [store_changed_from: true], "orders" => [store_changed_from: true]}},
      {:older_masking_function, :older_mask, %{"accounts" => [mask: ["note"]]}}
    ]

    ready = [
      :before_values_in_config,
      :mask_in_config,
      :older_function_in_config,
      :older_masking_function
    ]

    for {variant, function, config} <- owners,
        sharer <- [:own, :copy, :own_and_copy, :own_off, :partition_copy, :no_key, :two, :schema] do
      steps =
        [both(table("accounts"))] ++
          capture_through(function, "accounts") ++ sharer(sharer, function_of("accounts"))

      # A third table, or one in another schema, is not listed in the
      # before-values config, so only the masking variants reach Ready there.
      ready? =
        variant in ready and
          (sharer in [:own, :own_off] or
             (sharer in [:two, :schema] and
                variant in [:mask_in_config, :older_masking_function]))

      scenario("shared #{variant}: #{sharer}", steps, config_for(config), ready?)
    end
  end

  defp sharer(:own, function),
    do: [both(table("orders")), both(trigger(canonical_name("orders"), "orders", function))]

  defp sharer(:copy, function),
    do: [both(table("orders")), here(trigger("audit_copy", "orders", function))]

  defp sharer(:own_and_copy, function),
    do: sharer(:own, function) ++ [here(trigger("audit_copy", "orders", function))]

  defp sharer(:own_off, function),
    do: sharer(:own, function) ++ [here(disable("orders", canonical_name("orders")))]

  # Three tables on one function.
  defp sharer(:two, function) do
    sharer(:own, function) ++
      [both(table("lines")), both(trigger(canonical_name("lines"), "lines", function))]
  end

  # The other table lives in another schema.
  defp sharer(:schema, function) do
    there = ~s("#{@other}".orders)
    name = Naming.trigger_name(%{schema: @other, table: "orders"})

    [
      both("CREATE TABLE #{there} (id bigint PRIMARY KEY, region text, note text)"),
      both(trigger(name, there, function, raw: true))
    ]
  end

  defp sharer(:partition_copy, function) do
    tree() ++ [both(create("events")), here(trigger("audit_copy", "events_eu", function))]
  end

  defp sharer(:no_key, function) do
    [
      both(table("orders")),
      both(trigger(canonical_name("orders"), "orders", function)),
      both("ALTER TABLE #{q("orders")} DROP CONSTRAINT orders_pkey")
    ]
  end

  # A table with nothing recording it, or a partition, and another trigger that
  # calls the function the table's capture would be given.
  defp borrowed_functions do
    masked = [mask: ["note"]]

    borrowed =
      for {variant, options, config} <- [
            {:masked, masked, %{"accounts" => masked}},
            {:before_values, [store_changed_from: true],
             %{"accounts" => [store_changed_from: true], "orders" => [store_changed_from: true]}}
          ],
          owner <- [:none, :copy] do
        qualified = "#{@schema}.accounts"

        steps =
          [both(table("accounts")), both(table("orders"))] ++
            [both(TriggerSQL.install_function_for_table(qualified, options))] ++
            [both(trigger(canonical_name("orders"), "orders", function_of("accounts")))] ++
            hand(owner, "accounts")

        scenario("borrowed #{variant}: owner added #{owner}", steps, config_for(config), false)
      end

    partition =
      for hand <- [:copy, :copy_off] do
        qualified = "#{@schema}.events"

        steps =
          tree() ++
            [both(TriggerSQL.install_function_for_table(qualified, masked))] ++
            [both(TriggerSQL.create_trigger(qualified, :per_table))] ++
            [here(trigger("audit_copy", "events_eu", function_of("events")))] ++
            if(hand == :copy_off, do: [here(disable("events_eu", "audit_copy"))], else: [])

        config = config_for(%{"events" => masked})

        scenario("borrowed by a partition: #{hand}", steps, config, false)
      end

    borrowed ++ partition
  end

  # -- Building blocks -----------------------------------------------------

  defp scenario(name, steps, config, ready?) do
    expect = if ready?, do: :ready, else: :safe

    %{name: name, steps: steps, config: config, expect: expect}
  end

  defp both(statement), do: {:both, statement}
  defp here(statement), do: {:here, statement}

  defp config_for(tables) do
    for {table, options} <- tables,
        options != nil,
        into: %{},
        do: {"#{@schema}.#{table}", options}
  end

  defp q(table), do: ~s("#{@schema}".#{ident(table)})
  defp ident(name), do: ~s("#{String.replace(name, "\"", "\"\"")}")

  defp table(name, key \\ "PRIMARY KEY (id)") do
    key = if key == "", do: "", else: ", " <> key

    "CREATE TABLE #{q(name)} " <>
      "(id bigint NOT NULL, region text NOT NULL DEFAULT 'eu', note text#{key})"
  end

  defp partitioned(name) do
    "CREATE TABLE #{q(name)} (id bigint NOT NULL, region text NOT NULL DEFAULT 'eu', " <>
      "note text, PRIMARY KEY (id, region)) PARTITION BY LIST (region)"
  end

  defp tree do
    [
      both(partitioned("events")),
      both("CREATE TABLE #{q("events_eu")} PARTITION OF #{q("events")} FOR VALUES IN ('eu')"),
      both("CREATE TABLE #{q("events_us")} PARTITION OF #{q("events")} FOR VALUES IN ('us')")
    ]
  end

  defp create(table, options \\ []),
    do: TriggerSQL.create_trigger("#{@schema}.#{table}", :default, options)

  defp canonical_name(table), do: Naming.trigger_name(%{schema: @schema, table: table})

  defp global, do: StorageSchema.function("threadline_capture_changes")

  defp function_of(table),
    do: StorageSchema.function(Naming.function_name("#{@schema}.#{table}"))

  defp trigger(name, table, function, options \\ []) do
    on = if options[:raw], do: table, else: q(table)
    events = Keyword.get(options, :events, "INSERT OR UPDATE OR DELETE")
    level = Keyword.get(options, :level, "ROW")

    "CREATE TRIGGER #{ident(name)} AFTER #{events} ON #{on} FOR EACH #{level}" <>
      Keyword.get(options, :when, "") <>
      " EXECUTE FUNCTION #{function}(#{Keyword.get(options, :args, "")})"
  end

  defp disable(table, trigger), do: "ALTER TABLE #{q(table)} DISABLE TRIGGER #{ident(trigger)}"

  defp canonical(:none, _table), do: []

  defp canonical(state, table) when state in [:on, :off, :replica, :always, :hand_made] do
    case {state, safe?(table)} do
      {:hand_made, _safe} ->
        [here(create(table))]

      {_state, true} ->
        [both(create(table))] ++ switched(state, table)
    end
  end

  defp canonical(:when_never, table),
    do: [both(trigger(canonical_name(table), table, global(), when: @never))]

  defp canonical(:update_of, table) do
    events = "INSERT OR UPDATE OF region OR DELETE"
    [both(trigger(canonical_name(table), table, global(), events: events))]
  end

  defp canonical(:insert_only, table),
    do: [both(trigger(canonical_name(table), table, global(), events: "INSERT"))]

  defp canonical(:per_statement, table),
    do: [both(trigger(canonical_name(table), table, global(), level: "STATEMENT"))]

  # A trigger under a name of Threadline's that records only some changes.
  defp canonical(:old_insert_only, table),
    do: [both(trigger(old_name(table), table, global(), events: "INSERT"))]

  defp canonical(:old_insert_only_off, table),
    do: canonical(:old_insert_only, table) ++ [here(disable(table, old_name(table)))]

  defp canonical(:old_update_of, table) do
    events = "INSERT OR UPDATE OF region OR DELETE"
    [both(trigger(old_name(table), table, global(), events: events))]
  end

  defp canonical(:old_when, table),
    do: [both(trigger(old_name(table), table, global(), when: @never))]

  defp old_name(table), do: "threadline_audit_was_#{table}"

  defp safe?(table), do: table =~ ~r/\A[A-Za-z_][A-Za-z0-9_]*\z/

  defp switched(:on, _table), do: []

  defp switched(:always, table),
    do: [here("ALTER TABLE #{q(table)} ENABLE ALWAYS TRIGGER #{ident(canonical_name(table))}")]

  defp switched(:off, table), do: [here(disable(table, canonical_name(table)))]

  defp switched(:replica, table),
    do: [here("ALTER TABLE #{q(table)} ENABLE REPLICA TRIGGER #{ident(canonical_name(table))}")]

  defp hand(:none, _table), do: []
  defp hand(:copy, table), do: [here(trigger("audit_copy", table, global()))]
  defp hand(:copy_off, table), do: hand(:copy, table) ++ [here(disable(table, "audit_copy"))]

  defp hand(:copy_replica, table) do
    hand(:copy, table) ++
      [here("ALTER TABLE #{q(table)} ENABLE REPLICA TRIGGER audit_copy")]
  end

  defp hand(:copy_always, table) do
    hand(:copy, table) ++
      [here("ALTER TABLE #{q(table)} ENABLE ALWAYS TRIGGER audit_copy")]
  end

  defp hand(:two, table),
    do: hand(:copy, table) ++ [here(trigger("audit_copy_b", table, global()))]

  defp hand(:two_off, table) do
    hand(:two, table) ++ [here("ALTER TABLE #{q(table)} DISABLE TRIGGER ALL")]
  end

  # A hand trigger calling a function made with before-values for another table.
  defp hand(:other, table) do
    [
      both(
        TriggerSQL.install_function_for_table("#{@schema}.elsewhere", store_changed_from: true)
      ),
      here(trigger("audit_copy", table, function_of("elsewhere")))
    ]
  end

  defp hand(:when_copy, table),
    do: [here(trigger("audit_copy", table, global(), when: @never))]

  defp hand(:dollar, table), do: [here(trigger("x$threadline$y", table, global()))]

  defp hand(:quoted, table),
    do: [here(trigger(~S<audit "a"|b\ #{c}; """ é ? $1 %s>, table, global()))]

  defp hand(:long, table), do: [here(trigger(String.duplicate("n", 63), table, global()))]

  defp hand(:in_migrations, table), do: [both(trigger("audit_copy", table, global()))]

  defp capture_through([], table), do: [both(create(table))]

  defp capture_through(:older_trigger, table),
    do: [both(LegacyTriggerSQL.v0_10_2_create_trigger(@schema, table, "#{global()}()"))]

  defp capture_through(:older, table), do: older_release(table, store_changed_from: true)
  defp capture_through(:older_mask, table), do: older_release(table, mask: ["note"])

  defp capture_through(options, table) do
    qualified = "#{@schema}.#{table}"
    block = Keyword.take(options, [:mask])

    [
      both(TriggerSQL.install_function_for_table(qualified, options)),
      both(
        TriggerSQL.create_trigger(qualified, :per_table,
          redacted_columns: Keyword.get(block, :mask, [])
        )
      )
    ]
  end

  # A per-table function and a no-argument trigger as 0.10.2 wrote them.
  defp older_release(table, options) do
    name = Naming.function_name("#{@schema}.#{table}")
    storage = StorageSchema.get()

    [
      both(LegacyTriggerSQL.v0_10_2_install_function_for_table(name, storage, options)),
      both(LegacyTriggerSQL.v0_10_2_create_trigger(@schema, table, ~s|#{function_of(table)}()|))
    ]
  end

  defp moved_key(table) do
    [
      both("ALTER TABLE #{q(table)} DROP CONSTRAINT #{table}_pkey"),
      both("ALTER TABLE #{q(table)} ADD PRIMARY KEY (id, region)")
    ]
  end

  defp moved_partition_key do
    [
      both("ALTER TABLE #{q("events")} DROP CONSTRAINT events_pkey"),
      both("ALTER TABLE #{q("events")} ADD PRIMARY KEY (region, id, note)")
    ]
  end

  defp root(:none), do: []
  defp root(:on), do: [both(create("events"))]
  defp root(:off), do: root(:on) ++ [here(disable("events", canonical_name("events")))]
  defp root(:copy), do: [here(trigger("audit_top", "events", global()))]
  defp root(:copy_off), do: root(:copy) ++ [here(disable("events", "audit_top"))]
  defp root(:on_copy), do: root(:on) ++ root(:copy)
  defp root(:on_copy_off), do: root(:on) ++ root(:copy_off)
  defp root(:off_copy), do: root(:off) ++ root(:copy)

  defp root(:replica), do: root(:on) ++ [mode("events", canonical_name("events"), "REPLICA")]
  defp root(:always), do: root(:on) ++ [mode("events", canonical_name("events"), "ALWAYS")]
  defp root(:hand_made), do: [here(create("events"))]

  defp mode(table, trigger, mode),
    do: here("ALTER TABLE #{q(table)} ENABLE #{mode} TRIGGER #{ident(trigger)}")

  # The partition's own state: its copy of the trigger above it changed, or a
  # trigger of its own.
  defp leaf(state, root), do: partition(state, "events_eu", root)

  defp partition(:clone_off, table, root), do: [here(disable(table, above(root)))]
  defp partition(:clone_replica, table, root), do: [mode(table, above(root), "REPLICA")]
  defp partition(:clone_always, table, root), do: [mode(table, above(root), "ALWAYS")]
  defp partition(state, table, _root), do: partition_trigger(state, table)

  defp above(root) when root in [:copy, :copy_off], do: "audit_top"
  defp above(_root), do: canonical_name("events")

  defp partition_trigger(:none, _table), do: []
  defp partition_trigger(:own, table), do: [both(create(table))]

  defp partition_trigger(:own_off, table),
    do: [both(create(table)), here(disable(table, canonical_name(table)))]

  defp partition_trigger(:copy, table), do: [here(trigger("audit_copy", table, global()))]

  defp partition_trigger(:copy_off, table),
    do: partition_trigger(:copy, table) ++ [here(disable(table, "audit_copy"))]

  defp partition_trigger(:copy_replica, table),
    do: partition_trigger(:copy, table) ++ [mode(table, "audit_copy", "REPLICA")]

  defp partition_trigger(:copy_always, table),
    do: partition_trigger(:copy, table) ++ [mode(table, "audit_copy", "ALWAYS")]

  defp partition_trigger(:own_replica, table),
    do: [both(create(table)), mode(table, canonical_name(table), "REPLICA")]

  defp partition_trigger(:own_always, table),
    do: [both(create(table)), mode(table, canonical_name(table), "ALWAYS")]

  defp partition_trigger(:own_before_values, table),
    do: capture_through([store_changed_from: true], table)
end
