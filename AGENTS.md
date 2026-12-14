# Geonity — instructions for coding sessions

## Start with only the context needed

1. Read this file and the nearest application `AGENTS.md`.
2. Read [session handoff](docs/context/SESSION_HANDOFF.md) for the working-tree snapshot and current blockers. Start with its current entry; load historical phase notes only on demand.
3. Load only the relevant application state and topic document; do not load all historical audits or this whole monorepo by default.

| Task | Read next |
| --- | --- |
| React | [react/AGENTS.md](react/AGENTS.md), [React state](docs/context/REACT_STATE.md) |
| Flutter | [flutter/AGENTS.md](flutter/AGENTS.md), [Flutter state](docs/context/FLUTTER_STATE.md) |
| Product/design | [PRODUCT](docs/PRODUCT.md), [DESIGN_SYSTEM](docs/DESIGN_SYSTEM.md) |
| Data/API/privacy | [BACKEND_CONTRACTS](docs/BACKEND_CONTRACTS.md) |
| Architecture/performance | [ARCHITECTURE](docs/ARCHITECTURE.md), [PERFORMANCE](docs/PERFORMANCE.md) |
| Pending work | [BACKLOG](docs/BACKLOG.md), [DECISIONS](docs/DECISIONS.md) |

## Design based on technological capabilities

Before designing, redesigning or implementing any Geonity screen, consult the [technology catalog](docs/TECHNOLOGY_CATALOG.md) and existing components. Recheck relevant installed versions and actual usage before acting.

Prioritize, in this order:

1. Reusable components already developed in Geonity.
2. Native framework components.
3. Components and capabilities of installed libraries.
4. Customization through tokens, themes, properties and styles.
5. Custom development only when the preceding alternatives do not satisfy product needs.

For React, make particular use of Tailwind CSS, the existing shadcn/ui components and Radix UI. For Flutter, make particular use of Material 3, native widgets and the theme system. For cartography, prioritize Mapbox engine capabilities over custom rendering mechanisms.

Do not replace correctly functioning components without technical justification. Verify any claimed performance improvement through measurements. Preserve Geonity's visual identity regardless of the technical mechanism used.

Reuse, maintainability and accessibility benefits are distinct from demonstrated performance improvements. Measure performance when relevant; do not report the former as evidence of the latter. Application instructions identify the existing technologies to prioritize within this shared hierarchy.

## Permanent development rules

- Audit the existing implementation before editing. Reuse existing components and native framework controls before creating anything new.
- Preserve approved designs, navigation, identity, scientific data, permissions and behavior. Do not expand functionality outside the requested scope.
- Centralize tokens, styles and variants. Future interface messages, actions and states must use Geonity's shared semantic tokens and variants; hardcoded functional colors require a specific justification. Do not create a second design system or duplicate feature components. Avoid unnecessary dependencies and framework/state-management migrations.
- Make small, reversible, reviewable changes. Run checks appropriate to the actual change; do not claim verification that was not performed.
- Measure performance before optimizing. Distinguish CPU preparation, first-load latency, native rendering, memory and network measurements.
- Preserve React/Flutter contract compatibility. Keep persistent IDs, raw translations, original scientific values and media; do not infer missing data or overwrite untranslated documents with localized display strings.
- The backend source is **not in this checkout**; `api/` is a pointer. Never invent endpoints, persistence, authorization, publication, idempotency or test-data isolation. Proposals are not implemented capabilities.
- Preserve all pre-existing modified/untracked files. A dirty tree is expected; never reset, clean, discard, commit, push or deploy without task authorization. User authorization already given in the session need not be requested again.
- Never include credentials, tokens, raw auth/scientific payloads, private images, device identifiers or personal account data in reports. Configuration names and public contracts are enough.
- Prefer isolated fixtures/read-only checks. Launching the normal Flutter app may trigger queued uploads; use the documented diagnostic flag or isolated target for a review that must not write scientific data.
- Communicate with this user in Spanish. Be direct, continue authorized work, and avoid repeated permission questions. Explain a real blocking requirement when one exists. Written requirements take precedence over illustrative mockup details.
- Repository documentation/scripts use English by convention; UI copy follows each application's localization system. Existing Spanish historical reports are preserved.

## Context and evidence discipline

- Use the status vocabulary in [DECISIONS](docs/DECISIONS.md): approved, implemented, verified, pending, blocked by backend, discarded, pending approval.
- Code is evidence of implementation; a test artifact is evidence only for its recorded date, build, platform and scenario. Mock API success is not server integration or deployment.
- Current state documents supersede conflicting older iteration notes; retain history and record why it was superseded.
- Before renewing context or ending a long session, update the affected state/backlog/contracts and `docs/context/SESSION_HANDOFF.md`, including checks and unfinished work. Do not invent context-usage percentages.
- If earlier conversation or attachments are unavailable, state that limitation rather than reconstructing decisions from memory. Link detailed reports instead of copying them into every new session.
