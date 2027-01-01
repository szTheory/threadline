defmodule ThreadlinePhoenixWeb.StorybookScreenStates do
  @moduledoc """
  What is wrong with a table of screen states (CAT-04). The table itself is in
  `storybook_screen_states_test.exs`, which says what a row and a state hold.

  Everything here is read through `io/0`, so the checker can be given made-up
  stories and test files.
  """
  alias ThreadlinePhoenixWeb.StorybookRender

  @kinds [:normal, :empty, :loading, :error, :denied, :missing, :long, :scoped]

  # Totals a screen prints. Each one needs a `counts` entry, so that the page
  # draws as many things as it says it does.
  @totals [~r/\bShowing (\d[\d,]*) of\b/, ~r/\b(\d[\d,]*) audit changes?\b/]

  # The repository root: a proof names a mounted test file from there.
  @root Path.expand("../../../..", __DIR__)
  @screens Path.expand("../../storybook/screens", __DIR__)

  def kinds, do: @kinds

  @doc """
  How the checker reads: the story names in a screen folder, a story drawn
  whole, a proof file and an area story's states.
  """
  def io do
    %{stories: &stories/1, page: &page/1, proof: &proof/1, area: &area_state?/2}
  end

  defp stories(folder) do
    [@screens, folder, "*.story.exs"]
    |> Path.join()
    |> Path.wildcard()
    |> Enum.map(&Path.basename(&1, ".story.exs"))
    |> Enum.sort()
  end

  defp page(path), do: StorybookRender.render_page(path)

  defp proof(file) do
    case File.read(Path.join(@root, file)) do
      {:ok, source} -> {:ok, read_proof(source)}
      {:error, _} -> :error
    end
  end

  defp area_state?(story, state_id) do
    case StorybookRender.read_story(story) do
      {:ok, %{states: states}} -> Map.has_key?(states, state_id)
      :error -> false
    end
  end

  @doc """
  Whether a test file mounts a screen, and the words each of its tests asserts.
  A word inside a `refute`, or behind a negation, is not asserted.
  """
  def read_proof(source) do
    {_, found} =
      source
      |> Code.string_to_quoted!()
      |> Macro.prewalk(%{mounted?: false, tests: %{}}, fn
        {:live, _, args} = node, found when is_list(args) ->
          {node, %{found | mounted?: true}}

        {:test, _, [name | body]} = node, found when is_binary(name) ->
          words = asserted(body)
          {node, %{found | tests: Map.update(found.tests, name, words, &(&1 ++ words))}}

        node, found ->
          {node, found}
      end)

    found
  end

  defp asserted(body) do
    {_, words} =
      Macro.prewalk(body, [], fn
        {:assert, _, [expression | _]} = node, words -> {node, literals(expression) ++ words}
        node, words -> {node, words}
      end)

    words
  end

  defp literals(expression) do
    {_, found} =
      Macro.prewalk(expression, [], fn
        {negation, _, _}, found when negation in [:!, :not, :!=, :!==] -> {nil, found}
        text, found when is_binary(text) -> {text, [StorybookRender.unescape(text) | found]}
        node, found -> {node, found}
      end)

    found
  end

  @doc """
  What the table leaves out: a screen folder with no row, and a screen story no
  state lists. `problems/2` reads only the folders that have a row.
  """
  def missing(rows, folders, stories) do
    screens = MapSet.new(rows, & &1.screen)
    listed = MapSet.new(for row <- rows, state <- row.states, do: "#{row.screen}/#{state.story}")

    for(folder <- folders, not MapSet.member?(screens, folder), do: {:no_row, folder}) ++
      for(story <- stories, not MapSet.member?(listed, story), do: {:story_in_no_state, story})
  end

  @doc "Every screen story on disk, as its folder and name."
  def screen_stories do
    @screens
    |> Path.join("**/*.story.exs")
    |> Path.wildcard()
    |> Enum.map(&(&1 |> Path.relative_to(@screens) |> String.replace_suffix(".story.exs", "")))
    |> Enum.sort()
  end

  @doc "Every problem in the table, in no particular order."
  def problems(rows, io \\ io()) do
    Enum.flat_map(rows, fn row ->
      pages = Map.new(row.states, &{&1.story, io.page.("screens/#{row.screen}/#{&1.story}")})

      kind_problems(row, rows, io) ++
        Enum.flat_map(row.states, &state_problems(row.screen, &1, pages[&1.story], io)) ++
        table_problems(row) ++
        story_problems(row, io) ++
        Enum.flat_map(pages, fn {story, page} -> drawn_problems(row, story, page) end)
    end)
  end

  defp kind_problems(%{screen: screen, kinds: answers, states: states}, rows, io) do
    ids = MapSet.new(states, & &1.id)

    missing = for kind <- @kinds, not Keyword.has_key?(answers, kind), do: kind

    Enum.map(missing, &{:missing_kind, screen, &1}) ++
      Enum.flat_map(answers, fn
        {kind, _} when kind not in @kinds ->
          [{:unknown_kind, screen, kind}]

        {kind, {:cannot, reason}} ->
          if is_binary(reason) and String.trim(reason) != "",
            do: [],
            else: [{:blank_reason, screen, kind}]

        {_kind, {:area, story, state_id}} ->
          if io.area.(story, state_id),
            do: [],
            else: [{:no_area_state, screen, story, state_id}]

        {_kind, {:screen, other, state_id}} ->
          if other != screen and shows?(rows, other, state_id),
            do: [],
            else: [{:no_screen_state, screen, other, state_id}]

        {kind, []} ->
          [{:empty_kind, screen, kind}]

        {kind, named} ->
          for id <- List.wrap(named), not MapSet.member?(ids, id) do
            {:unknown_state, screen, kind, id}
          end
      end)
  end

  defp shows?(rows, screen, state_id) do
    Enum.any?(rows, fn row ->
      row.screen == screen and Enum.any?(row.states, &(&1.id == state_id))
    end)
  end

  defp state_problems(screen, state, page, io) do
    own = fn problem, detail -> {problem, screen, state.id, detail} end

    story =
      case page do
        :error ->
          [{:no_story, screen, state.id}]

        {:ok, page} ->
          text = StorybookRender.screen_text(page.html)

          for word <- state.words,
              not String.contains?(text, word),
              do: own.(:words_absent, word)
      end

    words = if state.words == [], do: [{:no_words, screen, state.id}], else: []

    from =
      if defined?(state.from), do: [], else: [own.(:unknown_from, state.from)]

    words ++ story ++ from ++ proof_problems(state, io.proof.(elem(state.proof, 0)), own)
  end

  defp proof_problems(%{proof: {file, _}}, :error, own), do: [own.(:no_proof_file, file)]

  defp proof_problems(%{proof: {file, name}, words: words}, {:ok, proof}, own) do
    mounted = if proof.mounted?, do: [], else: [own.(:proof_not_mounted, file)]

    asserted =
      case Map.fetch(proof.tests, name) do
        :error ->
          [own.(:unknown_test, name)]

        {:ok, literals} ->
          for word <- words,
              not Enum.any?(literals, &String.contains?(&1, word)),
              do: own.(:unproven_word, word)
      end

    mounted ++ asserted
  end

  # A function the library defines, private ones included.
  defp defined?({module, function}) do
    String.starts_with?(Atom.to_string(module), "Elixir.Threadline.") and
      Code.ensure_loaded?(module) and
      List.keymember?(module.module_info(:functions), function, 0)
  end

  defp table_problems(%{screen: screen, states: states} = row) do
    stray =
      for {story, _, _} <- Map.get(row, :counts, []),
          not Enum.any?(states, &(&1.story == story)) do
        {:count_without_state, screen, story}
      end

    repeated =
      for {id, count} <- Enum.frequencies_by(states, & &1.id), count > 1 do
        {:duplicate_state, screen, id}
      end

    same =
      for {_, [_, _ | _] = alike} <- Enum.group_by(states, &Enum.sort(&1.words), & &1.id) do
        {:same_words, screen, alike}
      end

    stray ++ repeated ++ same
  end

  defp story_problems(%{screen: screen, states: states}, io) do
    listed = Enum.frequencies_by(states, & &1.story)

    unlisted =
      for story <- io.stories.(screen), not Map.has_key?(listed, story) do
        {:unlisted_story, screen, story}
      end

    twice = for {story, count} <- listed, count > 1, do: {:listed_twice, screen, story}

    unlisted ++ twice
  end

  defp drawn_problems(_row, _story, :error), do: []

  defp drawn_problems(%{screen: screen} = row, story, {:ok, page}) do
    ids =
      for {id, count} <- Enum.frequencies(page.ids), count > 1 do
        {:duplicate_element_id, screen, story, id}
      end

    counts = for {^story, number, selector} <- Map.get(row, :counts, []), do: {number, selector}

    wrong =
      for {number, selector} <- counts,
          found = StorybookRender.match_count(page.html, selector),
          found != number do
        {:wrong_count, screen, story, number, selector, found}
      end

    counted = MapSet.new(counts, &elem(&1, 0))

    uncounted =
      for number <- totals(page.html), number >= 2, not MapSet.member?(counted, number) do
        {:uncounted_total, screen, story, number}
      end

    ids ++ wrong ++ uncounted
  end

  defp totals(html) do
    # Removing a tag joins the words on either side of it, so space them first.
    text = html |> String.replace("<", " <") |> StorybookRender.screen_text()

    for total <- @totals, [_, number] <- Regex.scan(total, text), uniq: true do
      number |> String.replace(",", "") |> String.to_integer()
    end
  end
end
