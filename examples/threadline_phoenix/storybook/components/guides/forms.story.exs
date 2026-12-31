defmodule ThreadlinePhoenixWeb.Storybook.Components.Guides.FormsStory do
  use PhoenixStorybook.Story, :page

  def doc do
    "Browse form controls and validation states."
  end

  def source_doc do
    """
    Form component guide

    Open each production form component on its own Storybook entry to inspect the supported
    controls and their separately named variations:

    - [Help](/dev/storybook/components/forms/help)
    - [Error](/dev/storybook/components/forms/error)
    - [Input](/dev/storybook/components/forms/input)
    - [Date and time](/dev/storybook/components/forms/date_time)
    - [Field Group](/dev/storybook/components/forms/field_group)
    - [Checkbox](/dev/storybook/components/forms/checkbox)
    - [Select](/dev/storybook/components/forms/select)
    - [Textarea](/dev/storybook/components/forms/textarea)
    - [Control](/dev/storybook/components/forms/input_control)

    fixture provenance: Each linked entry identifies its exact production form renderer and fixture.
    Storybook documentation only. The guide is documentation only; static component examples do not submit or validate host form data.
    """
  end

  def render(assigns) do
    ~H"""
    <nav aria-label="Related stories" class="psb psb-doc" data-storybook-guide>
      <ul>
        <li><a href="/dev/storybook/components/forms/help">Help</a></li>
        <li><a href="/dev/storybook/components/forms/error">Error</a></li>
        <li><a href="/dev/storybook/components/forms/input">Input</a></li>
        <li><a href="/dev/storybook/components/forms/date_time">Date and time</a></li>
        <li><a href="/dev/storybook/components/forms/field_group">Field Group</a></li>
        <li><a href="/dev/storybook/components/forms/checkbox">Checkbox</a></li>
        <li><a href="/dev/storybook/components/forms/select">Select</a></li>
        <li><a href="/dev/storybook/components/forms/textarea">Textarea</a></li>
        <li><a href="/dev/storybook/components/forms/input_control">Control</a></li>
      </ul>
    </nav>
    """
  end
end
