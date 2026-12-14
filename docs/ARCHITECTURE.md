# Architecture and reusable components

## Phase 15 — localized loading and notification scope (2026-12-12)

Existing React Router paths/guards now defer the project editor, profile and organization page modules through native route lazy loading; current SPA content remains mounted until the module resolves. Provider/Navigator/services/storage architecture is unchanged. Flutter's HtmlRichEditor listens to Quill document changes rather than every controller notification and cancels that subscription on disposal; serialized HTML, callbacks for content edits and explicit immediate Save reads remain. No backend/cache/scientific contract or broad architecture migration. Evidence, tradeoffs and regression boundaries (local historical reference).

## Phase 14 — native rendering and existing Explore

Flutter retains Provider/Navigator/services/Sqflite. Scroll-header decoration uses native sliver composition; topic routes host the original Explore panel and reuse catalog metadata through Provider, fetching only missing public data. General map circles/ownership aggregation/selection use the existing GeoJSON source and native layers; H3 stays separate. Basemap string preferences preserve the legacy satellite API and do not claim server scientific persistence. React topic links reuse Router/Radix/query cache. Implementation and boundaries (local historical reference).

## Phase 11.4.2 - project workspace controls (2026-12-11)

Only ProjectDetailPage opts into WorkspaceMapControls through ProjectMap.workspaceTools. Native Navigation/Geolocate/Fullscreen/Scale controls share the existing map position. Fullscreen targets body as the common ancestor of the original project shell and body-portaled Radix content; scoped fullscreen CSS hides the Navbar and retains the single panel/header tree. A local public-lifecycle adapter catches native Fullscreen API request rejections and exits on unmount. No global portal primitive, second map, source/camera reset or new resize loop. Architecture, evidence and limits (local historical reference).

## Current checkpoint - phases 10-11.3.2, 2026-12-11

Approved by product: Explore and project geographic workspace through 11.3.2, including separated coral rings, the compact observation sheet/viewer, integrated fit-aware header and its final white light-theme surface. This approval supersedes older pending-visual entries for these designs; it does not certify real backend/device/cartography behavior. Selective local commits consolidate only this scope; excluded Admin/Flutter/phase-6/evidence/data remain local. See checkpoint report (local historical reference) for exact inventory, test boundaries, ring diagnostics, commit resolution and handoff.

Next: phase 11.4, cartographic tools/controls, to be specified jointly with product; not implemented. Future improvement: reduce the prominence of Delete observation; do not implement it in this checkpoint. Preserve current APIs/permissions/scientific values and use installed Mapbox/native controls and existing design components. Real tile/style/GPU, backend/permissions/accounts, physical-device, screen-reader, domain association/native opening and general authentication/alias continuity limitations remain pending.


## Phase 11.3.2 - implemented, scoped verification, pending visual approval (2026-12-02)

Product approves the 11.3.1 content and requests an integrated observation header. The existing project shell now uses real CSS Grid rows/columns when the desktop header fits: one aside spans both rows, one 52px header aligns beside the original compact Navbar, and content starts at y=52 rather than y=165 in the comparable owner fixture. Approved panel widths and the content renderer remain unchanged. A local fit observer retains alternative A below the full Navbar when identity/control content does not fit; the original drawer and Telegram icon adapt to effective Navbar width. No portal, global selection state or map reinitialization. Phone Sheet remains; 768-1023px uses a compact below-menu header. Closing restores the original shell.

Build/TypeScript/scoped lint and 22 units pass; 42 seven-language layout cases, 50 panel regressions (36 size/theme/language), four real 125/200% zoom cases and explicit fit/resize/menu/focus checks pass. Zero adaptation API requests, one WebGL context, bundle +3,675 bytes; no speedup claim. All fixtures are synthetic. External Mapbox styles/tiles do not finish loading, so loaded-cartography verification and product visual approval remain pending. The prior unknown title of question 492 remains unresolved. Branch design/HEAD 74c20ba; no install/commit/push or excluded-app edits. Report, captures and evidence (local historical reference).


## Observation refinement — phase 11.3.1 (2026-11-30)

Manual width state is removed; the existing inline aside/Sheet composition uses a CSS container budget and the original map resize hook. ObservationTeamData shares ObservationValues without a second field interpreter. Gallery items preserve image-array order and question captions; one Radix viewer owns photo navigation, local zoom state and focus restoration. Native scrolling plus mouse Pointer Events update scroll refs during panning, with no React movement state or new image resources. No query, backend model, map source or global UI primitive change. Audit (local historical reference).

## Observation consultation — phase 11.3 (2026-11-30)

