defmodule Threadline.OperatorUiRulesDocContractTest do
  @moduledoc """
  One set of operator UI rules, written once (SWP-01).

  `DESIGN-SYSTEM.md` says how screen states are laid out and which controls a
  static preview shows. The review checklist links to that section. It used to
  state both rules a second time, the other way round.

  The checklist lives under `.planning`, which the planning-independence
  verifier removes, so the checklist is read only while that directory exists.
  The design system is always read.
  """
  use ExUnit.Case, async: true
  @moduletag :repo_contract

  @root Path.expand("../..", __DIR__)
  @design_system Path.join(@root, "DESIGN-SYSTEM.md")
  @planning Path.join(@root, ".planning")
  @checklist Path.join(@planning, "conventions/operator-ui-review-checklist.md")

  @heading "## Screen states and Storybook conventions"
  @link "](../../DESIGN-SYSTEM.md#screen-states-and-storybook-conventions)"

  # What the section has to say, one entry per part of the two rules.
  @rules [
    "**A screen is a folder with one story per situation.**",
    "**A section or pattern uses the state button group.**",
    "**A preview shows its screen's controls.**",
    "enabled-looking and inert",
    "Disable a control only when the real one is disabled",
    "Add none the screen lacks, and remove none because a preview cannot act."
  ]

  # The checklist's two old gates, each the sentence that contradicted the rule.
  @replaced [
    "No separate story per state of the same screen",
    "Remove disabled, dead, or decorative actions from static previews"
  ]

  # One link for each of the two rules.
  @links_needed 2

  test "the design system states the screen state and preview control rules" do
    assert missing_rules(File.read!(@design_system)) == []
  end

  test "the review checklist links the rules and restates neither old gate" do
    # The planning-independence verifier runs without this directory.
    if File.dir?(@planning) do
      assert File.regular?(@checklist), "#{Path.relative_to(@checklist, @root)} is missing"
      assert checklist_errors(File.read!(@checklist)) == []
    end
  end

  test "the checks fail on each old gate, a missing link and a missing rule" do
    linked =
      String.duplicate(
        "- [ ] A gate, see [the rule](../../DESIGN-SYSTEM.md" <>
          "#screen-states-and-storybook-conventions).\n",
        @links_needed
      )

    assert checklist_errors(linked) == []

    for sentence <- @replaced do
      # Wrapped onto a second line, as an editor would leave it.
      wrapped = String.replace(sentence, " ", "\n  ", global: false)
      assert checklist_errors(linked <> wrapped) == ["restates: " <> sentence]
    end

    assert checklist_errors("- [ ] A gate with no link.\n") == [
             "links the rules 0 times, needs #{@links_needed}"
           ]

    stated = Enum.join([@heading | @rules], "\n")
    assert missing_rules("intro\n" <> stated <> "\n## Next\n") == []

    for rule <- @rules do
      without = "intro\n" <> String.replace(stated, rule, "") <> "\n## Next\n" <> rule
      assert missing_rules(without) == [rule]
    end
  end

  defp missing_rules(markdown) do
    section = section(markdown)
    Enum.reject(@rules, &String.contains?(section, &1))
  end

  # The text under the heading, up to the next heading of its level.
  defp section(markdown) do
    case String.split(markdown, "\n" <> @heading <> "\n", parts: 2) do
      [_before, rest] -> rest |> String.split("\n## ", parts: 2) |> hd() |> one_line()
      _ -> ""
    end
  end

  defp checklist_errors(markdown) do
    text = one_line(markdown)

    restated =
      for sentence <- @replaced, String.contains?(text, sentence), do: "restates: " <> sentence

    links = length(String.split(text, @link)) - 1

    if links < @links_needed,
      do: restated ++ ["links the rules #{links} times, needs #{@links_needed}"],
      else: restated
  end

  defp one_line(text), do: String.replace(text, ~r/\s+/, " ")
end
