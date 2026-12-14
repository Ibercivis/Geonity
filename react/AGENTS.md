# React instructions

Read [root instructions](../AGENTS.md) and [current React state](../docs/context/REACT_STATE.md). This is the web app, not `admin/` or a Flutter replacement.

Before any screen design, redesign or implementation, consult the [technology catalog](../docs/TECHNOLOGY_CATALOG.md) and existing components, applying the root instructions' ordered reuse/customization hierarchy and visual-identity, replacement-justification and measurement rules. Within that hierarchy, prioritize React, Tailwind CSS v4, existing shadcn/ui and Radix UI components, CVA and `cn()`, TanStack Query, React Hook Form and Zod, Recharts and Mapbox GL JS. For maps, prefer the engine's rendering, interaction and styling capabilities before custom mechanisms.

- Keep React Router, TanStack Query, the auth store, feature API adapters and the existing shadcn/Radix controls. Start from `src/router.tsx`, `src/api/`, `src/components/` and `src/styles/`.
- Main navigation: Inicio, Explorar, Gestionar, Organizaciones. The profile stays under the account menu. Keep legacy project/organization redirects and app-entry links.
- Reuse `main-pages.css`, `home.css` and shared tokens in `responsive.css`; scoped profile/editor styles supplement them. Check stylesheet order/specificity before adding overrides.
- Responsive changes must preserve approved colors, icons, functionality and content order. Test available **CSS viewport** width and height, not a monitor's physical resolution. Use composition/container budgets rather than a query per device.
- Reference matrix: 1366×768, 1440×900, 1920×1080, 2560×1440, 1024×768, 390×844, intermediate widths and real 125% browser zoom. Check nested overflow, dialogs, sticky panels and map rails, not just document width.
- Prefer the Phosphor semantic adapter in `src/components/main/icons.ts`. Legacy Lucide uses still exist; do not introduce a second migration or replace approved icons casually.
- Project cover images fill their slot using cover cropping, including logo-like covers. Organization/profile logos may use contain. Active favorites are blue.
- Profile section **titles stay; adjacent section icons were removed**. Keep section descriptions and accessible labels.
- Follow complete safe collection pagination via `allApiRows`; do not treat a partial page as a total. Respect account changes and same-resource/origin constraints.
- Keep personal counts/dates distinct from global project metrics. Unknown values are unavailable, not invented zeroes. Use stable IDs, not title/image matching.
- New Project currently opens the editor with the name; it does **not** persist a private name-only draft. Scientific map configuration is a separate local browser draft. Read [backend contracts](../docs/BACKEND_CONTRACTS.md) before touching either flow.

## Checks and local review

Use installed dependencies. From react: npm run build; npm run lint;
node --experimental-strip-types --test tests/*.test.mjs;
npx --no-install tsc -p dev-ui/tsconfig.json.

Lint retains four errors/one warning in EditOrgDialog/PublicMapPage. No blanket
suppression or production exclusion is permitted. Browser review uses
scripts/design-delivery-browser-qa.mjs (main/profile), scientific-audit-browser
and scientific-audit-edges (editor/reader), final-delivery-qa (capture/URL
lifecycle), and dev-environment-route-qa. Use a fresh QA_OUTPUT and a frozen
synthetic build, with no API proxy. Existing npm browser entries forward to these
current suites; historical real-image/cache/reference runners are not shipped.
See the [guide](../docs/DEVELOPMENT.md) and [current status](../docs/context/DESIGN_DELIVERY_2026_12_14.md).

Vite dev can use the configured real API; localhost is not data isolation. Never
print environment values or test real uploads. Preserve original media and server
permissions. Before handoff update the current state/handoff; no publication is
authorized merely by this file.
