# Quick task: Branded Storybook canvas and Alert cleanup

## Feedback

- The component previews should use Threadline's branded background.
- Follow-up correction: keep each component at a useful natural width and center it in the wider branded canvas.
- The Alert variations looked loud and repetitive; simplify them and use the approved brand palette.

## Scope

1. Give PhoenixStorybook component variation canvases the dark Threadline background, a quiet border, comfortable padding, and a centered preview with an 18rem minimum width that can grow naturally.
2. Restyle production alerts with readable Fog text, a neutral border, restrained semantic surface tints, and no one-sided stripes.
3. Shorten Alert story descriptions and remove repetitive fixture commentary while preserving severity labels and fixed-fixture caveats.
4. Review the Field Group and Alert component stories, then confirm alerts remain legible in the Export status flow.

## Constraints

- Use the approved brand tokens and PhoenixStorybook presentation layer.
- Preserve alert variants, component API, and ARIA role behavior.
- Keep component-story canvas rules scoped to PhoenixStorybook component variations; mounted screens retain their existing width and layout.
- Keep the preview on loopback port 4100 and isolated database port 5433.
- Format and compile the changed source. Do not run the test suite for this task.

## Acceptance

- Small component samples sit centered at a useful width on the branded canvas; larger samples can use available width without clipping.
- Alert variants remain distinguishable by their text and subtle color cue, with consistent readable text and no loud colored stripes/borders.
- Story descriptions are concise and describe the message rather than narrating fixture mechanics.
- Field Group, Alert variants, and the Export status flow are visually checked in live PhoenixStorybook.
