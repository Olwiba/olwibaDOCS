# Changelog










## 0.1.61

### Fixed

- Ship MDX in the production image

## 0.1.60

### Added

- Allow single-theme sandboxes
- Support React Router shells

## 0.1.59

### Fixed

- The docs homepage now uses the shared themed `IsometricPlane`, so its isometric preview follows the active theme.

## 0.1.58

### Added

- Markdown twins, llms.txt and content negotiation for docs sites

## 0.1.57

### Added

- Support custom brand colors in theme switcher

### Fixed

- Every page opens at the top, back included

## 0.1.56

### Added

- Add lime

## 0.1.55

### Changed

- Test: follow DocsHeader's theme control to ThemeSwitchMinimal

## 0.1.54

### Added

- Sync the sandbox theme toggle and header switches from CN

### Changed

- Gate dev and build on dx dep-check

### Fixed

- Require @olwiba/cn 0.1.65

## 0.1.53

### Changed

- `@olwiba/cn` 0.1.50 → 0.1.54 and `@olwiba/dx` 0.0.34 → 0.0.35 (dev dependencies).

### Fixed

- The docs site's light theme comes off pure white. This is `site/styles/app.css`, which is this repository's own site rather than anything the package publishes, so a consumer's palette is unaffected: the published stylesheet reads `--background`, `--border` and the rest from whatever preset the consuming site loads, and has never defined them. The site was still on `oklch(1 0 0)`, the polarising white the products moved off after an accessibility pass. That work shipped inside `@olwiba/cn`'s preset, so anything importing the preset picked up the off-white for free, but this site predates it and carries a hand-rolled neutral block, which left products that read well sitting beside docs that glared. The neutrals now match the preset value for value: an off-white page, raised surfaces a step above it, and the muted and line steps moved to sit correctly against the new base rather than against white. The brand tint that goes with them is derived with relative colour syntax and gated behind `@supports`, because a custom property will happily store an `oklch(from ...)` value a browser cannot parse and only fail at the point of use, where the fallback is the property's initial value and not the declaration above it; an ungated block would leave an older browser with a transparent page instead of an untinted one. It is scoped `:root:not(.dark)` rather than `:root`, since `.dark` is a class and `:root` a pseudo-class and the two carry the same specificity, so a later plain `:root` block would win on source order and repaint dark mode with the light values. Set `--neutral-tint-chroma: 0` to keep the neutrals and drop the hue. The values are copied rather than imported from the preset; importing it alongside the fumadocs presets the site already pulls in is the better answer and needs a build to verify, so it is left to a separate change.

## 0.1.52

### Added

- `DocsHeader` accepts an `authSlot`, rendered after `rightSlot` and immediately before the optional theme toggle, so the account action holds one position in the row. Sites had been passing Sign in through `rightSlot` and Sign out through `overflowSlot`, which meant the control a reader reaches for jumped from the bar to the overflow menu the moment they signed in, and back again when they signed out. Pinning it makes it the rightmost control when `showModeSwitcher` is false and the penultimate one when it is not, at every width: search, the account action and the theme switcher are the three worth keeping visible on a phone, and everything secondary still belongs in `overflowSlot`. `rightSlot` is unchanged for sites that use it for utilities rather than auth; a site that put its account button there will see it move one position left once it switches to `authSlot`.

### Changed

- `@olwiba/cn` 0.1.49 → 0.1.50 and `@olwiba/dx` 0.0.33 → 0.0.34 (dev dependencies).

## 0.1.51

No user-facing changes.

## 0.1.50

No user-facing changes.

## 0.1.49

No user-facing changes.

## 0.1.48

### Added

- `createDocsRoot` accepts an optional `gaMeasurementId`, and `GoogleAnalytics` and `trackEvent` are exported for sites that want to place the tag or report an event themselves. Each docs site had been wiring GA4 up on its own, so the same script and the same route-change bookkeeping existed in four places and drifted between them. Unset is the supported default and the interesting one: with no ID nothing is injected, no request reaches Google, and a deployment that has not opted in carries no third party at all, so there is no consent question to answer. The ID falls back to `VITE_GA_MEASUREMENT_ID`, which is how most sites will set it — the variable and no code. Being a `VITE_` var it is a build argument, baked into the bundle when the image is built: setting it on a running container does nothing until the image is rebuilt, which in Coolify means marking it a build variable and redeploying rather than restarting. The component mounts inside the router, because in a single-page app a route change is what counts as a page view — GA4's automatic pageview fires once on script load, so every route after the first would otherwise go uncounted — and the script is injected from an effect so it never runs during SSR. `trackEvent` is safe to call unconditionally; on a site with no ID it returns without doing anything, so a page never has to branch on whether this deployment has analytics.

