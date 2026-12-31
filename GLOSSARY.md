# Threadline Domain Glossary

This glossary distinguishes host-application capture rules, the database triggers that apply them, and Threadline's own audit storage.

## Language

**Host capture configuration**:
Field-handling rules the host application sets for tables it asks Threadline to capture.
_Avoid_: App settings, Threadline settings

**Audited-table schema**:
The PostgreSQL schema containing host-application tables whose capture rules are being reviewed.
_Avoid_: Database schema without saying which tables it contains

**Threadline storage schema**:
The PostgreSQL schema containing Threadline-owned audit records and database objects. It is separate from the schema containing the host application's audited tables.
_Avoid_: Audited-table schema

**Installed trigger policy**:
The field-handling behavior currently defined by the Threadline trigger attached to a host table.
_Avoid_: Database rules without a specific source

**Configured capture table**:
A host-application table with an entry in Threadline's capture configuration. Redaction inspection counts these tables in the selected audited-table schema; it does not count every database table.
_Avoid_: All tables, unless every database table was actually inspected

**Tables your app has set up Threadline to record**:
The user-facing phrase for host-application tables included in an inspection. It means tables selected for Threadline to record in audit history, not every table in the database.
_Avoid in operator copy_: Configured tables, unless the surrounding text explains what was configured

**Redaction rule**:
A rule for handling a selected field before audit history is recorded: the field is either excluded entirely or its value is replaced with configured text.
_Avoid_: Filter rule, which can mean narrowing which audit changes are shown

**Audit field rules**:
The operator-facing name for reviewing which host-application fields are omitted from audit history or replaced before recording, and whether installed Threadline triggers use those rules.
_Avoid_: Filtering rules, which can imply selecting which audit records appear in a query

**Excluded field**:
A field intentionally omitted from the audit change record, so its value is not stored in audit history.
_Avoid_: Left-out field when the effect needs to be explicit

**Masked field**:
A field retained in the audit change record with its value replaced by configured text.
_Avoid_: Redacted field when the operation needs to be explicit

**Redaction inspection**:
A read-only comparison of your app's field rules with current rules on installed Threadline triggers for tables your app has set up Threadline to record in one schema. A match confirms only that the compared field rules agree; it does not confirm recording is enabled, cover every database table, or change older records or exported files.
_Avoid_: Policy check passed, everything is safe

**Trigger rules Threadline could not compare**:
An installed trigger was found, but Threadline could not interpret its field rules to compare them with the app's capture configuration. This is different from a trigger that could not be read at all, a missing trigger, or a field-rule mismatch.
_Avoid_: Database rules could not be checked, unless the comparison query itself failed

**Audit cleanup**:
An attempt to delete audit history older than the configured retention period. Technical references may call it a retention run.
_Avoid_: Account cleanup, which suggests deletion scoped to one customer

**Evidence snapshot**:
A saved result for a specific operation or policy at the time it was recorded.
In operator copy, say **Results**, or **Cleanup results** in the Audit cleanup context.
_Avoid in operator copy_: Evidence, verdict, proven, proof history
_Avoid_: Independent verification

**Operator**:
A person using Threadline's operator interface to inspect or manage audit operations. Use the role and access capability supported by the route; do not assume every operator is an application administrator.
_Avoid_: User when the role matters; actor when referring to the person using the interface

**Audit actor**:
The user, service, job, or system recorded as the source of an application change. An audit actor is part of the event being inspected and is not automatically the operator viewing Threadline.
_Avoid_: Operator, unless the same person is independently established as both

**Operator job**:
The outcome an authorized operator is trying to reach in a specific context. The route/job entry in the operator journey inventory is its canonical identity; a screen or component is not itself a job.
_Avoid_: Feature name as a substitute for the operator's goal

**User flow**:
The supported path through a job: why the operator starts, what they inspect or decide, and what outcome or next step completes the task. A static Storybook guide explains this path but does not prove mounted behavior.
_Avoid_: Click sequence without the decision or outcome

**Audit coverage**:
Whether changes made now to the tables in one audited-table schema will be recorded correctly, judged at the moment of the check. It says nothing about history recorded earlier.
_Avoid_: Compliance, complete history

**Covered**:
A table whose changes made now will be recorded correctly. A warning may accompany it when something could not be checked.
_Avoid_: Trigger installed, which is not enough on its own

**Coverage warning**:
A note on a Covered table that Threadline could not check something about it. It does not block Ready.
_Avoid_: Needs a fix, which does block Ready

**Needs a fix**:
A table that has Threadline capture which is switched off or would record changes wrongly.
_Avoid_: Covered, missing trigger

**Not covered**:
A table with no Threadline capture whose changes are not recorded.
_Avoid_: Uncovered in operator copy

**Expected gap**:
A table the host application has deliberately chosen not to record.
_Avoid_: Ignored table, excluded table (which refers to fields)

**Ready**:
The verdict for one audited-table schema at one moment when no table is Not covered or Needs a fix. If the check could not run, the verdict is "Couldn't check", never Ready.
_Avoid_: Healthy, compliant

**Couldn't check**:
The result shown when Threadline could not inspect the named audited-table schema, so no current statement about its tables is made.
_Avoid_: Ready, Not ready, unavailable

## User-facing vocabulary

Internal terms and the operator-facing words they map to. UI copy uses the operator-facing term; module names, routes, CLI commands, and the API keep the internal name.

| Internal | Operator-facing | Notes |
| --- | --- | --- |
| Evidence snapshot | Results; Cleanup results in the Audit cleanup context | A saved result for an operation or policy. |
| Evidence (navigation) | Results; Results & exports (group) | The route and module stay `evidence`. |
| Verdict status `proven` | not shown | A direct result needs no qualifier. |
| Verdict status `inferred_posture` / `unsupported` | Inferred / Unsupported | Shown only when the saved result cannot support a direct claim. |
| Proof history | Earlier results | The saved results for the same subject or reference. |
| Provenance | Recorded by | Who or what supplied the saved result. |

_Avoid in operator copy_: evidence, verdict, proven, proof, support lane, snapshot, provenance. Use the operator-facing term, or explain the stored data in plain language.