ObservationPanel retains a nonmodal Radix root: desktop workspace content is an inline aside; narrow/public contexts reuse Sheet. Local consultation width survives observation navigation and resets on close. Existing map ResizeObserver owns native resizing; map source/key/layer/camera code stays unchanged. ObservationValues shares capture choice normalization; ObservationGallery owns a question-scoped Radix viewer. Public detail adaptation retains existing image question_id without manufacturing image IDs. Queries, privacy gates and capture forms are unchanged. Architecture and boundaries (local historical reference).

## Phase 11.2 - implemented, provisional coral, pending visual approval (2026-11-29)

OWN_COLOR (#F26B5B) is the provisional authorship token for future Flutter parity, not an official foundation brand claim or UI destructive/scientific value color. Native own_count aggregation makes only verified all-own clusters coral; mixed/foreign/unknown remain blue, navy cluster numbers improve contrast. Strict ownership and viewer-scoped map caching reuse existing flags/personal IDs, no additional ownership API. Scientific palettes, H3, selection and 11.1 panel layout stay unchanged. Evidence, tests, metrics and limitations (local historical reference). Preservation exception: an accidental old runner invocation overwrote phase-11.1 checks.json and five screenshots; original bytes not recoverable, exact digests recorded, old report annotated. New regression outputs are separate; all excluded source and other evidence preserved. No commits/push. Full browser reload needed for the new clusterProperties in an already-open development map.

## Phase 11.1 - implemented, scoped verification, pending visual approval (2026-11-29)

Product confirms Home and Explore visually approved; prior Explore-pending entries are superseded for that scope. Detail now reuses permanent desktop compact Navbar (52px; mobile64px), original 288px sidebar with mounted inert hide/restore and dedicated nonoverlay restore toolbar, information scroll above fixed participation/download/Mine, and bottom Radix administration closed by default. More actions retains creator-only existing delete confirmation. No permissions, scientific map sources, map configuration, new observers or API queries changed. Existing useMapResize handles the final immediate layout change; continuous animation discarded after a limited local trace, without a speedup claim. Report, measurements, screenshots and checks (local historical reference). Old Explore source, mobile promotion, maps and excluded Admin/Flutter/phase-6/evidence remain intact. No dependencies, commits or push. Next: product review; full native/device/backend/scientific-layer validation remains separate.

Current checkpoint (2026-11-29): appearance implemented, mobile audit completed and download promotion visually approved; Home remains closed. Native opening (9.4.3) is deferred. Next: phase 10 Explore review with product, no implementation yet. Selective checkpoint and verification (local historical reference).

## Current React shell and local development tooling

- Phase 9.3: appearance-init.js is the single browser preference/effective-theme store, synchronously injected into both HTML heads by appearance-plugin.ts. The React hook subscribes only appearance UI/catalog consumers; App/auth/router remain unchanged. One system media listener per document, guarded initialization, no backend state. Existing root dark tokens and Tailwind variants share the same class. Details (local historical reference).

- Geonity UI is the isolated react/dev-ui Vite entry, importing original components/tokens with local fixtures/providers and strict request isolation. It rejects production builds, has no normal app route and does not auto-load Mapbox/Recharts. [Catalog instructions](../react/dev-ui/README.md).
- HSL semantic tokens and Tailwind mappings stay in src/index.css; local shadcn/Radix wrappers use CVA/cn(). Theme-aware Tiptap prose, off-Switch input color and coordinate ARIA descriptions are implemented; no second library or new dependencies.
- Home reuses HomeHero, ContinueProjectCard, DiscoverProjectCard/ProjectCard, ManageCard and ImpactCard. CSS Grid uses actual available widths. Greeting uses existing auth/profile first_name and account/browser/session flags; it is not server onboarding. i18next dictionaries remain flat strings in all seven locales.
- AppLayout owns one capture/passive scroll listener on app-outlet, accepting only the direct route-root scroll. Navbar remains outside that scrollport and uses one functional tree: 64/52px, activation >80px, expansion <=24px, route-key/initial synchronization, cleaned RAF/media listener. Nested scroll is ignored. Editor/new-project/observation routes, detail's non-scrolling outer root and narrow budgets retain fixed height; public map/contribution layouts are separate.
- Phase 9.2.2 preserves the sidebar's token border, 20/16px padding and 16px radius, adding Tailwind bg-card/30 and a static 6px backdrop blur. Home-only gutters preserve the shared width cap. Navbar keeps its functional tree and scroll detector, with coordinated 200ms CSS property transitions and transparent 44px compact pointer targets; normal-state geometry is unchanged. Measurements and limits (local historical reference).

See the 9.2.1 report (local historical reference) for evidence and exceptions; existing reuse map below remains applicable.

As consolidated 2026-11-26. [Monorepo README](../README.md), [backend pointer](../api/README.md).

## Boundaries

| Directory | Responsibility |
| --- | --- |
| `react/` | Web: React 19, TypeScript, Vite, React Router, TanStack Query, auth store, Tailwind/shadcn/Radix, Mapbox GL |
| `admin/` | Separate React/Vite administrative application; do not merge its design/state into the web app |
| `flutter/` | Native Flutter application: Provider, Navigator, service/model/widget layers, Sqflite, Mapbox, Geolocator |
| `api/` | README only; real DRF/PostGIS backend is `Ibercivis/citsci-api`, outside this checkout |
| `docs/` | Cross-application contracts, decisions and selective context entry points |

## React reuse map

- `src/router.tsx` owns routes/auth wrappers/legacy redirects. `AppLayout` reserves navigation height with Flexbox/`100dvh`; screens own their intended scroll. `Navbar`, `SiteFooter`, `PageHero`, shared search and UI primitives are existing integration points.
- `src/api/{home,explore,manage,orgExplore,projects,...}.ts` adapt actual responses, optional endpoint fallbacks and personal/global semantics. `collection.ts` handles arrays/DRF pages with same-resource/origin/session checks; `endpoint-fallback` is shared infrastructure, not proof every optional endpoint is deployed.
- Feature folders: `components/home`, `main`, `manage`, `organizations`, `profile`, `project-editor`, `map`, `observation-form`, `stats`. Prefer these over page-local copies.
- Profile: `ProfilePage`, `ProfileDialogs`, `profile-data.ts`, `profile.css`. Data remains in query cache/auth state; transient expansion/dialog state is local. Names/country/nullable fields are normalized; saved state updates only after a confirmed response.
- Creation: `NewProjectStart` is the initial name/resume view inside `ProjectFormPage`. The existing editor owns validation, field IDs, localization, dirty state, API persistence and six tabs. Do not introduce a parallel editor controller for a layout change.
- Scientific maps: `mapConfiguration.ts`, `mapDraftStorage.ts`, `MapConfigurationEditor`, `ProjectMap`. Local visualization drafts are versioned and scoped to user/project; they do not publish server state. `useMapWorkspaceHeight` calculates remaining viewport space; `use-map-resize` supports native map resizing.
- Translations: existing flat locale dictionaries, current supported-language helper and fallback. Preserve raw multilingual data independently of display-language resolution.

## Flutter reuse map

- `main.dart` retains the real Navigator, startup readiness, theme/locale and service lifecycle. `WelcomeFlow` overlays onboarding without replacing routes. `screen_routes.dart` supports route-aware presentation reset.
- `home_screen.dart`, `explore_projects_screen.dart`, personal activity/management screens and `mobile_navigation.dart` own primary navigation. Keys reset transient presentation while preserving loaded data and editor drafts.
- Home/Explore models and services keep participation/recommendation metadata separate where needed. Personal activity supports deferred, deduplicated loading and safe pagination.
- `ProjectDetailContent`, organization widgets, `OwnProfileContent`, `BrandWash`, `MapContextHeader`, observation question/map widgets and semantic theme/icons are reusable presentation components.
- Editor: `ProjectEditorDocument`, `ProjectDraftStore`, `ProjectEditorController`, `ProjectEditorService`; workspace/form-builder/question screens reuse editor widgets. Local documents are owner-scoped in preferences; durable cover media lives in support storage. Existing remote editing uses changed-field PATCH and current role/version checks.
- Observation capture: location controller plus embedded/full-screen Mapbox widgets; selection confirmation does not send an observation. Media store/pending store/sync service preserve copies and original timestamps; offline queue ownership remains a separate unresolved problem.
- Startup: SVG-derived Flutter painting and Android resources; native Android 12+ animation bridges into the real first-route readiness. Preview/benchmark targets in `tool/` are deliberately isolated.

## Cross-platform invariants

- Community routing lives in `react/src/lib/community.ts`, `admin/src/lib/community.ts` and `flutter/lib/config/community.dart`: Spanish interface selects the Spanish destination, other languages the English destination; Flutter also selects the platform-specific invitation. Reuse these helpers and do not copy invitation URLs into components or documentation.

- Project drafts, local map configuration and queued scientific observations are three different storage domains; do not conflate them.
- Preserve persistent question IDs, boolean/zero values, full translations, private-data rules, actual organization roles and precise-vs-H3 boundaries.
- Server authorization is authoritative. Hiding a draft, disabling a contact field or filtering client lists is not a backend privacy fix.
- Cache invalidation/session checks must prevent stale UI data from being attributed to another user; do not assign an unowned legacy queue to the current account.
- Public web app-entry links and Flutter project links preserve private-project access gates and initial-route readiness. Sharing a link never grants administrator membership.

No state-management migration, backend replacement, new design system or generalized dependency upgrade was authorized by the responsive/documentation tasks.