### Changed

- `@olwiba/cn` 0.1.41 → 0.1.44 and `@olwiba/dx` 0.0.28 → 0.0.31 (dev dependencies).

### Fixed

- `DocsLayout` no longer sets a horizontal gutter on its outer element at `lg` and above. The sidebar already carries its own `px-2`, so the outer padding stacked on top of it and left the sidebar's text 16px from the layout edge but 8px from the rail on its other side — visibly off-centre in the one place a reader's eye tracks down a straight column of links. The page's dashed rails supply the outer breathing room the gutter was there for.

## 0.1.47

### Added

- `DocsFooter` accepts a `versions` array, rendered as pills linking to each package's changelog, and `VersionPill` is exported alongside the `DocsFooterVersion` type so a site can place one anywhere. Each entry takes a bare `version` (the `v` is added when rendering), an `href`, an optional `label` for sites that ship more than one package, and an optional `accent` of `default` or `pro` — the latter borrows the primary colour so two pills can be told apart without reading them. This replaces the `changelog.md` text link, which said the same thing in more words while leaving the one fact a visitor wants — which version is out — somewhere else entirely. Setting `versions` makes `changelogUrl` inert rather than rendering both; `changelogUrl` on its own behaves exactly as before. The pills stay visible at every width instead of collapsing into the mobile drop-up, because they are the shortest thing in the footer and the only part of it that changes.
- `APIReference` renders a `description` column for props that carry one. Pages have been passing `description` since the table was written and it was never read, so several hundred lines of authored explanation sat in the MDX without reaching a reader. The field stays optional — a name and a type are sometimes the whole story — and the column only appears when at least one prop in the table has a description, so tables that pass none are unchanged.

### Changed

- `DocsHeader` renders `rightSlot` after the overflow menu rather than before it, so a control a site keeps in the bar — a second switcher, most obviously — sits next to the theme switcher pinned at the end of the row instead of being stranded on the far side of the overflow button. Sites passing `rightSlot` will see their control move one position right.
- `SearchButton` is a square icon button below the `md` breakpoint and a labelled field at `md` and above. It was `w-full max-w-[75%]` at every width, so on a 390px screen the search box claimed three quarters of the header and crushed the wordmark to a four-pixel sliver beside it — nothing overflowed, the row simply gave all its room to the widest thing in it. The `⌘K` hint now appears with the field at `md` rather than at `sm`, since a phone has no ⌘K to offer, and the button carries an `aria-label` for the icon-only state.
- `DocsHeader` gutters drop to `px-3` below `md` and the wordmark steps down to `text-base` below `sm`. The row carries a navigation trigger, the wordmark and up to five controls at 390px; the eight pixels the wider padding cost came straight out of the wordmark, which truncated mid-word. The mobile overflow trigger is `size-8` to match the other controls in the row.
- `@olwiba/cn` 0.1.40 → 0.1.41 (dev dependency).

### Fixed

- `APIReference` no longer forces horizontal page scroll on narrow viewports. The type column cannot wrap without becoming unreadable, so the table now scrolls inside its own container at a `28rem` minimum width rather than pushing the page sideways. Rows are top-aligned, which matters now that a description can run to several lines beside a one-line type.

## 0.1.46

### Added

- Sync the collapsing header and document Sandbox

### Changed

- Pin @olwiba/dx 0.0.28 for env:check
- Add env:check

### Fixed

- Pin @tanstack/react-router to the version the sites run

## 0.1.45

### Added

- Add a pre-paint theme init script
- Authorize protected assets before static delivery

## 0.1.44

No user-facing changes.

## 0.1.43

### Added

- `createDocsRoot` accepts an optional `headScripts` hook returning inline scripts, rendered first in `<head>` before the app's own bundle. This is for configuration the app must have before its modules evaluate — public env values, feature flags — and is the alternative to inlining them at build time behind a `VITE_` prefix, which bakes the value into the image and makes one name resolve from `process.env` on the server and `import.meta.env` in the browser. It is a function rather than a string so it is evaluated per render: on the server from the environment, in the browser from whatever that first render already wrote, which is what keeps the two markups identical through hydration. The returned strings are injected as-is and are treated as trusted — escape anything that could contain a closing script tag before returning it. Omitting the hook renders no extra scripts, so existing consumers are unchanged.

