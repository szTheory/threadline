# Storybook canvas surface and app context

Date: 2026-11-22

## Question

Should Threadline stories render on the application’s light or dark page surface, or on PhoenixStorybook’s default canvas? How should that relate to component surfaces and status callouts?

## Recommendation

Render each Threadline story inside a sandbox whose background follows the selected Threadline light/dark mode. Screen stories should use the production page surface across the full preview area; isolated components should inherit that same surrounding context unless the component genuinely belongs on a different surface. Keep a warning or error component’s own semantic fill, border, and text treatment as a separate layer.

Treat Storybook’s background control as a way to inspect contrast on deliberate alternate backgrounds, not as the source of the product’s default surface or theme. Keep PhoenixStorybook’s surrounding interface visually distinct from the rendered app.

## Patterns and trade-offs

| Pattern | Useful for | Trade-off / failure mode |
| --- | --- | --- |
| Product theme and surface on the story sandbox | Full screens, groups, and components that need their real app context | A global neutral background can be wrong for a component that intentionally belongs on a raised or contrasting surface; allow explicit, named exceptions. |
| Story wrapper/decorator with production theme context | Supplying the same providers, layout, and theme classes used by the app | If the wrapper paints only its content and not the whole preview sandbox, margins or overflow can expose Storybook’s own canvas and misrepresent the product. Per-story wrappers can also drift. |
| Storybook background selector | Checking contrast against a few named backgrounds or inspecting a component’s transparency | A background color alone does not provide application theme tokens, typography, or other context; a freely selectable canvas can also leave a story in a misleading state. |
| Storybook chrome theme | Matching Storybook’s sidebar, toolbar, and documentation UI to a brand | It does not establish the surface behind the rendered component. Mixing chrome styling with product preview styling couples two separate interfaces. |
| A local fill on a notice or alert | A notice whose production design intentionally uses its own semantic surface | It cannot repair a missing page canvas. Adding a second card-like fill to compensate creates nested surfaces and hides the actual boundary problem. |

Storybook’s own guidance separates these jobs: backgrounds set the color behind a story; decorators provide markup and context the rendered component expects. Storybook supports named backgrounds and per-story defaults, while noting that a pinned global value cannot be changed in the toolbar. See [Backgrounds](https://storybook.js.org/docs/essentials/backgrounds) and [Using decorators](https://storybook.js.org/docs/writing-stories/index#using-decorators).

PhoenixStorybook’s sandboxing and color-mode guides say rendered stories, playgrounds, and pages receive a `.psb-sandbox` plus the configured sandbox class, and that the selected light/dark mode is expressed through classes on that sandbox. The installed version is 1.2.0; its bundled v1.2.0 guides were checked directly. The [versioned color-mode guide](https://hex.pm/packages/phoenix_storybook/1.2.0/files/guides/color_modes.md) documents the mode classes. The [current sandboxing guide](https://phoenix-storybook.hexdocs.pm/sandboxing.html) describes the same sandbox and component-style boundary. Later PhoenixStorybook documentation adds a `theme_path` for styling Storybook chrome; that newer option is not needed for this canvas question and should not be assumed to exist in the project’s pinned 1.2.0 package.

## Threadline evidence and review finding

- `ThreadlinePhoenixWeb.Storybook` enables PhoenixStorybook color mode, sets the custom sandbox class to `threadline-storybook`, and loads `storybook.css` for component styles.
- `Wrapper.threadline_preview/1` wraps rendered content in `.threadline-ui` and accepts `surface="theme"` or `surface="transparent"`. The Redaction screen stories explicitly request `surface="theme"`.
- Threadline’s shared tokens provide light and dark page backgrounds. The “Recording setup” notice also has its own warning-tinted background.
- In the maintainer’s screenshot, the notice itself is tinted, but the canvas around the lower part of the story appears white while the upper part uses the Threadline light surface. The page preview has an app surface, but PhoenixStorybook's containing sandbox had no matching page-surface fill.
- The pinned PhoenixStorybook 1.2 page renderer puts stories in a fixed-height flex column. Its sandbox is a flex item, so the default shrink behavior can constrain the sandbox box while long content overflows below it. This source-supported diagnosis motivated `flex: 1 0 auto`, but the maintainer's next hard-refreshed screenshot still showed the white gap. The current route response contained that flex rule, so the remaining gap was an ineffective fix, not a stale server. Computed browser styles were unavailable, so no pixel-level cause is claimed.

The screenshots do not call for another background on the notice. Threadline gives the production `.tl-storybook-preview` wrapper the selected app surface directly, and also paints the full `.psb-sandbox.threadline-storybook` canvas with the light/dark page surface. The sandbox uses `flex: 1 0 auto` so short stories fill the preview while long stories keep their natural height. The existing warning tint stays on the notice, and Storybook chrome remains separate. The maintainer's rendered check remains pending; HTTP source checks identify the served build but do not prove computed styles or pixels.

## Anti-patterns to avoid

- Leaving an app-like screen on Storybook’s plain white canvas when the product surface is not white.
- Applying an app background only to the first viewport or first wrapper when story content continues below it.
- Adding a background to an alert to disguise a missing canvas surface.
- Using the Storybook manager/chrome theme as a substitute for the rendered app theme.
- Pinning a one-off color on a story without checking the dark/light theme classes.
- Making all component stories transparent by default when the production component normally appears on a page surface.

