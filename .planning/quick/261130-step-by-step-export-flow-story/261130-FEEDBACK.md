# Maintainer feedback: Export flow presentation

The reviewer reported that the User Flow entry showed only a description and asked for a page that goes through the whole flow step by step, showing a screen for each step and the description underneath.

## Evidence and interpretation

- The existing flow story rendered `<div></div>`; PhoenixStorybook showed its title and documentation panel but no walkthrough content.
- The Export catalog already has deterministic screens for an ordinary ready job, a completed job with missing output metadata, empty history, history-load error, scoped-session history unavailability, and capability denial. The error story used a generic error component rather than the mounted route's retry alert. The mounted route offers **Refresh export history** only after a read failure; normal connected pages refresh periodically.
- The requested presentation is a vertically ordered storyboard. State outcomes that cannot happen together are labeled as alternatives rather than sequential steps.

## Applied direction

Render the core job review and readiness decisions first. Follow them with clearly named alternative states. Place a concise explanation directly after each rendered screen. Reuse production components and existing fixtures. Keep route, download, and retry actions inert; copy and disclosure controls may operate only on fixture values. Share the exact history-error renderer between the mounted route and static stories, and retain the route's existing canonical inventory and proof owners.

## Dark-mode readability follow-up

- **Observed:** In PhoenixStorybook dark mode, the step descriptions rendered too dark and the step links used an unreadable purple.
- **Correction:** Keep the walkthrough in the PhoenixStorybook host surface and use its slate and sky palette tokens for dark mode, with indigo tokens for light mode. Add a visible underline to step links so their role is clear without relying on color alone.
- **Verified:** The rendered dark-mode links use the light sky token and the descriptive copy uses a light slate token. At a 390px viewport the document has no horizontal overflow; the story remains vertically scrollable in PhoenixStorybook's live container.

## Presentation correction

The maintainer clarified that Storybook step names and descriptions must remain in the PhoenixStorybook host's presentation, rather than being wrapped in Threadline branding. The walkthrough styles headings and copy with Storybook-host classes; only each rendered product screen sits inside the Threadline theme wrapper. Screen descriptions stay directly below their screens.
