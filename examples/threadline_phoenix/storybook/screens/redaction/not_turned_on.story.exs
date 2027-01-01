defmodule ThreadlinePhoenixWeb.Storybook.Screens.Redaction.NotTurnedOnStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Components.UnsupportedView
  alias Threadline.OperatorSurface.Unsupported

  def doc do
    "Audit field rules aren’t turned on until your app enables them."
  end

  def source_doc do
    """
    Audit field rules aren’t turned on until your app enables them.

    Descriptor: `Unsupported.descriptor(:policy_redaction_unavailable)`. Source: `route.redaction`
    and `job.operator-redaction-inspection`.

    Static screen: it does not establish authorization, query host data, refresh
    an inspection, or represent current deployed database state.
    """
  end

  def render(assigns) do
    ~H"""
    <.operator_screen current={:policy} coverage_enabled evidence_enabled exports_enabled id_prefix="redaction-not-turned-on">
      <UnsupportedView.unsupported_view descriptor={Unsupported.descriptor(:policy_redaction_unavailable)} />
    </.operator_screen>
    """
  end
end
