defmodule ThreadlinePhoenixWeb.Storybook.Components.Guides.OverlaysStory do
  use PhoenixStorybook.Story, :page

  def doc do
    "Browse dialogs, drawers, and other overlays."
  end

  def source_doc do
    """
    Overlay component directory

    Open one production component at a time. Each component story owns its variations, fixture
    notes, and local preview controls:

    - [Toast](/dev/storybook/components/overlays/toast)
    - [Reconnect Banner](/dev/storybook/components/overlays/reconnect_banner)
    - [Tooltip](/dev/storybook/components/overlays/tooltip)
    - [Popover](/dev/storybook/components/overlays/popover)
    - [Dropdown](/dev/storybook/components/overlays/dropdown)
    - [Accordion](/dev/storybook/components/overlays/accordion)
    - [Modal](#{storybook_route_for_source_ref!("storybook-overlay-modal-owner")})
    - [Drawer](#{storybook_route_for_source_ref!("storybook-overlay-drawer-owner")})

    Tabs and Segmented Control are page controls with their own focused stories: [Tabs](/dev/storybook/components/page/tabs)
    and [Segmented Control](/dev/storybook/components/page/segmented_control).

    Storybook documentation only. These static component previews use deterministic Storybook content.
    They do not establish mounted authorization, keyboard focus lifecycle, host routing, refresh,
    exports, or mutations.
    """
  end

  def render(assigns) do
    ~H"""
    <nav aria-label="Related stories" class="psb psb-doc" data-storybook-guide>
      <ul>
        <li><a href="/dev/storybook/components/overlays/toast">Toast</a></li>
        <li><a href="/dev/storybook/components/overlays/reconnect_banner">Reconnect Banner</a></li>
        <li><a href="/dev/storybook/components/overlays/tooltip">Tooltip</a></li>
        <li><a href="/dev/storybook/components/overlays/popover">Popover</a></li>
        <li><a href="/dev/storybook/components/overlays/dropdown">Dropdown</a></li>
        <li><a href="/dev/storybook/components/overlays/accordion">Accordion</a></li>
        <li><a href="/dev/storybook/components/overlays/modal">Modal</a></li>
        <li><a href="/dev/storybook/components/overlays/drawer">Drawer</a></li>
        <li><a href="/dev/storybook/components/page/tabs">Tabs</a></li>
        <li><a href="/dev/storybook/components/page/segmented_control">Segmented Control</a></li>
      </ul>
    </nav>
    """
  end

  defp storybook_route_for_source_ref!(source_ref_id) do
    inventory_path = Path.expand("../../../e2e/support/operator-journey-inventory.json", __DIR__)
    inventory = inventory_path |> File.read!() |> Jason.decode!()

    route =
      with %{"sourceRefs" => source_refs} <-
             Enum.find(inventory["resourceDispositions"], &(&1["id"] == "resource.storybook")),
           %{"path" => source_path} <- Enum.find(source_refs, &(&1["id"] == source_ref_id)),
           prefix = "examples/threadline_phoenix/storybook/",
           true <- String.starts_with?(source_path, prefix),
           true <- String.ends_with?(source_path, ".story.exs") do
        source_path
        |> String.replace_prefix(prefix, "")
        |> String.replace_suffix(".story.exs", "")
        |> then(&"/dev/storybook/#{&1}")
      else
        _ ->
          raise ArgumentError,
                "missing canonical Storybook route source reference #{source_ref_id}"
      end

    route
  end
end