### Changed

- Publish workflow moved off actions pinned to Node 20: `actions/checkout` v4 → v7, `actions/setup-node` v4 → v5, `dorny/paths-filter` v3 → v4. The runners already force those versions onto Node 24 with a warning and will eventually stop running them.

## 0.1.42

### Added

- `createDocsRoot` accepts an optional `useSearchEnabled` hook, called during render so it can read a session. Returning `false` unmounts the search dialog entirely rather than hiding its trigger — on a gated site, hiding the button was never enough, because the provider registers a Cmd+K handler regardless, so search stayed reachable by keyboard for signed-out visitors and would list the titles of pages they cannot open, leaking the shape of the documentation to exactly the people it is gated from. Defaults to always-on, which is correct for public docs, so existing consumers are unchanged.

### Changed

- `@olwiba/cn` 0.1.35 → 0.1.37 (dev dependency).

## 0.1.41

### Changed

- `DocsHeader` renders the GitHub control as a disabled button with a tooltip when `githubBadge` is set, instead of a link with a badge pinned over it. Below the `sm` breakpoint there was no room beside the icon, so the badge sat centred on top of it — covering the thing it annotated. The tooltip carries the same text at every size and takes no space until asked for. It is a real `<button>` with `aria-disabled` rather than the `disabled` attribute, because a disabled button emits no pointer events and the tooltip explaining why it is disabled would never open; it is also opened on click, so the reason is reachable on touch screens where hover does not exist. With no `githubBadge`, the control is an ordinary link as before.
- `DocsMobileNav` now renders its trigger inline when the host page has no `#docs-mobile-nav-trigger` element, instead of rendering nothing. Previously a missing mount point left the sheet reachable only through a button that did not exist, so mobile navigation disappeared silently while the component looked correct in isolation. Consumers that do render the mount point are unaffected — placing the trigger in your own header is now opt-in rather than something you lose by forgetting an id.

### Fixed

- `Sandbox` toolbar no longer forces horizontal page scroll on narrow viewports. The viewport preset group was absolutely centred at every width, which reserves no layout width, so its four buttons overflowed the toolbar on a phone. Below `lg` the group rejoins normal flow as a full-width row beneath the tabs; at `lg` and above the centred layout is unchanged.
- Docs site homepage: the decorative isometric plane is pulled back and scaled down below 640px (it was translated 180px right and scaled 1.6x, putting nearly all of it off-screen on a 375px viewport), and the edge fade gradients are thinner on small screens so they no longer swallow the content they frame.

## 0.1.40

### Added

- `SandboxControls` is now exported from the package barrel. Demos render `<SandboxControls>` anywhere inside their own tree — including inside the preview iframe — and the children portal out to a bordered strip directly below the preview frame. Example switches and toggles stay out of the preview, where they would otherwise read as part of the component being documented. The portaled wrapper carries `data-slot="sandbox-controls"` for styling. Rendering `<SandboxControls>` outside a `<Sandbox>` renders nothing.

### Changed

- `Sandbox` expanded mode no longer clamps fixed-height previews to a 720px frame. A preview with an explicit `height` (or the 640px `shellPreview` default) now stretches to fill the expanded modal instead of stranding vertical space at every viewport preset. Auto-height previews are unchanged — they keep growing and scrolling the wrapper.
- `ErrorPage` falls back to the ambient `useUIVariant()` value when no `mode` prop is passed, so an `ErrorPage` inside a `UIVariantProvider` inherits the surrounding variant instead of resetting to the default.
- `@olwiba/cn` 0.1.34 → 0.1.35 (dev dependency).

## 0.1.39

### Changed

- `Sandbox` desktop viewport now fills the available preview width instead of being clamped to a fixed pixel width, so a docs page with a wide content column no longer letterboxes its own preview. The `mobile` (390px) and `tablet` (768px) presets and the drag-resizable `custom` viewport are unchanged.
- `@olwiba/cn` 0.1.29 → 0.1.34 and `@olwiba/dx` 0.0.19 → 0.0.23 (dev dependencies).

### Fixed

