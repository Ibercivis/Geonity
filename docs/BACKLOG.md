# Backlog and open approvals

Current delivery note (2026-12-14): this is an independent review for remote design.
Main integration and parallel auth/federation/SDK work are pending coordination;
publication needs private technical clearance and final product authorization.
Current validation is in context/DESIGN_DELIVERY_2026_12_14.md.

## Final delivery work queue — 2026-12-13

Current authority: final report (local historical reference). This table
supersedes older diagnostic totals and validation statuses, not product decisions.
The scientific packages remain in [their single task specification](tasks/SCIENTIFIC_MAPS_HANDOFF.md).

| ID / owner / priority | Current state and reason | Dependencies / relevant components | Acceptance / existing evidence |
| --- | --- | --- | --- |
| DATA-01 / Flutter + backend / P0 | Pending structural work: durable queue/download ownership; legacy rows have no owner and must never be reassigned to the next login | OfflineService schema/migration, PendingObservationStore, SyncService, AuthService; agreed legacy recovery policy | Two accounts/logout/restart/partial upload/missing media/storage failure tests; originals retained, legacy rows quarantined recoverably; current mocked offline 7/7 only covers locks/session/media |
| DATA-02 / backend + both clients / P0 | Blocked by backend: atomic/idempotent observation and media transport | External observation/media models/views, operation IDs and retry status; client concurrency guards already exist | Lost response/partial media/retry creates one operation without data loss in isolated server; no real records for tests |
| AUTH-01 / backend / P0 | Blocked by backend verification: draft/detail/export/media privacy and immutable published schema | BACKEND_CONTRACTS, isolated owner/admin/member/outsider/anonymous roles | Direct-request role matrix and stale/import paths; frontend filtering alone cannot pass |
| FORM-01 / product + both clients/backend / P1 | Pending semantic agreement: untouched false vs unanswered BOOL and required FILE transport/validation | React fields/build-form-data, Flutter AddObservationScreen, authoritative question type support | Explicit false accepted where valid; unanswered/file-less required input blocked without losing media; final synthetic reproduction retains current gap |
| WEB-01 / React / P1 | Pending focused lifecycle work: four ESLint errors and one warning; raw organization refetch can replace edits and public-map requests lack robust identity/cancellation reset | EditOrgDialog raw translations/form session; PublicMapPage request/selection/H3 lifecycle | Delayed/refetched translations preserve unsaved edits; project/selection switch and late error/detail/zoom results cannot overwrite current data; zero new lint suppression; exact findings in final report |
| PROFILE-01 / backend + both clients / P1 | Backend-blocked independent avatar, cover-only contract verified | Profile model/serializer and ProfileDialogs/EditProfileScreen; authorized media storage | Separate confirmed avatar/cover readback/removal/permissions on fresh client; never repurpose cover |
| ORG-01 / backend + both clients / P1 | Approved, pending durable organization-association approval lifecycle | PRODUCT; project/organization relation and owner identity/notifications | Request to external org owner, approve/deny, requester cannot self-approve; pending is not association, no role grant; membership invitations remain separate |
| LINKS-01 / hosting + mobile / P1 | Pending production domain association/signing; one user-selected Android scenario is historical scoped evidence | Android manifest/MainActivity, iOS entitlements and server well-known files; no deployment here | Valid JSON/matching release certificate/team; actual release Android and iOS link after install/login; no force-approved verifier |
| NATIVE-01 / Flutter / P1 | Pending device/iOS/GPS/QR/media/offline/accessibility/native map verification | Physical representative devices, signing, authorized test backend; recorded profile build is not runtime proof | GPS permission/frozen point, camera/HEIC/files/audio, QR, background/resume, native map ownership/H3, text scale/assistive technology; Windows cannot certify iOS |
| DELIVERY-01 / repository reviewers / P1 | Pending product authorization and review of existing 15 commits, manual files and cached remote state | Exact inclusion/exclusion/commit manifests; no changes to Admin/API | Fresh authorized remote comparison, selected snapshot reproducible, secrets excluded, evidence policy clear, then explicit staging/commit/push scope |
| EVOLVE-01 / React/Flutter / P2 | Deferred maintenance: remaining Dart infos, bundle warnings, broad accessibility/localization/performance | Existing measured PERFORMANCE/TECHNOLOGY_CATALOG; no dependency upgrades in closure | Separate scoped measurement/regressions, preserving scientific values, approved UI and dependencies |
| ADMIN-00 / Admin team / out of scope | Existing changes preserved; no implementation or validation in this delivery | Separate admin application and external backend | Byte-identical to initial inventory; explicit future task/authorization before inclusion |

