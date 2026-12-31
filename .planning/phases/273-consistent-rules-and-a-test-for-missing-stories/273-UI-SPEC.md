# Phase 273: Consistent Rules and a Test for Missing Stories - UI Contract

Decisions: `273-CONTEXT.md`. Brand: `brand/BRAND.md`. No new colors or primitives. One new type token.

## Copy

| Where | Today | New |
|---|---|---|
| Exports context chip and status | Evidence export context / Evidence context | From Results |
| Exports context heading | Evidence handoff | Results filters |
| Exports context text | Pre-populated from the active Evidence view. | Filled in from the Results view you came from. |
| Exports context link | Reopen Evidence | View these results |
| Exports context error | Evidence context could not be applied. | Results filters couldn’t be applied. |
| Its next step | Return to Evidence, then carry the Evidence context to Exports again. | Go to Results and open Exports from there again. |
| Exports summary title | Evidence handoff ready | Results filters ready |
| Exports summary body | Reopen the Evidence source view here while export jobs continue below. | View the same results here while exports run below. |
| Parameter errors | Unsupported evidence subject / mode; Unsupported Evidence context parameter | Unsupported results subject / mode / filter |
| Redaction link | Review evidence | View results |
| Failed export result | Failed export evidence | Failed export |
| Host-recorded statuses | Captured / Needs capture | Covered / Not covered |
| Retention sidebar | Cleanup pending | Cleanup queued |

## Type

Saved-result identifier title: `--tl-font-size-subtitle` (24px), mono, regular weight, wraps anywhere, at every width.

## Preview controls

A story shows the controls its screen has in that state, enabled-looking and inert. Visible changes: Results "Couldn’t load" gains Retry and "Try again."; Timeline empty and error stories lose the disabled look; Row history drawer stories show their actions.

## Disclosures

Phone navigation, Look up a record, More filters, full values and Redaction rows stay as the operator left them across a background refresh. Nav closes on navigation. More filters and lookup still open by themselves when they do today. Keyboard behavior and accessible names are unchanged.

## Command-line messages

Same sentences as the page for held cases. A command appears only where the page shows one, followed by any option that must be repeated.

## 390px and themes

Every story fits 390px with no sideways scroll of the document or preview, in both themes. Fix by wrapping, stacking, or a labelled inner scroll region for tables; never by clipping.

## Done when

- [ ] Checklist and DESIGN-SYSTEM.md state one rule each for screen states and preview controls.
- [ ] No preview text says "Evidence".
- [ ] Review checklist run; changed screens captured at 1440x900 and 390x844 in both themes and inspected.
