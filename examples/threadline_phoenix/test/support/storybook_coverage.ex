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
  # A pattern or area counts only when a story at one of these levels names it.
  @area_folders ~w(components groups sections)
  # The tags a story template uses for "the component in `def function`".
  @variation_tags [:"psb-variation", :"psb-variation-group"]

  @comment ~r/<%!--.*?--%>|<!--.*?-->/s
  @tag ~r/<(\.|(?:[A-Z]\w*\.)+)([a-z_][\w?!-]*)((?:[^>"'{]|"[^"]*"|'[^']*'|\{(?:[^{}]|\{(?:[^{}]|\{[^{}]*\})*\})*\})*)>/
  @literal_attribute ~r/(?<![\w:.-])([a-z_]+)=(?:"([^"]*)"|\{\s*:([a-z_]+)\s*\}|\{\s*"([^"]*)"\s*\})/

  # Comparison

  @doc "Shared building blocks, as opposed to the patterns and areas under `Live.*`."
  def primitive?(module), do: not String.starts_with?(short(module), "Live.")

  @doc "The subject a component or a variant is listed under."
  def subject(%{value: value} = variant),
    do: {:variant, variant.module, variant.name, variant.attr, value}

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

  defp say(:missing, {:screen, _, _} = subject),
    do:
      "#{label(subject)} has no story. Add a folder with a story under storybook/screens/ " <>
        "and map it in `screen_folders/0`, or add a `pending` or `exempt` entry to the manifest."

  defp say(:unmapped_folder, folder),
    do:
      "storybook/screens/#{folder} holds stories but no route maps to it. " <>
        "Add the route it shows to `screen_folders/0` in the manifest."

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

  defp label({:variant, module, name, attr, value}),
    do: "#{label({:component, module, name})} #{attr}=#{inspect(value)}"

  defp label({:screen, module, action}), do: "screen #{short(module)} #{inspect(action)}"

  defp short(module),
    do: module |> inspect() |> String.replace_prefix(inspect(@surface) <> ".", "")

  # The real tree

  @doc "Everything read from the compiled library and the story files."
  def read_tree do
    env = env(Enum.map(Path.wildcard(@preview_glob), &File.read!/1))

    %{
      components: components(),
      stories: stories(env),
      screens: live_screens(ThreadlinePhoenixWeb.Router.__routes__()),
      screen_folders: story_folders(),
      env: env
    }
  end

  @doc "Every problem in a tree read by `read_tree/0`, given the manifest."
  def problems(tree, manifest, folders) do
    variants = variants(tree.components)

    inventory = Enum.map(tree.components ++ variants, &subject/1) ++ tree.screens

    covered =
      tree.components
      |> covered_components(tree.stories)
      |> MapSet.union(covered_variants(variants, tree.stories))
      |> MapSet.union(covered_screens(tree.screens, folders, tree.screen_folders))

    Enum.uniq(
      compare(inventory, covered, manifest) ++
        folder_problems(tree.screens, folders, tree.screen_folders)
    )
  end

  @doc "Every non-nil value of every `values:` attribute."
  def variants(components) do
    for %{module: module, name: name, attrs: attrs} <- components,
        %{name: attr, opts: opts} <- attrs,
        value <- Keyword.get(opts, :values, []),
        not is_nil(value),
        do: %{module: module, name: name, attr: attr, value: value, default: opts[:default]}
  end

  @doc "Slot attributes with declared values. `variants/1` does not read them."
  def slot_values(components) do
    for %{module: module, name: name, slots: slots} <- components,
        %{name: slot, attrs: attrs} <- slots,
        %{name: attr, opts: opts} <- attrs,
        Keyword.has_key?(opts, :values),
        do: {module, name, slot, attr}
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
        for {name, %{kind: :def, attrs: attrs, slots: slots}} <- module.__components__(),
            do: %{module: module, name: name, attrs: attrs, slots: slots}
      else
        []
      end

    declared_names = MapSet.new(declared, & &1.name)
    live? = function_exported?(module, :__live__, 0)

    bare =
      for name <- assigns_functions(module),
          not MapSet.member?(declared_names, name),
          not (live? and name == :render),
          do: %{module: module, name: name, attrs: [], slots: []}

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
      relative = Path.relative_to(path, @storybook_root)

      relative |> read_story(File.read!(path), env) |> with_variations(variations(relative))
    end
  end

  # Variations are often built from lists and fixtures, so they are read from the
  # compiled story, not from its source.
  defp variations(relative_path) do
    entry = String.replace_suffix(relative_path, ".story.exs", "")
    {:ok, module} = ThreadlinePhoenixWeb.Storybook.load_story(entry)
    true = Code.ensure_loaded?(module)

    if function_exported?(module, :variations, 0), do: module.variations(), else: []
  end

  @doc """
  What one story file declares, names and sets: the `def function` target, every
  component it draws, and the literal attribute values on those tags.
  """
  def read_story(relative_path, source, env) do
    [{module, body} | _] = source |> parse(relative_path) |> module_bodies()
    context = file_context(module, body)
    declares = declared_target(context, env)
    {references, sets} = drawn(body, context, env, declares, MapSet.new())

    %{
      path: relative_path,
      dir: relative_path |> Path.split() |> hd(),
      module: module,
      declares: declares,
      references: references,
      sets: sets
    }
  end

  @doc "Adds the attribute values a component story's variations set."
  def with_variations(%{declares: {module, name}} = story, variations) do
    sets =
      for variation <- flatten(variations),
          {attr, value} <- variation.attributes,
          into: story.sets,
          do: {module, name, attr, value}

    %{story | sets: sets}
  end

  def with_variations(story, _variations), do: story

  defp flatten(variations) do
    Enum.flat_map(variations, fn
      %{variations: grouped} -> grouped
      variation -> [variation]
    end)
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

  # What a piece of source draws. A call into a preview module is followed into
  # that one function; a call into the library is recorded and not followed.
  defp drawn(ast, context, env, declares, seen) do
    ast
    |> calls(context)
    |> Enum.reduce(nothing(), fn call, acc ->
      merge(acc, resolve(call, context, env, declares, seen))
    end)
  end

  defp nothing, do: {MapSet.new(), MapSet.new()}

  defp merge({references, sets}, {more_references, more_sets}),
    do: {MapSet.union(references, more_references), MapSet.union(sets, more_sets)}

  defp resolve({{:local, tag}, attributes}, _context, _env, {module, name}, _seen)
       when tag in @variation_tags do
    {MapSet.new(), MapSet.new(attributes, fn {attr, value} -> {module, name, attr, value} end)}
  end

  defp resolve({{:local, name}, attributes}, context, env, declares, seen) do
    cond do
      not Map.has_key?(context.functions, name) ->
        context.imports
        |> Enum.filter(&(Code.ensure_loaded?(&1) and function_exported?(&1, name, 1)))
        |> Enum.reduce(nothing(), fn module, acc ->
          call = {{:remote, module, name}, attributes}
          merge(acc, resolve(call, context, env, declares, seen))
        end)

      Map.has_key?(env.previews, context.module) ->
        resolve({{:remote, context.module, name}, attributes}, context, env, declares, seen)

      # A story's own function: its body is already part of the story.
      true ->
        nothing()
    end
  end

  defp resolve({{:remote, module, name}, attributes}, _context, env, declares, seen) do
    {module, name} = Map.get(env.delegates, {module, name}, {module, name})

    case env.previews[module] do
      nil ->
        {MapSet.new([{module, name}]),
         MapSet.new(attributes, fn {attr, value} -> {module, name, attr, value} end)}

      preview ->
        if MapSet.member?(seen, {module, name}) do
          nothing()
        else
          bodies = for {_arguments, body} <- Map.get(preview.functions, name, []), do: body
          drawn(bodies, preview, env, declares, MapSet.put(seen, {module, name}))
        end
    end
  end

  # Remote and local calls in code, and component tags in HEEx: `~H`, `template`
  # and `slots` strings. Other strings, such as documentation, are not read.
  defp calls(ast, context) do
    ast
    |> Macro.prewalk([], fn
      {:sigil_H, _, [{:<<>>, _, _} = text, _]} = node, acc ->
        {node, tags(text, context) ++ acc}

      {:def, _, [{:template, _, _}, body]} = node, acc ->
        {node, tags(body, context) ++ acc}

      {key, value} = node, acc when key in [:template, :slots] ->
        {node, tags(value, context) ++ acc}

      {{:., _, [{:__aliases__, _, _} = module, name]}, _, _} = node, acc when is_atom(name) ->
        {node, [{{:remote, expand(module, context.aliases), name}, []} | acc]}

      {name, _, arguments} = node, acc when is_atom(name) and is_list(arguments) ->
        {node, [{{:local, name}, []} | acc]}

      node, acc ->
        {node, acc}
    end)
    |> elem(1)
  end

  defp tags(ast, context) do
    text = ast |> strings() |> String.replace(@comment, "")

    for [_, prefix, name, attributes] <- Regex.scan(@tag, text) do
      {tag_target(prefix, String.to_atom(name), context), literal_attributes(attributes)}
    end
  end

  defp tag_target(".", name, _context), do: {:local, name}

  defp tag_target(prefix, name, context) do
    parts = prefix |> String.split(".", trim: true) |> Enum.map(&String.to_atom/1)

    {:remote, expand({:__aliases__, [], parts}, context.aliases), name}
  end

  defp strings(ast) do
    ast
    |> Macro.prewalk([], fn
      text, acc when is_binary(text) -> {text, [text | acc]}
      node, acc -> {node, acc}
    end)
    |> elem(1)
    |> Enum.reverse()
    |> Enum.join("\n")
  end

  defp literal_attributes(text) do
    for [_, name | forms] <- Regex.scan(@literal_attribute, text) do
      {String.to_atom(name), literal(forms)}
    end
  end

  defp literal([string]), do: string
  defp literal(["", atom]), do: String.to_atom(atom)
  defp literal(["", "", string]), do: string

  # Coverage

  @doc "The component subjects the stories cover."
  def covered_components(components, stories) do
    for component <- components,
        owners(stories, {component.module, component.name}) != [],
        into: MapSet.new(),
        do: subject(component)
  end

  @doc """
  The variant subjects the stories cover: the component has a story, and the
  value is its default or one of its stories sets it.
  """
  def covered_variants(variants, stories) do
    for variant <- variants,
        owners = owners(stories, {variant.module, variant.name}),
        owners != [],
        variant.value == variant.default or Enum.any?(owners, &sets?(&1, variant)),
        into: MapSet.new(),
        do: subject(variant)
  end

  defp sets?(story, variant),
    do: MapSet.member?(story.sets, {variant.module, variant.name, variant.attr, variant.value})

  # A primitive's stories declare `def function` for it. A pattern or area is
  # also covered by a components, groups or sections story that draws it.
  defp owners(stories, {module, _name} = component) do
    if primitive?(module) do
      Enum.filter(stories, &(&1.declares == component))
    else
      Enum.filter(stories, fn story ->
        story.dir in @area_folders and
          (story.declares == component or MapSet.member?(story.references, component))
      end)
    end
  end

  # Screens

  @doc "The live routes under `/audit`, one per module and live action."
  def live_screens(routes) do
    for %{path: path, metadata: %{phoenix_live_view: live_view}} <- routes,
        path == "/audit" or String.starts_with?(path, "/audit/"),
        uniq: true,
        do: {:screen, elem(live_view, 0), elem(live_view, 1)}
  end

  # The folders under storybook/screens that hold a story themselves.
  defp story_folders do
    root = Path.join(@storybook_root, "screens")

    for path <- Path.wildcard(Path.join(root, "**/*.story.exs")),
        into: MapSet.new(),
        do: path |> Path.dirname() |> Path.relative_to(root)
  end

  @doc "The screens whose mapped folder holds a story."
  def covered_screens(screens, folders, story_folders) do
    for {:screen, module, action} = screen <- screens,
        MapSet.member?(story_folders, folders[{module, action}]),
        into: MapSet.new(),
        do: screen
  end

  @doc """
  Story folders that no route maps to, and mappings for routes that are gone.
  Without the first, a screen could get its story and stay listed as pending.
  """
  def folder_problems(screens, folders, story_folders) do
    owned = MapSet.new(Map.values(folders))
    routes = MapSet.new(screens)

    unmapped =
      for folder <- Enum.sort(story_folders),
          not MapSet.member?(owned, folder),
          do: {:unmapped_folder, folder}

    gone =
      for {{module, action}, _folder} <- Enum.sort(folders),
          screen = {:screen, module, action},
          not MapSet.member?(routes, screen),
          do: {:unknown, screen}

    unmapped ++ gone
  end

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

    aliases = story_aliases(functions, aliases(body))

    %{
      module: module,
      aliases: aliases,
      imports: imports(body, functions, aliases),
      functions: functions
    }
  end

  # PhoenixStorybook's `def aliases` and `def imports` apply to template strings.
  defp story_aliases(functions, aliases) do
    functions
    |> Map.get(:aliases, [])
    |> Enum.flat_map(fn {_arguments, body} -> module_nodes(body) end)
    |> Enum.reduce(aliases, fn {:__aliases__, _, parts}, acc ->
      put_alias(acc, parts, List.last(parts))
    end)
  end

  defp imports(body, functions, aliases) do
    imported =
      body
      |> Macro.prewalk([], fn
        {:import, _, [{:__aliases__, _, _} = module | _]} = node, acc -> {node, [module | acc]}
        node, acc -> {node, acc}
      end)
      |> elem(1)

    listed =
      functions
      |> Map.get(:imports, [])
      |> Enum.flat_map(fn {_arguments, body} -> module_nodes(body) end)

    Enum.map(imported ++ listed, &expand(&1, aliases))
  end

  defp module_nodes(ast) do
    ast
    |> Macro.prewalk([], fn
      {:__aliases__, _, _} = node, acc -> {node, [node | acc]}
      node, acc -> {node, acc}
    end)
    |> elem(1)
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
