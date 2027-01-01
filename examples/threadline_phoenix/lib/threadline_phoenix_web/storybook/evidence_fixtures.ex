defmodule ThreadlinePhoenixWeb.Storybook.EvidenceFixtures do
  @moduledoc false

  alias Threadline.Governance.EvidenceRecord
  alias Threadline.OperatorSurface.Live.EvidenceLive
  alias ThreadlinePhoenix.Demo.Manifest

  @doc false
  def ordinary do
    from_records([evidence_record()])
  end

  @doc false
  def saved_cleanup_results do
    completed = evidence_record()

    weekly = %{
      completed
      | id: "7c0a1b52-3f0e-4d0e-9a53-6a0f2b9d4c11",
        subject_ref: %{
          "run_id" => "walk-retention-globex-weekly",
          "org_slug" => Manifest.org_slug(:globex),
          "organization_id" => Manifest.org_id(:globex)
        },
        recorded_at: DateTime.add(completed.recorded_at, -7, :day)
    }

    Enum.map([completed, weekly], &EvidenceLive.presentation_row/1)
  end

  @doc false
  def saved_results do
    fixture(
      request: %{subject: nil, subject_ref: nil, mode: :latest},
      groups: [%{title: "retention_run", rows: saved_cleanup_results()}]
    )
  end

  @doc false
  def none_yet, do: fixture([])

  # A failed run as `Threadline.Evidence.record_retention_run/3` stores it. It is
  # its own run, so no other example shows the same run as finished.
  @doc false
  def failed do
    record = evidence_record()

    from_records([
      %{
        record
        | id: "3b8f6c14-91a2-4d57-8c0e-2f5a7d90b6e3",
          subject_ref: %{
            "run_id" => "walk-retention-globex-monthly",
            "org_slug" => Manifest.org_slug(:globex),
            "organization_id" => Manifest.org_id(:globex)
          },
          summary_status: "failed",
          recorded_at: DateTime.add(record.recorded_at, -14, :day),
          detail: %{"deleted_changes" => 0}
      }
    ])
  end

  @doc false
  def history do
    completed = evidence_record()

    started = %{
      completed
      | id: "d13a45c7-7143-43a8-b7d7-90ea1c750b0f",
        summary_status: "running",
        detail: %{},
        recorded_at: DateTime.add(completed.recorded_at, -90, :second)
    }

    from_records([completed, started], :history)
  end

  @doc false
  def running do
    record = %{evidence_record() | summary_status: "running", detail: %{}}
    from_records([record])
  end

  @doc false
  def long_reference do
    record = evidence_record()

    reference =
      record.subject_ref
      |> Map.delete("org_slug")
      |> Map.put("run_id", "walk-retention-" <> String.duplicate("north-america-warehouse-", 7))

    from_records([%{record | subject_ref: reference}])
  end

  @doc false
  def invalid_selection do
    fixture(form_error: "This link doesn’t point to a saved result.")
  end

  defp from_records([record | _] = records, mode \\ :latest) do
    fixture(
      evidence_enabled: true,
      request: %{selected_request(record.subject_ref) | mode: mode},
      groups: [
        %{title: record.subject, rows: Enum.map(records, &EvidenceLive.presentation_row/1)}
      ]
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
        request: %{subject: nil, subject_ref: nil, mode: :latest},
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
