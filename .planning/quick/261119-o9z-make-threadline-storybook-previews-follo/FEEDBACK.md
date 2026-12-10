# PhoenixStorybook review feedback

Captured 2026-11-19 from the maintainer's live review of v1.51.

- Standalone component stories (including Badge, Button, and Icon Button) show a
  distracting dark canvas around the component. Default component previews to a
  transparent canvas so they do not look like PhoenixStorybook is being branded
  by Threadline. Keep themed backgrounds explicit for screen/state examples
  that need the app context.
- The PhoenixStorybook light/dark switch does not currently control Threadline
  story previews. Story previews should follow the selected mode; stories that
  intentionally demonstrate a fixed theme should keep doing so.
- Screen, group, and state stories also had a dark canvas around their content.
  Keep those preview canvases transparent too; the rendered Threadline content
  should carry its own surfaces in the selected theme.
- The Alert example's warning looked like a generic tinted card with too much
  amber emphasis and an overstuffed, synthetic message. Use the brand's calm,
  text-first voice and a restrained semantic cue.
- The Button and Icon Button routes failed to load because the preview server
  was no longer listening. Both routes returned HTTP 200 after starting the
  target worktree server on port 4100, backed by the isolated Postgres container
  on port 5433.

## Bounded fix status

Implemented a transparent canvas as the shared preview default, with fixed theme
surfaces retained only for foundation demonstrations. Connected story previews
to PhoenixStorybook's light/dark mode and refined the production Alert treatment
to use neutral text, no tinted card, and a single 1px severity rule. Replaced the
synthetic long warning with one plausible export-review message.

The first source update did not appear after a hard refresh because the
stylesheet is embedded at compile time in `Threadline.OperatorSurface.Style`.
`mix compile` rebuilt its BEAM file on disk, but the long-running Phoenix VM
kept the old module loaded. The first transparency rule also only affected
Button/Icon Button/Link stories, leaving Badge unchanged. Restarting the app
after making the shared-default change loaded the new CSS into the VM.

PhoenixStorybook's `:page` story renderer also omits `color_mode_class`; the
component-variation config alone cannot theme screen previews. Its color-mode
hook toggles the `psb:dark` class on `<html>`, so Threadline now uses that root
state for page and component previews alike. This removed the remaining dark
surround on screen stories and made the selected light mode reach their tokens.

After the latest restart, live HTTP checks returned 200 for Alert, Badge, Button,
Icon Button, Coverage readiness, and Export denied. Their markup now uses the
transparent surface and includes the document-root light-mode selector. The
maintainer confirmed the earlier component preview looked correct; the latest
page-story change is ready for the ongoing live review. The app remains
available at `http://localhost:4100/dev/storybook`; the isolated Postgres
container remains on port 5433. No tests were run.

## Follow-up live mode diagnosis

During the later Coverage review, the existing Chrome Storybook tab had
`psb_selected_color_mode=dark` and the root class `psb psb:dark`. Selecting
Light in the PhoenixStorybook switcher removed the dark root class, changed the
Threadline background token from `#0B1020` to `#F7F9FC`, and changed the
Coverage verdict surface from the dark raised token to the light raised token.
The preview canvas remained transparent. The live mode switch worked without
restarting the server or changing component code. Confirm the selected mode in
the browser before attributing a dark preview to stale CSS or a code defect.

## Continuing UI program — captured during the v1.51 review

Ad-hoc maintainer feedback is useful for course correction, but it cannot be the
catalog's coverage system. Run a systematic, multi-milestone quality program
across individual components and variations, groups/patterns, states, screens,
and complete user flows. Start each slice from an existing actor/job/scenario in
the canonical journey inventory; review the task purpose, brand, hierarchy,
domain vocabulary, cognitive load, responsive behavior, accessibility, and
outcome across the relevant catalog levels. Use Impeccable for design judgment
and existing executable owners for static rendering and mounted behavior. Keep
those evidence types distinct and do not add a parallel inventory.

Treat the maintainer's live review as steering, not routine manual verification.
At each milestone boundary, capture feedback, finish bounded quick fixes, and
rank the next slice from current coverage and evidence. Consider selective
custom, on-brand SVG work only after a workflow review shows a real icon
recognition or consistency gap; suitable existing icons remain the default for
now. The proposed sequence and constraints are in [MILESTONE-ARC](../../MILESTONE-ARC.md).
