# Effective semantics and contrast

Field-focus follow-up (2026-12-11): focused fields now use the existing blue boundary plus 1px inward reinforcement, without an external outline. This supersedes the external field rings described in historical measurements below; it does not change action/link/map focus. Actual invalid fields retain the error boundary. The catalog imports these production styles without a visual replica. Current coverage and before/after (local historical reference).

Phase 13 (2026-12-11): original field primitives share `src/styles/field-controls.css`, promoting phase-12 neutral boundaries and visible focus without changing root HSL tokens or adding a variant API. Input examples show real invalid/disabled states. Stable boundary/focus measurements and limits: report (local historical reference). Selected filter/type chips keep primary stroke/text and an info surface. Historical phase-8 measurements below keep their dated scope; phase-12 production coordinate errors have later ARIA associations.

## Current phase 8.1 - 2026-11-27

This supersedes the pending editor/Switch/coordinate items below. Actual rich text now follows foreground (dark contrast 1.721 before, 16.975 after); placeholder color remains muted-foreground. Off Switch now uses existing input token: track contrast 4.452-4.690 light and 5.937 dark. Checkbox retained. Actual Tab/Shift+Tab verification covers all six requested controls in both themes/contexts, preserving indicators; indicator vs outer surface passes sampled thresholds, vs stronger border remains separately documented. Coordinate examples import the original component with invalid-state/described error associations and unchanged precision. Catalog adds a development-only Coordenadas category. Full report (local historical reference). Lint remains 11 production errors + 3 pre-existing catalog Fast Refresh findings, 6 warnings; diagnostics have no findings under the TS-oriented configuration.

## Current phase 8 — 2026-11-27

