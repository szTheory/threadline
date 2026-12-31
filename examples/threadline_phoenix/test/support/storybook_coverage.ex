defmodule ThreadlinePhoenixWeb.StorybookCoverage do
  @moduledoc """
  What the operator surface ships, what Storybook covers, and the difference
  that `ThreadlinePhoenixWeb.StorybookCoverageManifest` does not list.

  `compare/3` and the `covered_*` functions are pure. The rest reads the compiled
  `:threadline` modules, the story files and the preview modules they call.
  Story references come from the story's syntax tree, not from a render, so that
  drawing a component inside something else never counts for it.
  """

  @app_root Path.expand("../..", __DIR__)
  @storybook_root Path.join(@app_root, "storybook")
  @preview_glob Path.join(@app_root, "lib/threadline_phoenix_web/storybook/**/*.ex")

  @surface Threadline.OperatorSurface
  @closing_phases [274, 275, 276]

  # Comparison

  @doc "Shared building blocks, as opposed to the patterns and areas under `Live.*`."
  def primitive?(module), do: not String.starts_with?(short(module), "Live.")

  @doc "The subject a component is listed under."
  def subject(%{module: module, name: name}), do: {:component, module, name}

  @doc """
  Problems between what exists, what stories cover and what the manifest lists.

  A manifest entry is `{subject, {:pending, phase}}` or `{subject, {:exempt, reason}}`.
  """
  def compare(inventory, covered, manifest) do
    existing = MapSet.new(inventory)
    listed = MapSet.new(manifest, &elem(&1, 0))

    missing =
      for subject <- inventory,
          not MapSet.member?(covered, subject),
          not MapSet.member?(listed, subject),
          do: {:missing, subject}

    stale =
      for {subject, kind} <- manifest,
          problem <- entry_problems(subject, kind, existing, covered),
          do: {problem, subject}

    repeated =
      for {subject, count} <- Enum.frequencies_by(manifest, &elem(&1, 0)),
          count > 1,
          do: {:duplicate, subject}

    missing ++ stale ++ repeated
  end

  defp entry_problems(subject, kind, existing, covered) do
    [
      unknown: not MapSet.member?(existing, subject),
      now_covered: MapSet.member?(covered, subject),
      blank_reason: blank_reason?(kind),
      unknown_phase: unknown_phase?(kind)
    ]
    |> Enum.filter(&elem(&1, 1))
    |> Enum.map(&elem(&1, 0))
  end

  defp blank_reason?({:exempt, reason}),
    do: not is_binary(reason) or String.trim(reason) == ""

  defp blank_reason?(_kind), do: false

  defp unknown_phase?({:pending, phase}), do: phase not in @closing_phases
  defp unknown_phase?(_kind), do: false

  @doc "A failure message naming each problem and what to do about it."
  def report(problems) do
    lines =
      Enum.map_join(problems, "\n", fn {problem, subject} -> "  " <> say(problem, subject) end)

    """
    #{length(problems)} Storybook coverage problem(s). The manifest is \
    test/support/storybook_coverage_manifest.ex.
    #{lines}
    """
  end

  defp say(:missing, subject),
    do:
      "#{label(subject)} has no story. Add a story for it, or add a `pending` " <>
        "(with the phase that closes it) or `exempt` (with a reason) entry to the manifest."

  defp say(:now_covered, subject),
    do: "#{label(subject)} now has a story. Delete its entry from the manifest."

  defp say(:unknown, subject),
    do: "#{label(subject)} is in the manifest but does not exist. Delete or correct the entry."

  defp say(:blank_reason, subject),
    do: "#{label(subject)} is exempt with a blank reason. Say why it needs no story."

  defp say(:unknown_phase, subject),
    do: "#{label(subject)} is pending without a closing phase. Use 274, 275 or 276."

  defp say(:duplicate, subject),
    do: "#{label(subject)} is listed twice. Keep one entry."

  defp label({:component, module, name}), do: "#{short(module)}.#{name}/1"

  defp short(module),
    do: module |> inspect() |> String.replace_prefix(inspect(@surface) <> ".", "")

  # The real tree

  @doc "Everything read from the compiled library and the story files."
  def read_tree do
    env = env(Enum.map(Path.wildcard(@preview_glob), &File.read!/1))

    %{components: components(), stories: stories(env), env: env}
  end

  @doc "Every public function component of every `Threadline.OperatorSurface` module."
  def components do
    for module <- surface_modules(),
        component <- components(module),
        do: component
  end

  defp surface_modules do
    prefix = Atom.to_string(@surface) <> "."

    Application.spec(:threadline, :modules)
    |> Enum.filter(&String.starts_with?(Atom.to_string(&1), prefix))
    |> Enum.filter(&Code.ensure_loaded?/1)
    |> Enum.sort()
  end

  # `__components__/0` lists only components that declare an `attr` or a slot.
  # The others are found in the source, so a new one cannot slip past.
  defp components(module) do
    declared =
      if function_exported?(module, :__components__, 0) do
        for {name, %{kind: :def, attrs: attrs}} <- module.__components__(),
            do: %{module: module, name: name, attrs: attrs}
      else
        []
      end

    declared_names = MapSet.new(declared, & &1.name)
    live? = function_exported?(module, :__live__, 0)

    bare =
      for name <- assigns_functions(module),
          not MapSet.member?(declared_names, name),
          not (live? and name == :render),
          do: %{module: module, name: name, attrs: []}

    Enum.sort_by(declared ++ bare, & &1.name)
  end

  defp assigns_functions(module) do
    module
    |> module_body()
    |> top_level_forms()
    |> Enum.flat_map(fn
      {:def, _, [head | _]} -> assigns_function(head)
      _ -> []
    end)
    |> Enum.uniq()
  end

  defp assigns_function({:when, _, [head, _guard]}), do: assigns_function(head)

  defp assigns_function({name, _, [argument]}) when is_atom(name),
    do: if(binds_assigns?(argument), do: [name], else: [])

  defp assigns_function(_head), do: []

  defp binds_assigns?({:assigns, _, context}) when is_atom(context), do: true

  defp binds_assigns?({operator, _, [left, right]}) when operator in [:=, :\\],
    do: binds_assigns?(left) or binds_assigns?(right)

  defp binds_assigns?(_argument), do: false

  defp module_body(module) do
    source = module.module_info(:compile)[:source] |> List.to_string()

    {^module, body} =
      source |> File.read!() |> parse(source) |> module_bodies() |> List.keyfind(module, 0)

    body
  end

  # Stories

  @doc "What story references are resolved against: the preview modules and delegates."
  def env(preview_sources) do
    previews =
      for source <- preview_sources,
          {module, body} <- source |> parse("preview") |> module_bodies(),
          into: %{},
          do: {module, file_context(module, body)}

    %{previews: previews, delegates: delegates()}
  end

  defp delegates do
    for module <- surface_modules(),
        context = file_context(module, module_body(module)),
        {:defdelegate, _, [{name, _, _}, options]} <- top_level_forms(module_body(module)),
        into: %{} do
      target = expand(Keyword.fetch!(options, :to), context.aliases)
      {{module, name}, {target, Keyword.get(options, :as, name)}}
    end
  end

  defp stories(env) do
    for path <- Path.wildcard(Path.join(@storybook_root, "**/*.story.exs")) do
      read_story(Path.relative_to(path, @storybook_root), File.read!(path), env)
    end
  end

  @doc "What one story file declares through `def function`."
  def read_story(relative_path, source, env) do
    [{module, body} | _] = source |> parse(relative_path) |> module_bodies()
    context = file_context(module, body)

    %{
      path: relative_path,
      module: module,
      declares: declared_target(context, env)
    }
  end

  # `def function, do: &Mod.name/1`. A Storybook adapter that only passes its
  # assigns on counts as the component it passes them to.
  defp declared_target(context, env) do
    case Map.get(context.functions, :function) do
      [{[], {:&, _, [{:/, _, [{{:., _, [module, name]}, _, []}, 1]}]}}] ->
        through_adapter({expand(module, context.aliases), name}, env)

      _ ->
        nil
    end
  end

  defp through_adapter({module, name} = target, env) do
    with %{} = preview <- env.previews[module],
         [{[{var, _, _}], {{:., _, [inner, inner_name]}, _, [{var, _, _}]}}] <-
           preview.functions[name] do
      through_adapter({expand(inner, preview.aliases), inner_name}, env)
    else
      _ -> Map.get(env.delegates, target, target)
    end
  end

  # A primitive is covered only by the story that declares `def function` for it.
  @doc "The component subjects the stories cover."
  def covered_components(components, stories) do
    declared = MapSet.new(stories, & &1.declares)

    for component <- components,
        MapSet.member?(declared, {component.module, component.name}),
        into: MapSet.new(),
        do: subject(component)
  end

  def with_variations(story, _variations), do: story
  def variants(_components), do: []
  def slot_values(_components), do: []
  def covered_variants(_variants, _stories), do: MapSet.new()
  def live_screens(_routes), do: []
  def covered_screens(_screens, _folders, _story_folders), do: MapSet.new()
  def folder_problems(_screens, _folders, _story_folders), do: []
  def problems(_tree, _manifest, _folders), do: []

  # Source reading

  defp parse(source, file), do: Code.string_to_quoted!(source, file: file)

  # Each `defmodule` in a tree, with nested names joined to their parent.
  defp module_bodies(ast, parent \\ [])

  defp module_bodies({:defmodule, _, [{:__aliases__, _, parts}, [do: body]]}, parent) do
    parts = parent ++ parts
    [{Module.concat(parts), body} | module_bodies(body, parts)]
  end

  defp module_bodies({left, _, right}, parent),
    do: module_bodies(left, parent) ++ module_bodies(right, parent)

  defp module_bodies({left, right}, parent),
    do: module_bodies(left, parent) ++ module_bodies(right, parent)

  defp module_bodies(list, parent) when is_list(list),
    do: Enum.flat_map(list, &module_bodies(&1, parent))

  defp module_bodies(_leaf, _parent), do: []

  defp top_level_forms({:__block__, _, forms}), do: forms
  defp top_level_forms(form), do: [form]

  # A module's aliases and its functions, each as `{arguments, body}` clauses.
  defp file_context(module, body) do
    functions =
      body
      |> top_level_forms()
      |> Enum.flat_map(fn
        {kind, _, [head, [{:do, clause} | _]]} when kind in [:def, :defp] -> clause(head, clause)
        _ -> []
      end)
      |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))

    %{module: module, aliases: aliases(body), functions: functions}
  end

  defp clause({:when, _, [head, _guard]}, body), do: clause(head, body)
  defp clause({name, _, arguments}, body), do: [{name, {arguments || [], body}}]

  defp aliases(body) do
    body
    |> Macro.prewalk(%{}, fn
      {:alias, _, [{{:., _, [base, :{}]}, _, names}]} = node, acc ->
        {:__aliases__, _, prefix} = base

        {node,
         Enum.reduce(names, acc, fn {:__aliases__, _, parts}, acc ->
           put_alias(acc, prefix ++ parts, List.last(parts))
         end)}

      {:alias, _, [{:__aliases__, _, parts}]} = node, acc ->
        {node, put_alias(acc, parts, List.last(parts))}

      {:alias, _, [{:__aliases__, _, parts}, [as: {:__aliases__, _, [as]}]]} = node, acc ->
        {node, put_alias(acc, parts, as)}

      node, acc ->
        {node, acc}
    end)
    |> elem(1)
  end

  defp put_alias(aliases, parts, as),
    do: Map.put(aliases, as, expand({:__aliases__, [], parts}, aliases))

  defp expand({:__aliases__, _, [head | rest]}, aliases) when is_atom(head) do
    case aliases do
      %{^head => module} -> Module.concat([module | rest])
      _ -> Module.concat([head | rest])
    end
  end

  defp expand({:__MODULE__, _, _}, _aliases), do: nil
  defp expand(other, _aliases), do: other
end