- `Sandbox` preview children now portal into the iframe (`createPortal`) instead of being rendered by a second React root created with `createRoot`. The separate root started a fresh React tree, so providers wrapping `<Sandbox>` — theme, router, docs context — were invisible to the previewed component and any consumer of them threw or fell back to defaults. Portaling keeps the children in the parent tree while still mounting them into the iframe document, so context flows through.
- The `@olwiba/cn` dev dependency was pinned to 0.1.20, which is not a published version and could never resolve — it blocked every workspace-root install.

## 0.1.36

### Changed

- `AsciiText` shine sweep animation slowed by 25%.

### Fixed

- `DocsFooter` links now collapse into an upward-opening dropdown menu behind an ellipsis button below the `md` breakpoint, so they no longer wrap onto a second line on narrow viewports.
- `createServer` now binds the returned `fetch` handler to the app instance (`app.fetch.bind(app)`), fixing lost-`this` errors when the handler is passed by reference to a server runtime.

## 0.1.35

### Changed

- `Sandbox` preview iframe now auto-sizes to its content when no `previewHeight` is set. A `ResizeObserver` inside the iframe document tracks the mounted root's height and resizes the iframe to match (writes only on change, so no resize feedback loop), with a 288px placeholder height before first measure. When `previewHeight` is provided, the previous fixed-height (`h-full`) behavior is unchanged. Expanded mode now makes the preview area a scrollable flex child (`flex-1 overflow-y-auto`) instead of clipping tall content.

### Fixed

- Docs SSR runtime dependencies are now included in the published package.

## 0.1.34

No user-facing changes.

## 0.1.33

### Added

- Add private access guards

### Fixed

- Close out Fable 5 findings — docs drift, Dockerfile bloat, site-only IsometricPlane

## 0.1.32

### Added

- Feedback feature: `FeedbackSidebarItem` component (plus `FeedbackSidebarItemProps` / `FeedbackSidebarPayload` types) exported from the main entry, and a new `@olwiba/docs/feedback` subpath export with the server-side helpers — `deliverFeedback`, `feedbackEnabled`, `validateFeedbackSubmission`, `getFeedbackEmailEnv` — covering pluggable email providers and rate limiting. TanStack Start compiles server fns from app source only, so each site writes two thin `createServerFn` wrappers around these helpers and passes them to `<FeedbackSidebarItem>`; see the demo site's `site/lib/feedback-server.ts` for the reference wiring.
- `browsePagesLoader` option on `createDocsRoot` — a server-side alternative to `browsePages` that runs in the root route loader during SSR (result is dehydrated to the client), so implementations can read the fumadocs source via a server fn without pulling its node-only runtime into the client bundle. Ignored when `browsePages` is set.
- `sidebarBottomSlot` prop on `DocsLayout` (surfaced as `bottomSlot` on `DocsSidebar`) — content pinned to the bottom of the sidebar viewport, pushed up by the footer at page end.
- `links` prop on `DocsFooter` (`DocsFooterLink[]`) — right-aligned links rendered before the changelog link.

### Changed

- `IsometricPlane` now server-renders its card-grid skeleton instead of returning `null` until mount (the seeded layout is deterministic and its chrome is theme-neutral, so SSR output matches hydration). The image layer stays client-gated: it waits until every unique image is fetched and decoded, then fades in populated instead of popping in one by one. Cards without a fixed height size themselves from the image's intrinsic aspect ratio so the skeleton doesn't collapse, and the scroll animation pauses under `prefers-reduced-motion`.

## 0.1.31

### Fixed

- SearchDialog updates synced from olwibaCN alongside the search relevance-order fix.

## 0.1.30

### Added

- `SearchDialogBrowsePage` type exported from package public API.
- `browsePages` prop on `SearchDialog`, `DocsProvider`, and `createDocsRoot` config — passes page metadata at render time instead of fetching `/api/pages` at runtime. Quick links (`items`) take priority; browse pages render when no quick links are set; neither renders `null`.

### Changed

