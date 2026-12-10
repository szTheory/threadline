defmodule Threadline.IntegrationContractsDocContractTest do
  @moduledoc false
  use ExUnit.Case, async: true

  test "integration-contracts guide keeps the locked section architecture" do
    guide = File.read!("guides/integration-contracts.md")

    assert String.contains?(guide, "## Request path via `Threadline.Plug`")
    assert String.contains?(guide, "## Job path via `Threadline.Job`")

    assert String.contains?(
             guide,
             "## Reference integration via `Threadline.Integrations.Sigra`"
           )

    assert String.contains?(
             guide,
             "## Operator-surface composition via `authorize_fn` and `export_authorize_fn`"
           )

    assert String.contains?(guide, "## Canonical references")
    assert String.contains?(guide, "Threadline Admin")
  end

  test "integration-contracts guide locks the concrete breadth seams" do
    guide = File.read!("guides/integration-contracts.md")

    assert String.contains?(guide, "`Threadline.Plug` owns request-path capture context.")
    assert String.contains?(guide, "`Threadline.Job` owns serialized job-path context.")

    assert String.contains?(
             guide,
             "`Threadline.Integrations.Sigra` owns the supported soft-loaded reference"
           )

    assert String.contains?(
             guide,
             "`threadline_operator_surface/2` owns the operator-surface mount boundary"
           )

    assert String.contains?(guide, "Threadline does not introduce a separate adapter behaviour")
    assert String.contains?(guide, "These are the existing supported seams.")

    assert String.contains?(
             guide,
             "operational settings and support access the host chooses"
           )

    assert String.contains?(guide, "Threadline-owned RBAC system")
    assert String.contains?(guide, "tenancy DSL")
    assert String.contains?(guide, "legal-hold flow")
  end

  test "integration-contracts guide locks request and job contract literals" do
    guide = File.read!("guides/integration-contracts.md")

    assert String.contains?(guide, "actor_fn: &MyApp.Audit.actor_ref_from_conn/1")
    assert String.contains?(guide, "context_overrides_fn: &MyApp.Audit.audit_context_overrides/1")
    assert String.contains?(guide, "`actor_fn` is the only actor-authority callback.")
    assert String.contains?(guide, "`context_overrides_fn` is additive-only.")

    assert String.contains?(
             guide,
             "Unknown override keys and non-map returns fail closed with `ArgumentError`."
           )

    assert String.contains?(guide, "Proxy-aware IP normalization stays host-owned.")

    assert String.contains?(
             guide,
             "\"actor_ref\" => Threadline.Semantics.ActorRef.to_map(actor_ref)"
           )

    assert String.contains?(guide, "Threadline.Job.actor_ref_from_args/1")
    assert String.contains?(guide, "Threadline.Job.context_opts/2")
    assert String.contains?(guide, "currently `\"correlation_id\"` and `\"job_id\"`.")
  end

  test "integration-contracts guide locks the support-lane proof anchors" do
    guide = File.read!("guides/integration-contracts.md")

    assert String.contains?(
             guide,
             "Capture-only adopters on the **`capture-only`** lane can stop here."
           )

    assert String.contains?(guide, "`mix verify.compile_no_optional` proves that")
    assert String.contains?(guide, "surface without optional Phoenix UI dependencies.")
    assert String.contains?(guide, "Threadline.Integrations.Sigra` is the current model:")

    assert String.contains?(guide, "[Threadline Admin guide](operator-surface.md)")
    assert String.contains?(guide, "[Sigra reference integration](integrations/sigra.md)")
  end

  test "integration-contracts guide locks operator-surface callback and export fallback wording" do
    guide = File.read!("guides/integration-contracts.md")

    assert String.contains?(guide, "authorize_fn: &MyApp.Audit.authorize_operator/1")
    assert String.contains?(guide, "scope_query_fn: &MyApp.Audit.scope_operator_query/3")
    assert String.contains?(guide, "evidence_authorize_fn")

    assert String.contains?(
             guide,
             "export_authorize_fn: &MyApp.Audit.authorize_operator_export/1"
           )

    assert String.contains?(guide, "`authorize_fn` is the canonical operator-surface callback.")
    assert String.contains?(guide, "It is invoked")
    assert String.contains?(guide, "directly as a 1-arity function")
    assert String.contains?(guide, "one shared")
    assert String.contains?(guide, "`%{assigns: assigns}`")
    assert String.contains?(guide, "pair it with `scope_query_fn`")
    assert String.contains?(guide, "query seam for timeline, actor, transaction, export")
    assert String.contains?(guide, "support_read_only")
    assert String.contains?(guide, "organization_id")
    assert String.contains?(guide, "opaque and host-owned")

    assert String.contains?(
             guide,
             "`export_authorize_fn` is optional and should stay an advanced override."
           )

    assert String.contains?(guide, "advanced override")
    assert String.contains?(guide, "export auth deliberately falls back to")
    assert String.contains?(guide, "mirror = %{assigns: conn.assigns}")
    assert String.contains?(guide, "That fallback is part of the public contract.")
    assert String.contains?(guide, "Both transport faces share the same telemetry event")
    assert String.contains?(guide, "not define a role enum, permissions DSL, tenancy DSL")
    assert String.contains?(guide, "page-level")
    assert String.contains?(guide, "public router installs the")
    assert String.contains?(guide, "actor-to-session bridge")
    refute String.contains?(guide, "Threadline.OperatorSurface.SessionPlug")
    refute String.contains?(guide, "Threadline.OperatorSurface.ExportAuthPlug")
    assert String.contains?(guide, "session actor wins")
  end

  test "integration-contracts guide explains the scoped background-export boundary" do
    guide =
      "guides/integration-contracts.md"
      |> File.read!()
      |> String.replace(~r/\s+/, " ")

    assert String.contains?(guide, "Background export jobs do not persist a host scope identity.")

    assert String.contains?(
             guide,
             "Scoped sessions cannot inspect background export history or download generated files, even when the job ActorRef matches."
           )

    assert String.contains?(
             guide,
             "Unscoped requests retain the actor-owned download route and its existing ownership, readiness, expiry, and storage checks."
           )

    assert String.contains?(
             guide,
             "Scoped synchronous CSV, JSON, and NDJSON downloads continue applying the host's `scope_query_fn`."
           )

    assert String.contains?(
             guide,
             "`:scope` set to `nil` with a `scope_query_fn` configured still stays"
           )
  end

  test "integration-contracts guide locks audited write path section" do
    guide = File.read!("guides/integration-contracts.md")

    assert String.contains?(guide, "## Audited write path via `Threadline.Audit`")
    assert String.contains?(guide, "Threadline.Audit.transaction/3")
    assert String.contains?(guide, "capture-only")
    assert String.contains?(guide, "correlation-ready")
  end

  test "integration-contracts guide locks four-lane vocabulary and upgrade-path cross-link" do
    guide = File.read!("guides/integration-contracts.md")

    assert String.contains?(guide, "## Adoption lanes and integration seams")
    assert String.contains?(guide, "guides/upgrade-path.md")

    {idx_capture, _} = :binary.match(guide, "capture-only")
    {idx_phoenix, _} = :binary.match(guide, "phoenix-surface")
    {idx_phx_gen, _} = :binary.match(guide, "phx-gen-auth-reference")
    {idx_sigra, _} = :binary.match(guide, "sigra-reference")

    assert idx_capture < idx_phoenix
    assert idx_phoenix < idx_phx_gen
    assert idx_phx_gen < idx_sigra

    refute String.contains?(guide, "| Lane | Claim type |")
  end

  test "integration-contracts guide ends at public facades and graph exits" do
    guide = File.read!("guides/integration-contracts.md")

    assert String.contains?(guide, "## Next steps")
    assert String.contains?(guide, "[Getting started](getting-started-saas.md)")
    assert String.contains?(guide, "[Threadline Admin guide](operator-surface.md)")
    assert String.contains?(guide, "[Sigra reference integration](integrations/sigra.md)")

    for module <- [
          "Threadline.Plug",
          "Threadline.Job",
          "Threadline.Audit",
          "Threadline.Integrations.Sigra",
          "Threadline.OperatorSurface.Router",
          "Threadline.OperatorSurface.Auth"
        ] do
      assert String.contains?(guide, module)
    end

    refute String.contains?(guide, "lib/threadline/")
    refute String.contains?(guide, "Threadline.Integrations.*")
  end
end
