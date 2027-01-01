defmodule ThreadlinePhoenixWeb.Storybook.Screens.Evidence.FailedExportStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.EvidenceFixtures
  alias ThreadlinePhoenixWeb.Storybook.EvidencePreview

  def doc do
    "A saved export delivery that failed. Open exports to follow up."
  end

  def source_doc do
    """
    Failed export

    Fixture: `EvidenceFixtures.failed_export/0`. Production presentation: `EvidenceLive.presentation/1`.
    Static state: it does not authorize a host request or query host data.
    """
  end

  def render(assigns) do
    ~H"""
    <EvidencePreview.screen fixture={EvidenceFixtures.failed_export()} id_prefix="results-failed-export" />
    """
  end
end