Implemented and verified in final closure: React invalid/empty manual coordinate
edits clear the prior selection and block submission; correcting restores precise
submission. CreateOrgDialog crop/cover/logo URLs have independent cleanup. These
supersede the stale-coordinate item below and its original no-fix presentation
boundary; required BOOL/FILE and server idempotency are still open.

## Cartography closed; repository handoff preparation — 2026-12-13

Product decision approved; full scientific maps deferred. Use the canonical [PRODUCT model](PRODUCT.md#scientific-map-product-model--approved-2026-12-13) and three actionable [backend/React/Flutter tasks](tasks/SCIENTIFIC_MAPS_HANDOFF.md), rather than duplicating the specification here. Existing local science tools/tests remain; the synthetic demonstration and reproduction are team tools. Scientific review is closed; next is curated GitHub delivery preparation, with no staging/commit/push yet.

Approved outstanding dependencies: independent profile photo with actual server persistence, and organization association requests with durable owner approval/rejection. The current selector cannot safely implement those without their contracts; membership invitations are not association approvals. Current direct-association permissions remain. Scoped closure fixes: missing-media-base project images, shared neutral rest/focus distinction across clients, taller map/settings workspace and truthful localized copy. Checks, remaining gates and preparation manifest (local historical reference).

## Scientific-map functional audit — 2026-12-13

Audited without production code/style changes: React one-view local science/conditional renderer; Flutter general/ownership/count-H3/basemap boundaries. 22 React units, 22 UI groups, 10 edge groups, 26 Flutter cases pass. [Capabilities, real admin IDs 46/40, captures, nine answers and contracts](context/SCIENTIFIC_MAPS_AUDIT_2026_12_13.md). Isolated review on 5273/audit-info; reader pages simulate missing config/values, not publication.

Pending product evaluation, not authorized implementation: independent representations/default/General policy and conditional selector. Backend-blocked: science-config publication, authorized form/admin scalar transport and safe scientific H3; existing privileged admin bulk does not authorize participant access. Frontend also pending: multi-view controls, actual Flutter science parser/paint/legend/filter, public embed and config-aware JSON. Existing Flutter copy suggesting desktop scientific configuration is displayed exceeds runtime capability; untouched during audit. Participant IDs/units for Life-Nitrazens remain unverified (401); never infer or change real records. Native/hosted/permission/integration gates remain.

## Development environment diagnostic audit — 2026-12-12

Implemented; verified: root Dart/VS Code exact recovery exclusions, ESLint frozen-audit exclusion, installed TypeScript workspace SDK and safe client lint cleanup. All historical files remain. Current Flutter 0 errors/3 warnings/147 infos; React lint 4 errors/2 warnings; app/catalog TypeScript/build and Android offline profile compile pass. 58 React units/14 route checks pass; Flutter 250 pass/5 flag-related upload-test failures, isolated offline 7/7. Detailed attribution and evidence (local historical reference).

Pending real maintenance: React organization editor reset/raw-language ownership, public-map request/selection lifecycle, independent crop URL cleanup; Flutter async-context guards and validated deprecated API migrations, three Quill experimental clipboard properties; safe test-mode treatment of mocked uploads. No suppression or code exclusion should replace these fixes. Environment scope is corrected; lint/full-suite CI is not fully green. Existing release/backend/domain gates remain. New build not installed; earlier all-changes installation remains valid and supersedes historical installation deferrals below.

## Flutter live screen review follow-up — 2026-12-12

Implemented; verified in scoped fixtures: real-ID Home topic overflow, separate Explore +N pill, header-bound My-space wash, existing organization member names/IDs in a native sheet, and correct description expansion. Profile build succeeds with sync disabled; installation remains deferred by the user. Checks, source scope and APK (local historical reference).

Shared links: the user authorized a local Android selection of the audit app and confirms WhatsApp now opens it. Final-version automatic opening remains pending domain hosting/signing: public Android/Apple association paths return HTTP 200 HTML. Correct native handlers/share URLs already exist; do not replace them with a fake scheme or claim server deployment. A concrete production JSON template and required signing/deployment steps are prepared (local historical reference). Next: update/review the new UI on the phone when installation resumes, coordinate the external domain change, then verify actual release/iOS scenarios.

## Phase 15 — measured results and delivery gates (2026-12-12)

- Implemented; verified synthetically: React native route lazy loading (Home/Explore/Manage loaded JS −25.21%) and Flutter Quill content-event serialization (50→0 redundant conversions for 50 cursor moves). No redesign, dependencies, contract/cache change, new animation, Admin/backend edit or real scientific write. Joint report (local historical reference).
- Pending performance: realistic network/CDN validation of 6→25 initial JS resources; large-schema CPU/Profiler attribution, representative image retention and narrower Flutter editor rebuild measurement. Existing lazy builders/snapshots/display decode remain. Rolldown minSize trial discarded because the entry graph did not change.
- Pending device/environment: Android ARM64 profile build succeeds offline with sync disabled, but zero connected devices. Native startup/build/raster/memory/maps/camera/GPS/QR/offline/accessibility and macOS/iOS verification remain.
- Delivery gates remain: scientific BOOL/FILE and stale committed-coordinate decisions, offline queue/account ownership, actual backend authorization/idempotency/publication/drafts/avatar/aggregates; earlier visual/native reviews. Preserve the existing detailed blockers below. Technical review is possible; release readiness or GitHub publication is not implied. Curate the dirty source/evidence selection only under a later explicit commit/share instruction.

## Phase 14 — remaining verification and final audit

- Blocked by backend: independent avatar contract; never use `cover` or promise local-only photography as persisted.
- Pending native review: real Mapbox ownership/selection/styles/camera, scale/attribution with rotation/large text/safe insets, media/profile persistence, cold offline tiles, assistive technology and iOS. No Android device was present.
- Pending optimization audit: measure native rebuild/raster/image/map work and React query/bundle/scientific-fetch costs before selecting existing framework mechanisms. No general optimization or animation redesign was performed.
- Report, checks, remaining screens and representative captures (local historical reference). Previous draft/publication/privacy/offline-ownership blockers remain.

## Phase 13 - review and delivery follow-up (2026-12-11)

- Pending visual approval: cross-screen refinement/report/gallery (local historical reference). Laptop budgets are preserved; no performance gain is claimed.
- Implemented, synthetically verified: Explore uses the existing creator/admin-scoped collection only for Drafts/All. Deployment-critical: broad draft endpoints still require server privacy enforcement and an isolated integration environment. Do not activate those endpoints or infer ordinary-member permissions.
- Pending server catalog/product agreement: proposed 13 organization categories. Current six IDs and multi-selection remain operational. Add actual records/IDs/labels and a history policy before separating academic subtypes/foundation/culture/health/network/Other. No duplicate aliases or migration.
- Pending evolution: independent post-submit sections/actions/order, richer notification center and public user-profile route remain unimplemented. Existing single message, invitation Bell and own profile remain.
- Pending secondary route review (local historical reference): organization detail/member controls, profile/account/auth/statistics/public-map/QR/empty/error states. Real devices/camera/GPS/scanner and assistive technology remain pending. These differ from source handoff; privacy/backend verification can block deployment.
- Existing organization technical debt: effect resets/translation loading and crop cleanup retain prior lint findings. An empty type selection may expose the inspected create serializer's optional-field/pop inconsistency; verify in an isolated environment, without inventing a required category.

## Phase 12 - capture follow-up (2026-12-11)

- Pending approval: localized capture presentation; report and synthetic before/after gallery (local historical reference). Real backend, physical camera/GPS/scanner and screen-reader review remain pending. No new persistence or server idempotency claim.
- Implemented, verified synthetically: rapid double-submit guard. Two queued validations previously produced two mocked posts before the disabled state rendered; one pending post plus an explicit retry after an error now passes. No submission contract change.
- Pending validation design: mandatory BOOL and FILE currently lack required rules in their renderers. Reproduced on the preserved baseline and final capture build. Do not add rules silently in a presentation pass; agree boolean meaning and file requirements first.
- Pending validation design: after committing valid coordinates, an invalid/empty manual edit can leave the prior committed point available for submission despite the visible field error. Reproduced before/after; decide synchronization/submission semantics without changing stored precision.
- Pending evolution: INT currently uses step=any; AUDIO capture is not available; image input accepts one file per question and has no explicit client byte/size validation. Preserve the existing contract until requirements/limits are defined.
- Pending localization/accessibility evolution: existing field-type metadata, choice/Other/scanner helper strings and the mobile Form fallback are partly hardcoded in Spanish/English; controlled-field focus forwarding and auxiliary Other inputs need a dedicated review. Existing dictionaries/schema labels remain unchanged in this phase.

## Phase 11.4.2 - implemented, awaiting visual approval (2026-12-11)

Project navigation rail/fullscreen/metric scale is implemented with scoped synthetic evidence. Next gate: product visual review; physical GPU, native Escape, screen-reader and physical browser/device checks remain. Hosted four-style/tile/glyph rendering is verified with synthetic science. No backend/publication or ownership-contract fix. Report and captures (local historical reference).

After approval: 11.4.3 compact lower-right layers selector with thumbnails for enabled basemaps and no extra Mapbox instances; proposed Claro/Oscuro/Topográfico/Satélite naming remains to confirm against actual styles. Then 11.4.4 General/count composition, conditional representation dropdown, minimized/recoverable legend and active-filter visibility. These have conceptual approval only and are not implemented. 11.4.5 persistence/coherence and 11.5 results are outside this phase.

## Current checkpoint - phases 10-11.3.2, 2026-12-11

Approved by product: Explore and project geographic workspace through 11.3.2, including separated coral rings, the compact observation sheet/viewer, integrated fit-aware header and its final white light-theme surface. This approval supersedes older pending-visual entries for these designs; it does not certify real backend/device/cartography behavior. Selective local commits consolidate only this scope; excluded Admin/Flutter/phase-6/evidence/data remain local. See checkpoint report (local historical reference) for exact inventory, test boundaries, ring diagnostics, commit resolution and handoff.

Next: phase 11.4, cartographic tools/controls, to be specified jointly with product; not implemented. Future improvement: reduce the prominence of Delete observation; do not implement it in this checkpoint. Preserve current APIs/permissions/scientific values and use installed Mapbox/native controls and existing design components. Real tile/style/GPU, backend/permissions/accounts, physical-device, screen-reader, domain association/native opening and general authentication/alias continuity limitations remain pending.


## Phase 11.3.2 - implemented, scoped verification, pending visual approval (2026-12-02)

Product approves the 11.3.1 content and requests an integrated observation header. The existing project shell now uses real CSS Grid rows/columns when the desktop header fits: one aside spans both rows, one 52px header aligns beside the original compact Navbar, and content starts at y=52 rather than y=165 in the comparable owner fixture. Approved panel widths and the content renderer remain unchanged. A local fit observer retains alternative A below the full Navbar when identity/control content does not fit; the original drawer and Telegram icon adapt to effective Navbar width. No portal, global selection state or map reinitialization. Phone Sheet remains; 768-1023px uses a compact below-menu header. Closing restores the original shell.

Build/TypeScript/scoped lint and 22 units pass; 42 seven-language layout cases, 50 panel regressions (36 size/theme/language), four real 125/200% zoom cases and explicit fit/resize/menu/focus checks pass. Zero adaptation API requests, one WebGL context, bundle +3,675 bytes; no speedup claim. All fixtures are synthetic. External Mapbox styles/tiles do not finish loading, so loaded-cartography verification and product visual approval remain pending. The prior unknown title of question 492 remains unresolved. Branch design/HEAD 74c20ba; no install/commit/push or excluded-app edits. Report, captures and evidence (local historical reference).


## Phase 11.3.1 review (2026-11-30)

Pending approval: final compact observation sheet, blue team-data surface, unified gallery and dark zoomable viewer. Product's listed 11.3 structural choices are approved; earlier general pending entries are superseded for that scope. Recorded verification (local historical reference). Physical-device/assistive-technology review and reliable administrative type/unit metadata remain separate; no backend capability or scientific threshold is added. The previously recorded creator-selected representative field remains pending and is not implemented.

## Phase 11.3 follow-up (2026-11-30)

- Pending approval: visual review of the implemented observation panel; synthetic Chromium verification is recorded in the phase report (local historical reference).
- Pending: an explicit creator-selected representative observation field, requiring a defined schema/contract; not implemented. Current universal title remains Observation plus real technical ID; do not infer a title from Name/code/species/first answer.
- Pending contract evidence: reliable per-question units, typed administrative values and historical schema-version mappings before richer numeric indicators. No scientific thresholds or automatic interpretation authorized.

Current checkpoint (2026-11-29): appearance implemented, mobile audit completed and download promotion visually approved; Home remains closed. Native opening (9.4.3) is deferred. Next: phase 10 Explore review with product, no implementation yet. Selective checkpoint and verification (local historical reference).

## Product visual approval - 2026-11-29

Product visual approval recorded on 2026-11-29 after USB review on the connected Android phone, including the iOS presentation preview, store-specific icons and adaptive spacing. This approves the promotional presentation; it does not certify native iOS execution, general physical-device behavior, backend integration or browser-to-Flutter opening. No further implementation, commit, push or deployment is authorized by this approval.


## Phase 9.4.2 status - 2026-11-29

Implemented and synthetically verified: optional direct phone Home promotion, Explore banner, shared app=1 presentation, verified centralized stores and 30-day browser choice. Product visual approval recorded on 2026-11-29 after USB phone review; broader physical-device validation remains pending. Report (local historical reference).

P1 before launch: preserve query/hash through legacy project/organization aliases; define safe general return through ordinary auth/401, anonymous optional login and registration/recovery detours. Only promotion-origin Home/app=1 continuation is corrected here; do not promise general restoration. Ordinary shared project detail retains authentication and is excluded from banners. Native opening remains pending phase 9.4.3 (association JSON, native filter/parser alignment, actual released signing/binaries and devices). No native/domain/backend implementation.


## Current release-review roadmap - 2026-11-27

This ordered product-review roadmap supersedes the historical next-task suggestions below; existing data/privacy/backend blockers remain unresolved. Roadmap entries do not authorize commits, deployment, real-data operations or implementation beyond the next detailed request.

| Order | Intervention | Status and boundary |
| --- | --- | --- |
| 1 | Phase 9.2.2 - final Home refinements | Approved, implemented and locally verified. Home gutters/date/icon treatments, bg-card/30 with static 6px blur, coordinated 200ms compact navigation; existing scroll logic preserved. Report and recording (local historical reference). |
| 2 | Definitive visual validation of Home | Approved by product after 9.2.2 on 2026-11-27; Home design closed except confirmed defects/future functional needs. |
| 3 | Selective local Git checkpoint | Approved explicitly and executed for phases 7-9.2.2; selection and verification (local historical reference). Admin/Flutter, phase-6 diagnostics and local audit evidence preserved outside commits. |
| 4 | Phase 9.3 - Light / Dark / System appearance selector | Approved and implemented locally; browser persistence, pre-render initialization, original menu radios and seven locales. Checks/limits (local historical reference). |
| 5 | Phase 9.4 - mobile access and Flutter promotion | 9.4.1 audit completed; 9.4.2 optional promotion approved and implemented, browser choice 30 days, verified stores; QR/maps preserved. 9.4.3 native opening deferred until domain/release/device conditions. |
| 6 | Phase 10 - Explore review | Pending; current search/filter/cards/data behavior preserved. |
| 7 | Remaining React and Flutter reviews | Pending scoped product requests; Admin remains outside current launch-review scope. |

Current implementation/evidence: [React state](context/REACT_STATE.md), [session entry](context/SESSION_HANDOFF.md).

As consolidated 2026-11-26. This is the cross-application backlog; old unchecked plans are not proof a feature is absent. See [contracts](BACKEND_CONTRACTS.md), [decisions](DECISIONS.md) and application state.

| Priority | Work | Status / next evidence needed |
| --- | --- | --- |
| P0 | Obtain the requested separate test backend | Pending external input: URL, revision, allowed operations and authorized account/role setup. Do not put credentials in these files. |
| P0 | Secure draft/detail/export/media reads | Blocked by backend authorization changes; client role filtering is insufficient. Recheck deployed behavior with owner/admin/outsider roles. |
| P0 | Owner-scoped Flutter offline queue/downloads and recoverable legacy records | Pending structural client work plus carefully designed migration. Never assign old records to the currently signed-in account or delete them as cleanup. |
| P0 | Atomic, idempotent observation/media creation | Blocked by backend; required for safe retries after a lost response or partial upload. |
| P1 | Name-only server drafts across React/Flutter | Blocked by backend create/update/privacy contract. React initial action remains non-persistent; Flutter local drafts remain explicit. |
| P1 | Isolated test observations, atomic publish and cleanup | Blocked by backend; no normal observations used as test fixtures in production. Success/share only after confirmed publication. |
| P1 | Server enforcement of immutable published scientific schema | Blocked by backend consistency; retain current client guards, including import paths and zero-observation projects. |
| P1 | Published scientific maps and safe variable/H3 values | Blocked by backend. Reuse the versioned map proposal, not a new incompatible schema. Public embed integration also pending. |
| P1 | Organization contact-name privacy, remote image removal, empty associations, authorized raw translations | Backend contracts/permission validation needed; do not enable unsupported removal or confidentiality promises. |
| P1 | Physical iPhone validation | Pending: build/signing, launch screen/Dynamic Island, links, Mapbox, GPS, camera/HEIC/galley/microphone and lifecycle. Windows/widget checks do not cover it. |
| P1 | Real integration on test backend | Pending environment: actual edit/save/reopen, observation uploads, role changes, cross-account privacy, offline storage failures, concurrent saves and server errors. |
| P2 | Map scale | Pending measured work: server viewport/tiles/paging/sampling; React preview currently downloads full data before limiting display. Flutter snapshots remain O(n). |
| P2 | Aggregate personal summaries, conditional cache, derived thumbnails | Backend-dependent improvements; preserve auth, account/language/revision cache boundaries and scientific originals. |
| P2 | Accessibility beyond current layout checks | Pending assistive-tech, keyboard/focus and broader platform audit. Current checks cover selected sizes/text scaling/reflow, not WCAG certification. |
| P2 | Remaining map/editor localization and legacy icon consistency | Pending scoped audit; some map labels remain Spanish and legacy icons exist. No wholesale redesign or translation overwrite. |
| P2 | React bundle size / existing lint debt | Measured build warnings; 11 production lint errors plus 3 development-catalog Fast Refresh errors, and 6 warnings remain outside latest work. Plan a separate task, not opportunistic cleanup. |
| P2 | Android older versions / 16 KB page-size runtime | Pending actual devices. Static library alignment and Android 15 runs are not runtime proof on every platform. |
| P2 | App Link / Universal Link association deployment | Pending confirmation of correct server association files, signing/team identifiers and deployed web entry route. Historical source/device tests alone do not prove browser auto-opening. |
| P3 | Dependency modernization | Pending measured/scoped Mapbox/Kotlin/Markdown compatibility review. No blanket upgrades or state-management replacement approved. |
| Approval | Flutter 0.75 outer-gutter trial | Implemented with phone evidence; final spacing acceptance not explicitly recorded. 0.5 trial is discarded. |
| Approval | Future declared registration interests | Product possibility, not implemented recommendation input. Do not infer user preferences that were never collected. |

## Completed in the latest React iterations

Implemented and verified on 26/11: one-page profile, account/profile editing normalization and confirmed-save handling; wide New Project start with honest persistence copy; removal of profile section icons while retaining titles; responsive shared gutter/width tokens, container-based management/map transitions, profile grids and overflow fixes. Evidence and caveats: [React state](context/REACT_STATE.md).

## Historical technology-audit next-task candidates

Phase-9.3 screen-specific follow-up (no redesign implemented): P2 Profile retains legible hardcoded light panels in dark appearance; P2 project creation/editor retains its approved light composition and mixed dark token controls, needing a scoped theme review, including action/link contrast. The unreadable editor prose was corrected now by inheriting container text. P2 general storage resilience: auth bootstrap still directly accesses local storage; the appearance store handles denied storage, but complete application startup with all storage denied is not certified. Map basemap/layers/scientific colors remain independent and need token-enabled visual validation. These do not authorize general palette or layout changes. Screen evidence (local historical reference).

The documentation-only [technology audit](TECHNOLOGY_CATALOG.md) adds pending scoped candidates, without authorizing implementation: reuse Dialog mechanics in the React lightbox (P1), reuse basemap selector focus/keyboard behavior (P1), inspect Flutter shared offline-region cleanup keys and cold offline coverage (P1), and measure map/filter/feature-state, Query lifecycle, long collections and editor rebuilds before replacements (P2). Shared rendering and card reachability need parity checks; no blanket dependency/state migration is justified. Existing P0 data/ownership/backend priorities remain unchanged.

When the test backend is supplied, first inspect its deployed contracts and role boundaries read-only, then agree a concrete mutation scope and test the blocked workflows there. Without that environment, prioritize an explicit design for offline ownership/recovery or a separately requested accessibility/native-platform task; do not silently activate backend-dependent features.
