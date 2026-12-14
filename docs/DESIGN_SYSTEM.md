# Design system and approved visual constraints

## Shared neutral control outlines — 2026-12-13

User-requested rest-state strokes are neutral gray in both clients: React `--input` and Flutter ColorScheme.outline/inputDecorationTheme use equivalent light/dark colors. Resting fields have no selection ring; keyboard focus stays blue and errors retain their semantic treatment. Neutral field contrast/focus tests cover both themes. Card/divider borders and scientific ownership/selection signaling are separate tokens and are not changed by this correction. The map editor gains height by compacting its existing heading/spacing and reusing the measured viewport-height mechanism, not by resizing scientific symbols or redesigning the map.

## Flutter live review — requested refinements, 2026-12-12

Home/Explore reuse the existing Home topic pill as shared TopicPill: first topic and +N have independent surfaces/actions, original semantic colors, 6px radius and 7×4 padding. Home now retains real embedded topic IDs for overflow. My-space wash moves to the existing title/Participation/Management header, replacing the band below it; this supersedes only that phase-14 panel-wash placement. Other Home/Explore washes and insets stay. The organization member count gains a dropdown affordance and native lazy sheet with supplied names/IDs; no contact emails or new write controls. Description expansion uses native line metrics and ignores trailing paragraph margin, preserving source HTML and long-content expansion. Synthetic checks/readable component captures and pending phone update (local historical reference). No general redesign or performance claim.

## Phase 14 — preserve mobile design

Flutter's approved identity, header/navigation, typography and outer insets remain. Washes move with initial scroll content; optional covers leave less empty profile space. Native general-map styles reuse React blue `#2463EB`, coral `#F26B5B` and orange `#F97316` with mobile radii, while scientific/H3/picking roles stay distinct. Neutral tools keep 48px targets and gain subtle boundaries without blur. Topic actions reuse existing tags and real IDs. No desktop-layout transplant or new design system. Evidence and pending native review (local historical reference).

## Phase 13 - shared fields and contextual growth (2026-12-11)

Field-focus follow-up: focused React fields now color their existing boundary with the primary blue and reinforce it inward by 1px, without an external outline or a dimension change. This supersedes the earlier external field ring below. Actual invalid fields keep the destructive boundary. Shared primitives, rich text, composite searches/inline choice inputs and native map-configuration fields reuse `field-controls.css`; action/link/map-control keyboard indicators remain independent. Organization More Filters shares the desktop filter row and its 36px height, retaining a 44px coarse-pointer minimum and narrow-screen wrapping. Before/after and verification (local historical reference).

Login/error follow-up: shared Radix notices now have 12px separation, bounded scrolling, reserved close-control space and a permanently visible inherited-foreground X (localized accessible label, keyboard focus, 44px coarse-pointer target). Existing semantic error surfaces/notice limit/dismissal stay. Login error text and default Zod messages follow the UI language; reset link follows Password. Synthetic before/after checks (local historical reference).

Implemented, pending visual review: `field-controls.css` promotes the phase-12 82/18 input/background mix into original Input/Textarea/SelectTrigger/CountrySelect/RichTextEditor. Root HSL tokens and selected/error/disabled/scientific roles stay. Field focus uses a visible 2px ring; decorative shadows are removed. Stable dialog boundary ratios: 3.33:1 light / 4.43:1 dark; focus 5.17:1 / 4.11:1, without a universal accessibility claim. Geonity UI shows actual production states.

Context limits: Home/Manage 1600px, New Project 1480px, Explore/organizations retain 1920px with bounded large-screen tracks, activity 960px, organization dialog 740px with internal scroll/viewport clearance/fixed actions. No global maximum. Laptop reference columns/widths and map/editor workspace budgets remain. Comparisons and captures (local historical reference).

## Phase 12 - observation capture (2026-12-11)