- `DocsToc` scroll tracker refactored: merged the separate `useActiveItem` and `useScrollProgress` hooks into a single `useTocScrollState` hook. Geometry measurements (`measureTocGeometry`) and scroll math (`calculateTocScrollState`) extracted as pure functions. Scroll updates now batch through `requestAnimationFrame` — position cache is rebuilt on resize only, not on every scroll event.
- `shiki` moved from `devDependencies` to `peerDependencies` and added to `tsup` externals — consumers must supply their own `shiki@^3.0.0`.
- `sync-from-cn` script: `transformImports` is now exported for test use; `isSiteFile` detection now checks `startsWith('site/')` in addition to the `includes` check; `main()` is guarded behind a direct-invocation check so importing the module in tests does not auto-execute it.
- Search API route (`/api/search`) no longer imports `SortedResult` from fumadocs internals — replaced with a local `SearchResult` type and a generic `rankResults<T>` signature.
- `DocsHeader` imports `cn` from `../lib/utils` instead of `@olwiba/cn` (resolves incorrect peer reference in the published package).
- `sourcemap` disabled in tsup output.
- CI publish workflow: separate `Typecheck` + `Build` steps collapsed into a single `Check` step running `bun run check` (`types:check && build && test`).

### Added (dev)

- `vitest@^4.1.8` added as devDependency; `test` and `check` scripts added to `package.json`.

## 0.1.29

### Fixed

- `types:check` now targets only publishable source (`src/**`) via `tsconfig.package.json` — site and script type errors no longer block the publish CI step

## 0.1.28

### Changed

- Bumped `@olwiba/dx` from `0.0.10` → `0.0.18` and `@olwiba/cn` from `0.1.15` → `0.1.20`.
- `sync-from-cn` script now exits non-zero on missing upstream files — an incomplete sync can no longer silently produce a stale release.
- Demo lazy-import map extracted into `site/demos/registry.ts` as a single source of truth; `ComponentPreview` and the builder route both consume it instead of maintaining separate import lists.
- Builder preview pared back to a thin consumer of the registry, eliminating ~40 lines of duplicated component wiring.

### Added

- `AGENTS.md` — ownership map, hard rules (never edit `@generated` files, published packages only, tag-driven releases), command reference, and step-by-step sync-and-release workflow for AI agents and contributors.
- `workflow_dispatch` trigger on the publish workflow, allowing manual publish runs from the GitHub Actions UI without pushing a tag.
- `sync:build` script chains `sync` + `types:check` + `build` for a single-command full verification pass after a CN sync.

## 0.1.27

No user-facing changes.

## 0.1.26

No user-facing changes.

## 0.1.25

No user-facing changes.

## 0.1.24

No user-facing changes.

## 0.1.23

### Changed

- Switched publish workflow to npmjs OIDC trusted publishing with provenance. The bootstrap `NPM_TOKEN` is no longer used; `npm publish --access public --provenance` runs against the configured trusted publisher and signs an attestation visible on npmjs.

## 0.1.22

### Changed

- **Migrated from GitHub Packages to npmjs.** `@olwiba/docs` now publishes to the public npm registry. Bootstrap release uses a temporary scoped npm token; subsequent releases will switch to OIDC trusted publishing with provenance.
- Bumped `@olwiba/cn` devDep to 0.1.15 and `@olwiba/dx` devDep to 0.0.10 (both now resolved from npmjs).
- Dropped the GitHub Packages bunfig.toml shim from the Dockerfile - all `@olwiba/*` packages resolve from public npmjs without auth.

### Added

- 7-day `minimumReleaseAge` supply-chain cooldown via tracked `bunfig.toml`.
- OSS scaffolding: LICENSE (MIT), CONTRIBUTING.md, SECURITY.md, .github issue and PR templates.
- README banner header with sponsor/license/issues badges, footer with built-by and buy-me-a-coffee links.
- Populated isometric preview manifest with 30 docs component PNGs (homepage IsometricPlane).

### Fixed

- Synced CN's per-frame `getComputedStyle` perf fix into AsciiText so the homepage canvas does not tank fps when the IsometricPlane is on screen.
- Synced CN's IsometricPlane compositor optimisations: `contain: layout paint style`, `isolation: isolate`, `backface-visibility: hidden`, `fetchPriority="low"`, `loading="lazy"`, dropped redundant `transform-gpu`.
- Synced CN's `@keyframes` hoist out of `@theme inline` so production Tailwind v4 builds actually emit them (animations were dead in prod, fine in dev).

### Removed

- Tracked `.npmrc` (stale GitHub Packages auth shim, now in `.gitignore`).
- Tracked `bash.exe.stackdump` (Windows debug noise, now in `.gitignore`).
- Unused `src/assets/dosrebel.flf` font (now bundled in `@olwiba/dx`).

## 0.1.12

### Changed