Approved changes are now implemented in the original React components. This section supersedes the historical phase 7.2 findings/proposals below, which describe the earlier unmodified state. Final token table and role responsibilities: [DESIGN_SYSTEM](../../docs/DESIGN_SYSTEM.md#phase-8-approved-semantic-consolidation--2026-11-27). Detailed checks, files, captures and limitations: phase report (local historical reference).

index.css owns the shared HSL tokens, with Tailwind v4 mappings. Alert default stays neutral; info is blue, success green, warning amber and destructive red on soft semantic surfaces. Solid destructive Button/Badge use a separate red/white pair; text-only errors use destructive-text. Existing CVA/API/role defaults and validation behavior remain. The catalog explicitly uses role=status for nonurgent demonstrations. Scope-specific primary is preserved; the contradictory main-page destructive override is gone. Dialog/Sheet/DropdownMenu/Select portals resolve the root values.

Run node dev-ui/verify8.mjs with the catalog running. Computed sRGB values and alpha-composited ancestor backgrounds, raw threshold checks and all sampled states are in audit/design-system-2026-11-27/contrast.json. The Semántica category imports original Alert/Button/Badge/Input/Textarea/Select/CountrySelect/RichTextEditor and shows global/main-page contexts, local error associations, disabled controls and a real focus action. Icon examples use Phosphor; text identifies each state. No catalog color overrides simulate production changes.

New Alert text ratios light/dark: info 8.266/9.501, success 6.500/10.309, warning 7.044/10.944, destructive 6.788/8.195; these apply in both contexts. Default remains 17.740/16.975. Solid destructive rest text 6.975 in both themes; hover/active/focus also checked. Necessary field-boundary ratios exceed 3 against sampled inside/outside surfaces. StatusBadge still measures 6.199/5.646/6.987 in both themes, with exactly the old colors.

Focus styling is preserved. The normal control's focus color vs sampled outer surface is 5.173 light / 4.106 dark globally and 4.911 / 4.106 on main-page; vs the stronger field border it is only 1.103 / 1.446. This is recorded separately, not hidden as a universal focus compliance claim. Existing coordinate-error indicators keep their mechanism and use the error-boundary tone. Focus area, occlusion and every adjacent-color arrangement need a broader accessibility review. Disabled controls/decorative boundaries are recorded or exempt, not automatically failed. No gradient/group-opacity or scientific-view certification.

Existing coordinate inputs retain label/id associations but their production error state lacks aria-invalid and associated error copy. This pre-existing gap is pending separately; the catalog's synthetic accessible error example does not establish production form accessibility.

No dependencies, engines, production catalog entry, auth bootstrap, API connection, production route, Flutter/Admin changes or performance optimization were added. Use UI_OUTPUT and UI_SCREENSHOTS=0 for the older primitive/composition runners to avoid overwriting historical evidence or generating duplicate captures. The historical PDF predates these approved color changes.

## Historical phase 7.2 measurement

Measured 2026-11-26 on the isolated catalog, Chromium, 1440 and 390 CSS px, light/dark. Original components and production CSS/tokens were unchanged in that phase. Raw computed styles, alpha-composited backgrounds and ratios: react/audit/geonity-ui72-2026-11-26/contrast.json. Interactive/network checks: verification.json. These files are the before-reference; the current verify72.mjs exercises the updated components. This was a targeted contrast review, not WCAG certification.

## Where the colors actually come from

- src/index.css is the global light/dark HSL token source. Primary is corporate blue; secondary is neutral; accent is a blue surface. Destructive is pink: light 336 84% 50%, dark 336 84% 55%. White destructive-foreground is defined separately. No colors were corrected here.
- src/components/ui/button.tsx and badge.tsx map destructive variants to the global destructive token. src/components/profile/ProfileDialogs.tsx also uses destructive foreground and destructive actions. This is not a catalog-only pink.
- src/components/ui/alert.tsx defines success as primary text/border with accent background, so success is blue. It is a component variant, not a global success token. Its destructive variant is destructive text on the inherited surface, not a solid pink background. Default Alert uses background/foreground and is the available informational presentation.
- No global --success, --warning or --info tokens exist in index.css. The catalog labels undefined values instead of inventing a palette. A warning-like draft badge exists through dedicated main-page classes; it is not a shared warning token.
- Important existing scope: src/styles/main-pages.css defines .main-page with --primary: 221 83% 53% and --destructive: 0 72% 44%. The latter is red (computed rgb(193,31,31)), not the global pink. Dark main pages retain these scoped values. The catalog's project/search compositions now include this original context so borders/radii/ink/focus come from the real main-page variables; only the enclosing demo's height/overflow/padding are adapted. Standalone primitive/form examples remain outside that scope.
- StatusBadge is implemented in src/components/main/MainUI.tsx and styled by src/styles/main-pages.css: active #17651f on #e1f3df; draft #895300 on #fff0d1; ended #43516b on #ecf0f6. These are hardcoded component-class colors, unchanged between themes. The dot uses currentColor. Their light-colored backgrounds in dark mode are real existing behavior, not a catalog override.
- Input/Textarea/Select use transparent backgrounds and border-input; foreground comes from their actual inherited surface. Placeholders use muted-foreground. DropdownMenu uses popover/popover-foreground and focus accent; Sheet uses background and inherits text. Input/Select/Textarea focus rings use focus indicator; no production control focus overrides are added by this catalog. The catalog's navigation outline rule is scoped to navigation only.

## Measured contrast

Method: browser computed styles converted to sRGB via canvas; ancestor backgrounds composed with alpha, then WCAG relative luminance. Values below are rounded only for display; threshold comparisons must use raw JSON values. CSS gradients, group opacity, shadows, text anti-aliasing, disabled controls and all possible overlays/background contexts are not covered. Focus ratios measure focus indicator colors against the sampled adjacent surface and border, not focus area/occlusion or every WCAG 2.2 focus criterion.

| Element | Light text / background | Dark text / background | Interpretation |
| --- | ---: | ---: | --- |
| Input, Textarea, Select | 17.74 | 15.76 | Sampled enabled text exceeds 4.5:1 |
| Input/Textarea placeholder | 4.885 | 6.493 | Sampled placeholder exceeds 4.5:1 |
| Alert default | 17.74 | 16.975 | Sampled text exceeds 4.5:1 |
| Alert success | 4.454 | 3.447 | Below 4.5:1 for normal-sized text in this context |
| Alert destructive | 4.338 | 4.107 | Below 4.5:1 for normal-sized text in this context |
| DropdownMenu sampled item | 17.74 | 15.76 | Sampled text exceeds 4.5:1; all highlighted/disabled items not certified |
| Sheet sampled text | 17.74 | 16.975 | Sampled text exceeds 4.5:1 |
| StatusBadge active | 6.199 | 6.199 | Text/dot on badge background |
| StatusBadge draft | 5.646 | 5.646 | Text/dot on badge background |
| StatusBadge ended | 6.987 | 6.987 | Text/dot on badge background |

Additional existing .main-page context, measured separately: Alert success 4.454:1 light / 2.879:1 dark, destructive 5.723:1 light / 2.942:1 dark; default 17.740 / 16.975. Therefore the global pink measurements must not be presented as universal results for the red scoped variant. Production decisions need both contexts. These scoped Alert rows are reproduced in the same test by temporarily applying the existing main-page class, without altering any component or token.

Input/Select/Textarea borders measure approximately 1.238:1 light and 1.212:1 dark against the inner surface. This is a real low-contrast boundary; determining non-text compliance requires judging whether the boundary is necessary to identify the control and any other adjacent surface. It is not an automatic failure for every decorative border. Focus focus indicator: 5.173:1 against surface / 4.178:1 against border in light; 3.812:1 / 3.145:1 in dark for sampled inputs. Native control rings remain visible and exceed 3:1 in these contexts; area and keyboard coverage still need review.

Reference criteria: [W3C text contrast](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html) uses 4.5:1 for normal text and 3:1 for large text; [W3C non-text contrast](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html) applies 3:1 to necessary control/state information, with exceptions including inactive controls. Disabled examples are not classified as failures.

## Proposals — pending approval, not implemented

1. Review success/destructive Alert foreground/background pairings across actual application contexts before choosing any token/variant change.
2. Review whether field boundaries need stronger contrast while retaining approved identity and existing focus behavior.
3. Decide whether hardcoded StatusBadge colors should remain fixed in dark mode; current contrast passes the sampled text criterion, so this is a consistency/design question, not a demonstrated contrast defect.
4. Keep informational, warning and success meanings explicit. Do not introduce global tokens or recolor production based solely on the catalog.

## Coverage and deferred compositions

ProjectCard is imported directly, with its existing normal/compact prop. QueryClient/MemoryRouter are catalog-only providers. Its real hooks receive local synthetic topics/project responses through a strict Axios adapter; only GET /project/, GET /project/topics/ and POST /projects/:id/toggle-like/ are accepted. Like updates exercise the existing Query cache mutation. No network adapter is invoked; unknown operations fail closed. No auth bootstrap or real account is used.

ManageProjectRow is shown without edit privileges, preserving its existing view-only action. OrgRowCard, compact ActivityRow for observation activity, ProjectSearchBox, FilterChip, ResetFilters, MainState, MainSkeleton, SectionHeader and StatusBadge are originals. Images are a local synthetic SVG, not private media. Five project fixtures cover active/draft/ended, long title, no image and 0/1/1,000/100,000/12 observation counts. Counts are display fixtures, not stress datasets. Draft status is composed using StatusBadge; ProjectCard itself is not given an invented draft variant.

Full observation detail/capture editors, role-changing ProjectActionsMenu, raw scientific observation panels and chart/map engines remain deferred: their real permissions, media, form contracts or engine resources require separate explicit adapters/scenarios. ActivityRow is not presented as a replacement for the observation form. No production changes are needed for the included components.

The composed form uses Label/Input/Textarea/Select/Checkbox/Switch/Button originals and native FormData with local required-name validation. Error text/aria-invalid/descriptions are composition only; no new Input error variant is claimed. Readonly, disabled and optional states are explicit. Button/Badge natural size is restored by removing demonstration grid stretching; full width is a separate catalog-only wrapper. Grouped variants, sizes and Phosphor examples reuse original APIs.

Map/graph references now identify real files, rather than the previous generated mapas y gráficas.tsx path. The old 48-page PDF is retained as historical phase 7.1 evidence and is not silently replaced by this task.

## Declared foundation values (original index.css, HSL components)

Runtime-effective surface/text/focus indicator values are in contrast.json; this table records the actual global declarations without creating new tokens.

| Token | Light | Dark |
| --- | --- | --- |
| --primary | 221 83% 53% | 221 83% 58% |
| --primary-foreground | 0 0% 100% | 0 0% 100% |
| --secondary | 221 14% 95% | 221 28% 18% |
| --secondary-foreground | 221 39% 11% | 210 20% 98% |
| --accent | 221 83% 95% | 221 83% 20% |
| --accent-foreground | 221 83% 40% | 221 83% 70% |
| --destructive | 336 84% 50% | 336 84% 55% |
| --destructive-foreground | 0 0% 100% | 0 0% 100% |
| --background | 0 0% 100% | 221 39% 11% |
| --foreground | 221 39% 11% | 210 20% 98% |
| --card | 0 0% 100% | 221 35% 14% |
| --card-foreground | 221 39% 11% | 210 20% 98% |
| --popover | 0 0% 100% | 221 35% 14% |
| --popover-foreground | 221 39% 11% | 210 20% 98% |
| --muted | 221 14% 95% | 221 28% 18% |
| --muted-foreground | 221 9% 46% | 218 11% 65% |
| --border | 221 13% 91% | 221 28% 20% |
| --input | 221 13% 91% | 221 28% 20% |
| --ring | 221 83% 53% | 221 83% 58% |