Implemented, pending visual approval: capture-only field borders mix the existing input/background tokens (82/18), avoiding a new global variant or fixed functional color. Measured text-field boundary contrast is 3.33:1 light / 4.43:1 dark; the illustrative #D1D5DB alone would lose the required boundary contrast. Corporate-blue 2px input focus, existing button focus rings and disabled states remain; actual RHF errors use destructive tokens. Type metadata is small, muted and unfilled. Original mandatory asterisks remain. Location and dynamic data are distinct sections; no scientific grouping is inferred. Desktop sidebar is 400–480px within the actual container, reserving 360px for the map. Phone tabs/QR stacking are retained. Native capture controls reuse phase-11.4 surfaces without fullscreen/scientific tools. Report and before/after evidence (local historical reference).

## Phase 11.4.2 - project navigation tools (2026-12-11)

Approved scope implemented, pending visual approval: one project-only native navigation rail, real workspace fullscreen retaining panels, and native metric scale. Card surface 88% with verified 6px backdrop blur; 96% fallback. Existing semantic tokens, 40px fine-pointer/44px coarse-pointer targets, dynamic compass and native location states remain. Dark focus uses the existing foreground token after the original ring measured below 3:1 over an extreme light background; no global token change. Normal observation header and scientific signaling remain. Report and visual evidence (local historical reference).

## Current checkpoint - phases 10-11.3.2, 2026-12-11

Approved by product: Explore and project geographic workspace through 11.3.2, including separated coral rings, the compact observation sheet/viewer, integrated fit-aware header and its final white light-theme surface. This approval supersedes older pending-visual entries for these designs; it does not certify real backend/device/cartography behavior. Selective local commits consolidate only this scope; excluded Admin/Flutter/phase-6/evidence/data remain local. See checkpoint report (local historical reference) for exact inventory, test boundaries, ring diagnostics, commit resolution and handoff.

Next: phase 11.4, cartographic tools/controls, to be specified jointly with product; not implemented. Future improvement: reduce the prominence of Delete observation; do not implement it in this checkpoint. Preserve current APIs/permissions/scientific values and use installed Mapbox/native controls and existing design components. Real tile/style/GPU, backend/permissions/accounts, physical-device, screen-reader, domain association/native opening and general authentication/alias continuity limitations remain pending.


Observation header surface (2026-12-11): product requests a white header instead of the dark integrated strip. Removed the local dark palette override in project-workspace.css; the header now uses the panel's shared background/foreground tokens (white in light mode, matching panel surface in dark mode). Height stays 52px; global Navbar, layout and controls retain their existing implementation. Production build/TypeScript pass. Synthetic Chromium before/after captures verify matching header/panel surfaces in both themes and the unchanged dark Navbar. Recorded colors and geometry (local historical reference). This supersedes 11.3.2's dark-header visual choice; no install, commit or push.


## Phase 11.3.2 - implemented, scoped verification, pending visual approval (2026-12-02)

Product approves the 11.3.1 content and requests an integrated observation header. The existing project shell now uses real CSS Grid rows/columns when the desktop header fits: one aside spans both rows, one 52px header aligns beside the original compact Navbar, and content starts at y=52 rather than y=165 in the comparable owner fixture. Approved panel widths and the content renderer remain unchanged. A local fit observer retains alternative A below the full Navbar when identity/control content does not fit; the original drawer and Telegram icon adapt to effective Navbar width. No portal, global selection state or map reinitialization. Phone Sheet remains; 768-1023px uses a compact below-menu header. Closing restores the original shell.

Build/TypeScript/scoped lint and 22 units pass; 42 seven-language layout cases, 50 panel regressions (36 size/theme/language), four real 125/200% zoom cases and explicit fit/resize/menu/focus checks pass. Zero adaptation API requests, one WebGL context, bundle +3,675 bytes; no speedup claim. All fixtures are synthetic. External Mapbox styles/tiles do not finish loading, so loaded-cartography verification and product visual approval remain pending. The prior unknown title of question 492 remains unresolved. Branch design/HEAD 74c20ba; no install/commit/push or excluded-app edits. Report, captures and evidence (local historical reference).


## Phase 11.3.1 — implemented, pending visual approval (2026-11-30)