- Synced latest dev banner runtime from `olwibaCN`, including segmented color rendering, white-by-default segment colors, and responsive width fallback behavior.
- Docs dev server banner config now defines a compact fallback variant (`oDOCS`) so narrow terminals degrade cleanly before plain-text fallback.

## 0.1.10

### Fixed

- **`Sandbox` `shellPreview` frame** — Removed `contain`/isolate hacks that fought embedded layouts. Shell previews now use `p-0`, a flex column, and `min-h-0` so app chrome (e.g. `SidebarProvider` + contained sidebars) fills the preview height instead of sizing to the browser viewport.

## 0.1.9

### Fixed

- `ActiveThemeProvider` now keeps the docs theme selection in `sessionStorage` instead of a long-lived cookie, and clears the legacy `active_theme` cookie when no explicit initial theme is provided.

## 0.1.8

### Added

- `Sandbox` now supports `shellPreview` for application-shell and sidebar-heavy examples that need a taller, internally scrollable preview surface.
- Added `Sandbox` component docs page content to the docs package site.

### Fixed

- `scripts/sync-from-cn.ts` now resolves the Nexus sibling-repo layout first, with fallback to the legacy workspace paths, so the CN -> DOCS sync flow works in the new ecosystem setup.

## 0.1.7

### Added

- **Consumer Sandbox registry API** for reusable docs integration across projects:
  - `registerSandboxes(...)`
  - `getSandboxDefinition(...)`
  - `SandboxDefinition` and `SandboxRegistryInput` types
- `Sandbox` now resolves definitions through registry lookups, allowing consumers (for example `olwibaUI`) to provide their own sandbox IDs and multi-file examples without forking the component.

## 0.1.6

### Added

- **`Sandbox`** — new interactive MDX component for complex examples with:
  - preview/code mode toggle
  - folder-based, collapsible file tree
  - resizable/collapsible file sidebar
  - desktop/tablet/mobile/custom viewport controls
  - expandable modal view with ESC-to-close and overlay click close
  - per-file copy action in the code header
  - syntax-highlighted code with line numbers
- **`sandbox-registry`** and demo assets for registry-driven multi-file sandbox examples.
- `Sandbox` is now included in default `mdxComponents` and exported from package root.

### Changed

- **Sync infrastructure** (`scripts/sync-from-cn.ts`) now includes Sandbox-related files and demo assets from `olwibaCN`.
- **Code styling** (`src/styles/docs.css`) now includes line-number gutter and empty-line handling for code blocks using line numbers.

## 0.1.5

### Fixed

- **`SearchDialog`** — ESC button no longer renders as an empty element on mobile; the entire close button is now hidden on small screens instead of just the text label.
- **`CopyButton`** — copy tick icon now uses the theme primary color instead of hardcoded green.
- **`CopyCommandButton`** — copy tick icon now uses the theme primary color.
- **`DocsCopyPage`** — simplified to a single `DropdownMenu` for all screen sizes, replacing the split desktop `DropdownMenu` / mobile `Popover` approach. Consistent appearance across breakpoints.
- **`DocsLayout`** — Copy Page button correctly positioned below the title row on mobile (left-aligned), separate from the desktop right-column placement.
- **`DocsSidebar`** — folder group labels now render as links when the folder has an index page, making category index pages reachable from the sidebar.
- **`DocsMobileNav`** — folder group titles now render as links with active state when the folder has an index page.

## 0.1.3

### Added

- **Builder** — visual drag-and-drop component composer at `/builder`. Browse all `@olwiba/docs` components, click or drag them into a canvas, reorder and remove blocks, then copy the generated imports and JSX. Canvas state persists to `localStorage`.
- **Builder docs page** (`/docs/builder`) — explains how the Builder works and links to the tool.
- **Status Pages docs page** (`/docs/status`) — documents the built-in 404 page and how to override it with a custom `notFoundComponent`.
- **`DocsNotFound`** — exported component rendering the default AsciiText 404 page. Can be used directly as `notFoundComponent` on specific routes.
- **`createDocsRouter`** — new factory that wraps TanStack Router's `createRouter` with `defaultNotFoundComponent: DocsNotFound` pre-configured, so loader-thrown `notFound()` errors render the styled 404 page automatically.

### Fixed

