defmodule ThreadlinePhoenixWeb.Storybook.EvidenceFixtures do
  @moduledoc false

  alias Threadline.Governance.EvidenceRecord
  alias Threadline.OperatorSurface.Live.EvidenceLive
  alias ThreadlinePhoenix.Demo.Manifest

  @doc false
  def ordinary do
    record = evidence_record()

    fixture(
      evidence_enabled: true,
      request: selected_request(record.subject_ref),
      groups: [%{title: "retention_run", rows: [EvidenceLive.presentation_row(record)]}]
    )
  end

  @doc false
  def no_match do
    fixture(evidence_enabled: true, request: selected_request(subject_ref()), groups: [])
  end

  @doc false
  def read_failure do
    fixture(
      evidence_enabled: true,
      request: selected_request(subject_ref()),
      groups: [],
      read_unavailable: true
    )
  end

  @doc false
  def capability_disabled do
    fixture(
      evidence_enabled: false,
      request: %{subject: nil, subject_ref: nil, mode: :latest},
      groups: []
    )
  end

  defp fixture(overrides) do
    Map.merge(
      %{
        base_path: "/audit",
        evidence_enabled: true,
        exports_enabled: false,
        form_error: nil,
        groups: [],
        read_unavailable: false
      },
      Map.new(overrides)
    )
  end

  defp evidence_record do
    %EvidenceRecord{
      id: "f55e7182-6a42-4a08-b6ad-417f93d1e5e0",
      subject: "retention_run",
      subject_ref: subject_ref(),
      summary_status: "completed",
      recorded_at: Manifest.last_tuesday(),
      actor_ref: %{type: "service_account", id: "private-evidence-actor-270"},
      provenance: %{
        "writer" => "threadline",
        "entrypoint" => "record_retention_run",
        "private_value" => "private-evidence-provenance-270"
      },
      detail: %{
        "deleted_changes" => 14,
        "private_value" => "private-evidence-detail-270"
      },
      schema_version: 1
    }
  end

  defp subject_ref do
    %{
      "run_id" => Manifest.evidence_run_id(:offboarded_retention),
      "org_slug" => Manifest.org_slug(:offboarded_co),
      "organization_id" => Manifest.org_id(:offboarded_co)
    }
  end

  defp selected_request(subject_ref) do
    %{subject: "retention_run", subject_ref: subject_ref, mode: :latest}
  end
end