The approved 11.3 structure now uses a compact Observation #ID header and one CSS-adaptive width. Team data precedes photographs in a shared semantic info-blue surface; actual numeric primitives are prominent, while strings/units and other answers keep their original interpretation. One captioned photo grid retains question context. Its existing Radix viewer uses a local near-black token scope, 100–400% image zoom and native scrolling/panning without changing the app theme or original answer renderer. Dimensions, contrast and verification (local historical reference).

## Phase 11.3 — implemented, pending visual approval (2026-11-30)

The observation consultation panel reuses semantic surfaces, original Buttons/Badges/Tooltips and Radix focus/overlay primitives: universal localized title plus real ID, fixed navigation, one scrolling content region, normal/expanded desktop widths, question-scoped photo galleries and neutral administrative values. Dynamic answer rows preserve schema order, original values/precision and historical fallbacks; no unit or scientific meaning is inferred. Product explicitly retains the current orange selection, blue points/clusters, separated coral rings and legend, superseding earlier pending cartographic presentation approval; official foundation confirmation of coral remains separate. Implementation, dimensions and evidence (local historical reference).

Latest authorship decision (2026-11-30): blue-filled points/clusters with separated coral rings; cluster ring means at least one verified own observation, including mixed groups, superseding coral exclusive-cluster fill. Removed exclusive-cluster legend row. Two native ring layers share the original source; no data/filter/panel changes. Four targeted tests, TypeScript/scoped lint and connected synthetic detail regression pass; new captures isolated in own-observations-11.2-2026-11-30-separated-ring.

Latest cartographic refinement (2026-11-30): own individual points keep blue fill with 2px coral ring; all-own clusters keep coral fill. Updated localized legend differentiates them. Four ownership/color tests, TypeScript and scoped lint pass; prior screenshot/bundle evidence predates this visual refinement. See phase-11.2 report.

## Phase 11.2 - implemented, provisional coral, pending visual approval (2026-11-29)