- Default 404 page upgraded from a plain `<h1>` to the `AsciiText`-based styled page, consistent with the homepage aesthetic.
- Sidebar no longer renders non-folder page-tree items (e.g. "Getting Started", "Themes") as phantom non-clickable section headers. Only folder nodes (i.e. the Components tree) are rendered from the tree.
- Removed the "Sections" label from the sidebar nav group — section buttons now render without a heading for a cleaner look.

### Changed

- Builder button removed from the homepage hero — the Builder is discoverable via the header nav and docs.
- Sidebar section buttons updated to include Builder and Status alongside Get Started, Components, and Themes.

## 0.1.2

### Added

- GitHub publish workflow (`.github/workflows/publish-package.yml`) to publish to GitHub Packages and attach `.tgz` package artifacts to workflow runs/releases.
- Explicit type export mappings for root and subpath exports (`./source`, `./mdx`, `./server`, `./themes`).

### Fixed

- Package type declarations are now emitted (`tsup dts: true`) and published.
- Declaration build now includes Node typings for server utilities.
- `createDocsRoot` not-found component typing aligned with TanStack route typing.

## 0.1.1

### Added

- **`DocsFooter`** — accepts optional `changelogUrl` prop; renders a changelog link in the bottom-right when provided. URL is no longer hardcoded, so each consumer can point to their own repo.

## 0.1.0

### Added

- **Theme system** — `ActiveThemeProvider`, `useThemeConfig`, `ThemeSelector`, `ThemeCodeBlock`
  - 7 built-in themes: Default, Emerald, Blue, Purple, Rose, Orange, Slate
  - Cookie-based persistence (`active_theme`), synced from olwibaCN
  - `themes`, `Theme`, `getThemeStyles`, `getThemeCode` utilities exported
- **`DocsLayout`** — full page layout component combining sidebar, TOC, header, footer, and mobile nav in one import
- **`DocsHeader`** / **`DocsFooter`** — page-level heading and footer components
- **`DocsMobileNav`** — mobile navigation drawer
- **`DocsCopyPage`** — copies the full page content as markdown
- **`CodeFence`** — syntax-highlighted code block with copy button
- **`CopyCommandButton`** — pre-styled copy button for shell commands
- **`APIReference`** — structured API documentation component
- **`createDocsRoot(config)`** factory — moves the shared layout shell (blueprint columns, `ActiveThemeProvider`, `RootProvider`, `SearchDialog` wiring, `Scripts`, `HeadContent`) into the package so layout fixes propagate to all consumers via `bun update`
  - Accepts `meta`, `favicons`, `header`, `footer`, `initialTheme`, `cssUrl`, and optional `notFoundComponent`
  - Exports `DocsRootConfig`, `DocsRootMeta`, `DocsRootFavicon` types
  - Includes a default 404 component

### Fixed

- Search results are now custom-ranked: page titles > headings > body text, core docs > component pages — previously fumadocs default ordering was used
- `DocsToc` overhauled — improved active heading tracking and scroll behaviour
- `DocsSidebar` — layout and active state fixes
- Vite alias maps `@olwiba/docs` → `./src/index.ts` so the demo site resolves the package from local source without requiring a prior dist build

### Changed

- `PageTree` re-export replaced with granular types: `PageTreeRoot`, `PageTreeNode`, `PageTreeItem`, `PageTreeFolder`, `PageTreeSeparator`

## 0.0.4

### Fixed

- `createServer` now uses absolute paths via `process.cwd()` - works correctly when imported from node_modules

## 0.0.3

### Added

- `createServer` export (`@olwiba/docs/server`) - Production server for TanStack Start apps
  - Uses Hono to serve static assets from `dist/client`
  - Routes SSR/server functions to TanStack Start handler
  - Configurable port and static patterns
- Deployment documentation in README

### Changed

- Updated `start` script to use new server.ts with Hono
- Dockerfile now copies server.ts for production

## 0.0.2

### Added

- `DocsProvider` component - wraps fumadocs RootProvider with pre-configured SearchDialog
  - Accepts `searchItems` prop for quick links in search dialog
  - Simplifies setup for consuming apps (single import vs manual RootProvider + SearchDialog wiring)

### Changed

- Site now uses `DocsProvider` internally (dogfooding)

## 0.0.1

### Added

- Initial release
- Core components: `DocsSidebar`, `DocsToc`, `SearchDialog`, `SearchButton`, `ModeSwitcher`, `Callout`, `CopyButton`
- MDX components and utilities
- Source loader utilities for fumadocs integration
