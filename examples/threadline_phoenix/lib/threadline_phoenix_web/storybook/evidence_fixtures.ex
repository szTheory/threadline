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

  # The overview with one saved result of every subject Threadline accepts. The
  # statuses are the host's own words, so a few of the chips they can draw show.
  @doc false
  def every_kind do
    fixture(
      coverage_enabled: true,
      exports_enabled: true,
      groups:
        grouped([
          saved_record(
            "export_delivery",
            %{"export_id" => "ticket-4521-close", "format" => "csv"},
            "completed",
            "0d4f6a1e-2b8c-4f39-9a71-5c3e8d2b6f01"
          ),
          saved_record(
            "redaction_policy",
            %{"policy" => "default"},
            "drift_detected",
            "5a9c2e74-6d13-4b8f-a0e5-1f7b3c9d4e02"
          ),
          saved_record(
            "retention_policy",
            %{"policy" => "default"},
            "completed",
            "b27e9d0c-4a56-4c1e-8f3a-9d6b2e5a7c03"
          ),
          evidence_record(),
          saved_record(
            "support_scope_posture",
            %{"scope" => "support"},
            "completed",
            "c81a4f6d-7e29-4d5a-b1c8-3a0f9e6d2b04"
          ),
          saved_record(
            "trigger_coverage",
            %{"snapshot" => "public"},
            "covered",
            "e39b7c52-1f84-4a6d-9c20-8b5d4a1f7e05"
          )
        ])
    )
  end

  # Only an export delivery's failure is labelled "Failed export".
  @doc false
  def failed_export do
    record =
      saved_record(
        "export_delivery",
        %{"export_id" => "carrier-returns", "format" => "ndjson"},
        "failed",
        "7f2d8b19-3c60-4e7a-a4b9-6e1c5f0d8a06"
      )

    fixture(exports_enabled: true, groups: grouped([record]))
  end

  # A host check that marked its own claim unsupported, recorded with details of
  # its own, which the page never shows.
  @doc false
  def unsupported do
    record =
      saved_record(
        "support_scope_posture",
        %{"scope" => "support"},
        "completed",
        "2c6e1a83-9d47-4b0f-8e52-a7f4c3b9d107"
      )

    record = %{
      record
      | provenance: %{
          "writer" => "replydock_access_review",
          "entrypoint" => "record_support_scope_posture"
        },
        detail: %{
          "claim_assessment" => %{
            "status" => "unsupported",
            "reason" => "host_owned_authorization"
          }
        }
    }

    fixture(
      exports_enabled: true,
      request: %{subject: "support_scope_posture", subject_ref: nil, mode: :latest},
      groups: grouped([record])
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

  # One group per subject, in the order the mounted page lists them.
  defp grouped(records) do
    records
    |> Enum.map(&EvidenceLive.presentation_row/1)
    |> Enum.group_by(& &1.subject)
    |> Enum.sort_by(&elem(&1, 0))
    |> Enum.map(fn {subject, rows} -> %{title: subject, rows: rows} end)
  end

  # A result as the `Threadline.Evidence.record_*` function for the subject
  # stores it.
  defp saved_record(subject, subject_ref, status, id) do
    %{
      evidence_record()
      | id: id,
        subject: subject,
        subject_ref: subject_ref,
        summary_status: status,
        provenance: %{"writer" => "threadline", "entrypoint" => "record_" <> subject},
        detail: %{}
    }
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
        coverage_enabled: false,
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