OWN_COLOR (#F26B5B) is the provisional authorship token for future Flutter parity, not an official foundation brand claim or UI destructive/scientific value color. Native own_count aggregation makes only verified all-own clusters coral; mixed/foreign/unknown remain blue, navy cluster numbers improve contrast. Strict ownership and viewer-scoped map caching reuse existing flags/personal IDs, no additional ownership API. Scientific palettes, H3, selection and 11.1 panel layout stay unchanged. Evidence, tests, metrics and limitations (local historical reference). Preservation exception: an accidental old runner invocation overwrote phase-11.1 checks.json and five screenshots; original bytes not recoverable, exact digests recorded, old report annotated. New regression outputs are separate; all excluded source and other evidence preserved. No commits/push. Full browser reload needed for the new clusterProperties in an already-open development map.

## Phase 11.1 - implemented, scoped verification, pending visual approval (2026-11-29)

Product confirms Home and Explore visually approved; prior Explore-pending entries are superseded for that scope. Detail now reuses permanent desktop compact Navbar (52px; mobile64px), original 288px sidebar with mounted inert hide/restore and dedicated nonoverlay restore toolbar, information scroll above fixed participation/download/Mine, and bottom Radix administration closed by default. More actions retains creator-only existing delete confirmation. No permissions, scientific map sources, map configuration, new observers or API queries changed. Existing useMapResize handles the final immediate layout change; continuous animation discarded after a limited local trace, without a speedup claim. Report, measurements, screenshots and checks (local historical reference). Old Explore source, mobile promotion, maps and excluded Admin/Flutter/phase-6/evidence remain intact. No dependencies, commits or push. Next: product review; full native/device/backend/scientific-layer validation remains separate.

## Phase 10.1 - implemented, scoped verification, pending visual approval (2026-11-29)

Explore retains its centered MainHero and unchanged ProjectCard, with bounded 840px search, wrapper focus, Home-style scoped gutters and four visible neutral-default filters. Theme search/multiple checkboxes reuse installed Radix Popover and original controls; OR across topic IDs, AND across dimensions over the already complete cached catalog, repeated SPA topic params only. No added API request/backend parameter. Geography intentionally preserves existing global-project inclusion for country selections; Recommended/defaults remain unchanged. Counter/sort share a result row; reset restores active and preserves unrelated URL params/hash. Home/Navbar/appearance/mobile promotion, public QR/maps, permissions and scientific values stay unchanged. Measurements, captures, checks and limitations (local historical reference). No dependencies, commits or push; Admin/Flutter/phase-6 excluded work preserved. Next: product visual review of Explore, no further design scope inferred.

Current checkpoint (2026-11-29): appearance implemented, mobile audit completed and download promotion visually approved; Home remains closed. Native opening (9.4.3) is deferred. Next: phase 10 Explore review with product, no implementation yet. Selective checkpoint and verification (local historical reference).

## Phase 9.3 - browser appearance selection

Implemented Light/Dark/System in the existing avatar menu using the original Radix menu radio wrappers, Phosphor glyphs and shared semantic surfaces/focus tokens. Radio indicator and border identify selection beyond color; Left/Right move within the row, native menu Up/Down/Enter/Space/Escape remain. The menu stays open after selection. Normal/compact navigation and Home geometry remain unchanged. One shared browser store initializes synchronously before React; Tailwind dark utilities now follow the same root class as existing tokens. Rich-text prose inherits its container text color to remain legible in the existing light project-editor panels; scoped dark editor outline actions use the existing info token on their dark semantic surfaces. No new palette, scientific-layer change or global transition. Architecture, checks, captures and remaining screen-specific dark-mode gaps (local historical reference).

## Phase 9.2.2 - approved, implemented and locally verified

Product visual acceptance is now approved (2026-11-27), superseding the pending acceptance recorded below. React Home design is closed except confirmed defects or future functional needs. Phase 9.3 is next; no design changes were made during the checkpoint.

Home-only gutters now use clamp(24px, 5vw - 40px, 80px), retaining 18px mobile and the 120rem width cap. Participation dates and Home section icons lose decorative backgrounds; original type, glyphs and Add observation action remain. The common sidebar keeps its border/radius/padding, with semantic Tailwind bg-card/30 and static backdrop-blur-[6px], no shadow. Compact navigation coordinates 13/18px links, 16px icons, 26px logo and 28px avatar for 200ms ease-in-out; transparent pseudo-elements retain at least 44px pointer targets. Normal navigation is pixel-identical in 12 comparisons. Scroll logic and reduced-motion behavior remain. Sampled contrast, 36 responsive cases and measured scroll limits: 9.2.2 report (local historical reference). Product visual acceptance remains pending; global tokens, StatusBadge and scientific colors are unchanged.

## Phase 9.2.1 - quiet outline and adaptive global navigation

Home aside now has one transparent 1px border-token outline, existing 16px radius and 20/16px padding; project widths unchanged. AppLayout owns one passive capture listener for direct route-root scrolling: 64 -> 52px above 80px, normal at <=24px; 200ms/reduced-motion aware. No nested map/editor scroll activation; workspace/form routes and non-scrolling outer roots retain 64px, narrow budget below 768px unchanged. No new query/dependency/timer. Greeting was not changed: existing first_name data updates correctly, reload welcome and later-session hour greeting verified; actual private-account field availability not inspected. TS/build, scoped lint, 27 unit, 50 main browser, 32 responsive cases pass; editor-dev 21/21, empty-map-token frozen editor 19/21 with two configuration-limited checks recorded. Header sequence changes state twice; listener balance 1/1/0 across SPA/unmount. Bundle +1,672 bytes. Detailed report and captures (local historical reference). No Flutter/Admin edits, commits or push. Next: product review at http://127.0.0.1:5197/; theme selector remains phase 9.3.

## Phase 9.2 - Home editorial hierarchy

Home now uses an account-scoped browser welcome or device-hour greeting with existing first_name data, no Home search mount, and original Button/Link to Explore. Welcome survives same-tab reload; first browser visit is not historical onboarding. Seven flat i18next locales; no new API/timer. Sidebar retains all data/states with editorial type, no surfaces/shadows/decorative icons, and an accessible Manage text link. Existing discovery/cards/navigation/colors remain. Local Continue stacking threshold is 17rem; header 28-32px and 48-64px upper space. Verified: TS/build, 27 unit tests, 50 browser checks, 32 responsive/real-zoom samples, no extra fixture requests; changed production TS lint clean. Large counters tested after localized wrapping fix. Bundle +7,356 bytes, no dependencies. No Flutter/Admin edits, commits or push. Details, captures and limits (local historical reference). Earlier phase-9.1 generic/search-header and panel-surface decisions below are superseded only by this explicit product approval. Normal review remains http://127.0.0.1:5197/.

## Phase 9.1 - Home spacing and responsive refinement

Approved Home composition retained; implemented only in react/src/styles/home.css. Home-scoped spacing overrides existing height-compressed tokens with bounded width-based values; 24-28px hero, 22-26px section titles, 44-56px main impact. Discovery uses content-width Grid with a 15rem minimum and four-slot cap; Continue retains its original three-item limit and stacks date/action below 19rem card content. Sidebar redistributes at the existing 1150/700px budgets. Colors, radii, icons, components, data and navigation remain unchanged. Measured before/after, captures and limits (local historical reference).

## Phase 8.1 - verified final adjustments, 2026-11-27

RichTextEditor prose colors now use existing foreground/muted-foreground/primary tokens; editable text is theme-aware. Off Switch uses bg-input after measured insufficient track contrast; this supersedes the phase 8 preservation choice below. Checkbox and all existing focus mechanisms are retained after real Tab/Shift+Tab checks. Coordinates now expose invalid state and associated localized hidden errors without changing layout or scientific behavior. Alert, StatusBadge, brand and scientific palettes remain unchanged. Evidence and limitations (local historical reference).

## Phase 8 approved semantic consolidation — 2026-11-27

Status: approved and implemented in React; verified only in the targeted Chromium fixtures described in the phase report (local historical reference). This is not launch readiness or full accessibility certification. Corporate references #2463EB / #061128, primary and structural theme values stay unchanged. Red #DC3545, green #16865C, amber #B7791F and blue #2463EB guide the hue families; role/theme-specific tones below provide actual contrast.

Canonical definitions: react/src/index.css, HSL channels mapped through @theme inline. This table documents that source; it is not a second editable palette. Success/warning/info tokens are message text/icon colors, not general solid button backgrounds. Only destructive needs both solid and message foreground roles.

| Token | Light HSL | Dark HSL | Responsibility |
| --- | --- | --- | --- |
| --destructive | 354 70% 40% | 354 70% 40% | Solid destructive Button/Badge/Toast; includes existing translucent hover |
| --destructive-foreground | 0 0% 100% | 0 0% 100% | Text on solid destructive actions |
| --destructive-text | 354 70% 38% | 354 90% 80% | Error text/icons and text-only destructive actions |
| --destructive-surface | 354 85% 97% | 354 45% 15% | Soft error surface |
| --destructive-border | 354 65% 45% | 354 65% 65% | Error message/control boundaries and existing coordinate error focus color |
| --success | 157 75% 23% | 157 60% 75% | Confirmation text/icons |
| --success-surface | 157 60% 96% | 157 45% 12% | Soft confirmation surface |
| --success-border | 157 60% 32% | 157 55% 60% | Confirmation message boundary |
| --warning | 36 90% 25% | 40 90% 78% | Warning text/icons |
| --warning-surface | 40 100% 96% | 36 50% 13% | Soft warning surface |
| --warning-border | 36 75% 35% | 40 70% 58% | Warning message boundary |
| --info | 221 80% 36% | 217 95% 82% | Information text/icons, independently of primary |
| --info-surface | 221 80% 97% | 221 50% 15% | Soft information surface |
| --info-border | 221 65% 45% | 217 85% 70% | Information message boundary |
| --input | 221 14% 48% | 218 20% 61% | Necessary field boundaries, separately from decorative --border |
| --border | 221 13% 91% | 221 28% 20% | Unchanged decorative borders, outline Button and unchecked Switch |
| --ring | 221 83% 53% | 221 83% 58% | Unchanged normal focus color |
| --stats-negative | 336 84% 50% | 336 84% 55% | Frozen data-trend color; main-page preserves 0 72% 44% in both themes |

Existing Alert CVA keeps default/destructive/success and adds info/warning. Default retains neutral colors, structure and default role=alert; explicit role overrides remain available. New nonurgent catalog examples use role=status; visual variant and announcement urgency remain independent. Example: <Alert variant="success" role="status"><AlertDescription>Saved locally.</AlertDescription></Alert>. Tailwind text-destructive-text is for text-only error actions; bg-destructive text-destructive-foreground remains for solid actions. Shared CVA classes use bg-success-surface text-success border-success-border, not local hex overrides.

Input/Textarea/Select, CountrySelect and RichTextEditor inherit stronger --input. Decorative --border stays unchanged. Outline Button now uses border-border, and unchecked Switch uses bg-border: both preserve their former effective colors rather than inheriting the field-boundary change. Editor selectors follow the renamed classes; its destructive color now reads the semantic text token. Coordinate error boundaries/focus colors use destructive-border, with unchanged thickness and validation behavior. General focus tokens, offsets and indicator geometry are unchanged.

Only the contradictory .main-page --destructive override is removed. Its primary and all structural/layout/focus declarations remain. Portal content resolves the same canonical semantic tokens at the document root. StatusBadge is an approved component-specific exception, preserving active #17651f/#e1f3df, draft #895300/#fff0d1 and ended #43516b/#ecf0f6 exactly in both themes. No new StatusBadge variants.

Scientific exceptions: --stats-1/2/3/neutral and map layers/palettes are untouched. StatCard's down-arrow previously inherited destructive; --stats-negative freezes its old global light/dark colors (336 84% 50% / 336 84% 55%) and the former main-page data color (0 72% 44%) to avoid recoloring a data trend. That frozen pink is data-specific, not a remaining UI destructive token.

Future functional messages/actions/states follow the permanent rule in AGENTS.md: shared semantic tokens/variants, with specific justification for hardcoded exceptions. Brand/scientific/component-specific approved colors are separate responsibilities. No performance improvement is claimed.

As consolidated 2026-11-26. Read [PRODUCT](PRODUCT.md) for composition and [DECISIONS](DECISIONS.md) for status. Reuse the implementation; this document is not a second token source.

## Sources of truth

Phase 8 supersedes the phase 7.2 semantic-color proposals: [current measurements and scope](../react/dev-ui/SEMANTICS.md). Shared HSL values come from index.css and its Tailwind v4 mappings. The scoped primary remains unchanged; the redundant main-page destructive override is removed. Historical phase 7.2 evidence remains dated below the current catalog semantics.

Development-only visual reference: [Geonity UI](../react/dev-ui/README.md), launched with its own Vite config and HTML entry. It imports the original wrappers/tokens; it is not a second component library or a production route. Do not change components to match catalog-specific styling.

| Surface | Existing source |
| --- | --- |
| React foundations | `react/src/index.css`, `components/ui/` (shadcn/Radix) |
| React main views | `styles/main-pages.css`, `styles/home.css`, `styles/responsive.css` |
| React profile/editor | `components/profile/profile.css`, `components/project-editor/{editor.css,new-project.css}` |
| Flutter foundations | `flutter/lib/theme/{app_theme.dart,app_icons.dart,screen_insets.dart}` |
| Brand assets | Existing logos, `react/src/assets/geonity-header-gradient.svg`, `flutter/assets/splash/` |

## Color, type and icon decisions

- Shared corporate blue: `#2463EB`. React main ink/header: `#061128`; Flutter base dark: `#111827`. These are actual platform values, not a claim that every dark token is already identical.
- Light main backgrounds use `#F8F9FB` and scoped editor/observation neutrals. White surfaces, soft blue washes, restrained borders/shadows. Dark theme uses each platform's existing explicit palette.
- Active favorites are blue, filled where supported; do not use the destructive/error color as a like color. The shared Flutter like widget uses `colorScheme.primary`. Legacy controls and custom overrides still need inspection before claiming universal compliance.
- Activo uses a filled green dot and text, not an ambiguous status icon.
- System sans-serif/native framework text; maintain approved hierarchy and weights. Do not invent a custom corporate font or import Admin's Geist into React/Flutter.
- Phosphor is the current semantic icon direction. React has `components/main/icons.ts` and direct Phosphor uses; legacy Lucide remains. Flutter uses `AppIcons`/`phosphor_icons` 3.0.1, with some later native Material references. Native library controls, logos and map symbols are intentional exceptions. Historical “zero Material references” counts are not current invariants.
- Observation count icon is MapPinLine; eyes remain password-visibility controls. React Continue section uses sparkles rather than the management stack icon.

## Images and surfaces

- Project covers fill their area with centered cover cropping, including logo-like images. Do not distort the image. Profile avatars/organization logos can use contain as designed; do not globally force all images to cover.
- Missing/broken images show honest neutral/fallback states, never unrelated mockup photography.
- Preserve uploaded originals and scientific media. Thumbnail decode sizing is a presentation concern, not permission to lower scientific upload quality.
- React surfaces commonly use 12–18 px radii; mobile editor controls use the existing 12 dp theme, immersive detail uses a rounded lower content surface. Read actual component styles before standardizing further.
- Mobile secondary pages omit primary header/bottom navigation. React retains its approved global shell, including on editor/profile routes; do not apply Flutter navigation rules indiscriminately to web.

## Responsive and spacing system

React central tokens in `styles/responsive.css`:

| Token | Value / purpose |
| --- | --- |
| `--layout-wide` | `120rem`, bounded principal/profile/new-project content |
| `--layout-editor` | `108rem`, aligned editor toolbar/tabs/workspace |
| `--layout-gutter` | `clamp(1rem, 2.4vw, 3rem)` |
| `--layout-gap` | `clamp(1rem, 1.8vw, 1.75rem)` |
| `--layout-feature-gap` | `clamp(1.5rem, 3vw, 3.5rem)` |
| Vertical tokens | page 18–28 px, section 18–24 px, panel 16–22 px, heading 12–18 px, page end 24–40 px, driven by bounded `dvh` |
| `--workspace-min-height` | 320 px useful map floor; short windows scroll instead of clipping |

Container budgets: Gestionar shell 68 rem, three-area management row 46 rem, two-column map workspace 56 rem. They describe content space, not specific monitor models. Profile/borrador grids use `auto-fit/minmax`; narrow content can stack independently of viewport width. Keep the documented safe map/rail scrolling and real measured remaining height.

Flutter outer gutters currently use `ScreenInsets.horizontalScale = .75`; 16/20/24 authored dp become 12/15/18 dp. This is a **spacing trial pending final approval**, not a license to scale internal controls, SafeArea or vertical spacing. The half-width trial was rejected. Participation CTA uses 12 dp text, 18 dp icon, 6 dp horizontal padding and 48 dp minimum tap height; natural wrapping remains for accessibility.

## Accessibility limits

- Preserve focus rings, semantic labels, native controls, keyboard access, touch areas, text scaling and reduced-motion behavior. Do not force enlarged text onto one line by clipping.
- Titles remain after removing React profile section icons; `aria-label` continues identifying each section.
- Validate small widths, long translations, dialogs and effective viewport under zoom. A screenshot without document overflow does not prove all children fit.
- Chromium visual checks and Flutter widget checks do not certify WCAG, screen-reader behavior, all device permissions or native iOS. Document those limits.

Detailed current evidence: responsive audit (local historical reference), [Flutter state](context/FLUTTER_STATE.md). Earlier mockups are illustrative; preserve their approved intent without fabricated data.
