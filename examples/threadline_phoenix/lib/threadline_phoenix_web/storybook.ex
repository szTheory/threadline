if Code.ensure_loaded?(PhoenixStorybook) do
  defmodule ThreadlinePhoenixWeb.Storybook do
    @moduledoc false

    import Phoenix.Component

    alias PhoenixStorybook.{Entries, FolderEntry}

    use PhoenixStorybook,
      otp_app: :threadline_phoenix,
      content_path: Path.expand("../../storybook", __DIR__),
      sandbox_class: "threadline-storybook",
      css_path: "/assets/css/storybook.css",
      js_path: "/assets/storybook.js",
      js_script_type: "module",
      title: "Threadline Admin",
      color_mode: true

    defoverridable content_tree: 0, flat_list: 0, leaves: 0, load_story: 1, storybook_path: 1

    # Keep historical review URLs loadable. Browse the components used by
    # operator screens and the smaller primitives they compose.
    @archived_catalog_paths ~w(
      /components/guides
      /components/data/data_panel
      /components/data/stale_banner
      /components/forms/combobox
      /components/forms/error_summary
      /components/forms/field
      /components/forms/label
      /components/forms/radio
      /components/forms/switch
      /components/page/tabs
    )

    def content_tree, do: Enum.map(super(), &visible_catalog/1)
    def flat_list, do: Entries.flat_list(content_tree())
    def leaves, do: Entries.leaves(content_tree())

    defp visible_catalog(%FolderEntry{entries: entries} = folder) do
      entries =
        entries
        |> Enum.reject(&(&1.path in @archived_catalog_paths))
        |> Enum.map(&visible_catalog/1)

      %{folder | entries: entries}
    end

    defp visible_catalog(entry), do: entry

    for category <- ~w(actions display forms data page overlays) do
      folder = "/components/#{category}"
      page = Module.concat(__MODULE__, "#{Macro.camelize(category)}Folder")

      defmodule page do
        @moduledoc false
        use PhoenixStorybook.Story, :page

        def render(assigns) do
          ThreadlinePhoenixWeb.Storybook.render_folder(assigns, unquote(folder))
        end
      end

      def load_story(unquote(String.trim_leading(folder, "/"))), do: {:ok, unquote(page)}
      def storybook_path(unquote(page)), do: unquote(folder)
    end

    def load_story(path), do: super(path)
    def storybook_path(story), do: super(story)

    def render_folder(assigns, path) do
      folder = path |> find_entry_by_path() |> visible_catalog()
      entries = Enum.sort_by(folder.entries, &{is_nil(&1.index), &1.index, &1.name})
      assigns = assign(assigns, folder: folder, entries: entries)

      ~H"""
      <nav aria-label={"#{@folder.name} components"} class="psb psb-folder-directory">
        <ul>
          <li :for={entry <- @entries}>
            <.link patch={"/dev/storybook" <> entry.path}>{entry.name}</.link>
          </li>
        </ul>
      </nav>
      """
    end
  end
end
