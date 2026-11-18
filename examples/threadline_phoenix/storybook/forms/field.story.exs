defmodule ThreadlinePhoenixWeb.Storybook.Forms.FieldStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    """
    Form component guide

    Open each production form component on its own Storybook entry to inspect the supported
    controls and their separately named variations:

    - [Label](/dev/storybook/components/forms/label)
    - [Help](/dev/storybook/components/forms/help)
    - [Error](/dev/storybook/components/forms/error)
    - [Input](/dev/storybook/components/forms/input)
    - [Field](/dev/storybook/components/forms/field)
    - [Error Summary](/dev/storybook/components/forms/error_summary)
    - [Field Group](/dev/storybook/components/forms/field_group)
    - [Radio](/dev/storybook/components/forms/radio)
    - [Switch](/dev/storybook/components/forms/switch)
    - [Combobox](/dev/storybook/components/forms/combobox)

    fixture provenance: Each linked entry identifies its exact production form renderer and fixture.
    The guide is documentation only; static component examples do not submit or validate host form data.
    """
  end

  def render(assigns) do
    assigns = Phoenix.Component.assign(assigns, :empty_guide, true)

    ~H"""
    <.threadline_preview theme="dark">
      <%= if @empty_guide do %><% end %>
    </.threadline_preview>
    """
  end
end
