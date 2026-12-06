# Maintainer feedback: component canvas and alerts

The maintainer asked for component primitives to use the Threadline branded background. After seeing the first canvas change, they clarified that the primitive should remain a useful natural width and sit centered within the larger branded area.

They also flagged the Alert component story at `/dev/storybook/components/display/alert` as visually noisy and repetitive, and asked for a quieter redesign using the approved brand colors.

## Evidence and direction

- The original component preview canvas was white around dark Threadline samples.
- The first dark canvas stretched the preview root to the full panel width, leaving small controls aligned at the left. The shared canvas now centers a naturally sized preview and supplies a practical minimum width.
- Alert variants used bright severity text, a bright full border, and, for some variants, an extra left stripe. Their Storybook notes repeated that the examples were fixtures.
- Keep alert meaning explicit in the message, use the semantic color as a secondary cue, retain the production component's variants and role, and remove duplicated visual emphasis and explanatory filler.
