# Product baseline

## Scientific map product model — approved 2026-12-13

Cartographic product review is closed. Preserve the existing editor, renderer, tests, General map and operating features. Full scientific-map implementation is deferred until backend support and development-team work are available. The [functional audit](context/SCIENTIFIC_MAPS_AUDIT_2026_12_13.md) describes the current implementation; it is not the future specification.

The approved future model is one cartographic space per project with one or more independently configured representations. The creator can enable/disable General, use participant answers and authorized scientific-team results, choose a valid default, and define colors, categories, numeric intervals, units and legends. If only one representation is enabled, omit the unnecessary selector. If several are enabled, switch representations within the same map while retaining camera/zoom. Basemaps and spatial aggregations are independent concepts. Preserve zero/missing distinctions, original scientific values, permissions and approved cartographic signaling.

This decision supersedes the earlier single-view proposal's future product limit; it does not add persistence, public scalar access or Flutter science support. The current React singleton remains local/unpublished. [Backend, React and Flutter work packages](tasks/SCIENTIFIC_MAPS_HANDOFF.md) define the deferred delivery work and reusable components. Do not start a redesign/multi-view implementation during repository preparation.

## Organization association requests — approved, awaiting contract

A project creator may request association with an organization they do not manage. Its owner/authorized responsible party approves or rejects the request. Pending/rejected requests must not appear as confirmed associations or grant organization/project membership or administration. The backend must own authorization and durable pending/approved/rejected state; current direct associations and membership invitations are not this workflow. Preserve current permitted associations until the request contract exists; do not simulate sending or approval. [Contract boundary](BACKEND_CONTRACTS.md) and backlog track this accepted requirement.

## Current checkpoint - phases 10-11.3.2, 2026-12-11

Approved by product: Explore and project geographic workspace through 11.3.2, including separated coral rings, the compact observation sheet/viewer, integrated fit-aware header and its final white light-theme surface. This approval supersedes older pending-visual entries for these designs; it does not certify real backend/device/cartography behavior. Selective local commits consolidate only this scope; excluded Admin/Flutter/phase-6/evidence/data remain local. See checkpoint report (local historical reference) for exact inventory, test boundaries, ring diagnostics, commit resolution and handoff.

Next: phase 11.4, cartographic tools/controls, to be specified jointly with product; not implemented. Future improvement: reduce the prominence of Delete observation; do not implement it in this checkpoint. Preserve current APIs/permissions/scientific values and use installed Mapbox/native controls and existing design components. Real tile/style/GPU, backend/permissions/accounts, physical-device, screen-reader, domain association/native opening and general authentication/alias continuity limitations remain pending.


## Phase 11.3.1 — implemented, pending visual approval (2026-11-30)

The 11.3 brief's approved header integration, metadata, navigation, original answers and administrative separation are retained. This refinement provides a compact title/ID, single responsive width, Project team data before a compact captioned gallery, and a near-black photo viewer with zoom/panning. No numeric type/unit or scientific interpretation is invented; current blue/coral/orange cartography stays approved and unchanged. Review captures (local historical reference).

## Phase 11.3 — implemented, pending visual approval (2026-11-30)

Observation consultation now uses a universal localized title/real ID, bounded normal/expanded desktop panel below navigation, compact question-associated photographs and dynamic scientific answers. Product explicitly retains the implemented blue observations, separated coral rings, orange selection and legend. No units, titles or scientific interpretations are inferred. Review evidence (local historical reference).

## Phase 11.1 - implemented, scoped verification, pending visual approval (2026-11-29)

Product confirms Home and Explore visually approved; prior Explore-pending entries are superseded for that scope. Detail now reuses permanent desktop compact Navbar (52px; mobile64px), original 288px sidebar with mounted inert hide/restore and dedicated nonoverlay restore toolbar, information scroll above fixed participation/download/Mine, and bottom Radix administration closed by default. More actions retains creator-only existing delete confirmation. No permissions, scientific map sources, map configuration, new observers or API queries changed. Existing useMapResize handles the final immediate layout change; continuous animation discarded after a limited local trace, without a speedup claim. Report, measurements, screenshots and checks (local historical reference). Old Explore source, mobile promotion, maps and excluded Admin/Flutter/phase-6/evidence remain intact. No dependencies, commits or push. Next: product review; full native/device/backend/scientific-layer validation remains separate.

## Phase 10.1 - implemented, scoped verification, pending visual approval (2026-11-29)

Explore retains its centered MainHero and unchanged ProjectCard, with bounded 840px search, wrapper focus, Home-style scoped gutters and four visible neutral-default filters. Theme search/multiple checkboxes reuse installed Radix Popover and original controls; OR across topic IDs, AND across dimensions over the already complete cached catalog, repeated SPA topic params only. No added API request/backend parameter. Geography intentionally preserves existing global-project inclusion for country selections; Recommended/defaults remain unchanged. Counter/sort share a result row; reset restores active and preserves unrelated URL params/hash. Home/Navbar/appearance/mobile promotion, public QR/maps, permissions and scientific values stay unchanged. Measurements, captures, checks and limitations (local historical reference). No dependencies, commits or push; Admin/Flutter/phase-6 excluded work preserved. Next: product visual review of Explore, no further design scope inferred.

Current checkpoint (2026-11-29): appearance implemented, mobile audit completed and download promotion visually approved; Home remains closed. Native opening (9.4.3) is deferred. Next: phase 10 Explore review with product, no implementation yet. Selective checkpoint and verification (local historical reference).

## Product visual approval - 2026-11-29

Product visual approval recorded on 2026-11-29 after USB review on the connected Android phone, including the iOS presentation preview, store-specific icons and adaptive spacing. This approves the promotional presentation; it does not certify native iOS execution, general physical-device behavior, backend integration or browser-to-Flutter opening. No further implementation, commit, push or deployment is authorized by this approval.


## Phase 9.4.2 - approved and implemented (2026-11-29)

Optional probable-phone direct Home promotion and dismissible Explore banner now reuse the historical app=1 landing and approved components. Explicit verified downloads and visible browser continuation only; 30-day browser-local choice. Shared details retain auth, anonymous QR/maps/auth/legal/editors remain uninterrupted. No native opening or new public-data contract. Evidence and boundaries (local historical reference).


## Current product-review boundary

Product visually approved React Home after phase 9.2.2 on 2026-11-27. Home design is closed; no further design interventions are planned except confirmed defects or future functional needs. Next: phase 9.3 Light/Dark/System appearance selector; mobile access remains phase 9.4. This checkpoint implements neither.

Phases 7 through 9.2.2 are implemented locally with dated, scoped evidence; see [React state](context/REACT_STATE.md). Home has its original personalized header, Explore action/cards and editorial sidebar, now within the approved subtle translucent outline. Phase 9.2.2 refines only Home gutters, decorative date/icon treatments and the coordinated compact navigation; report and recording (local historical reference). Final Home product visual acceptance is approved. The authoritative pending order is the [release-review roadmap](BACKLOG.md#current-release-review-roadmap---2026-11-27). Phase 9.3 browser appearance selection is implemented locally; mobile redirection/promotion remains unimplemented.

## Phase 9.2 - approved personal Home

Home now uses an account-scoped browser welcome or device-hour greeting with existing first_name data, no Home search mount, and original Button/Link to Explore. Welcome survives same-tab reload; first browser visit is not historical onboarding. Seven flat i18next locales; no new API/timer. Sidebar retains all data/states with editorial type, no surfaces/shadows/decorative icons, and an accessible Manage text link. Existing discovery/cards/navigation/colors remain. Local Continue stacking threshold is 17rem; header 28-32px and 48-64px upper space. Verified: TS/build, 27 unit tests, 50 browser checks, 32 responsive/real-zoom samples, no extra fixture requests; changed production TS lint clean. Large counters tested after localized wrapping fix. Bundle +7,356 bytes, no dependencies. No Flutter/Admin edits, commits or push. Details, captures and limits (local historical reference). Earlier phase-9.1 generic/search-header and panel-surface decisions below are superseded only by this explicit product approval. Normal review remains http://127.0.0.1:5197/.

As consolidated 2026-11-26. Scope: Geonity web, mobile and shared product behavior. Status terms: [DECISIONS](DECISIONS.md). Implementation/evidence: [React state](context/REACT_STATE.md), [Flutter state](context/FLUTTER_STATE.md).

## Approved and implemented foundations

- Citizen-science projects collect observations through project-defined forms, maps, organizations and participation settings. Do not hard-code a Spain-only product assumption; use each project's actual scope/country/platform/access rules.
- Real data and written requirements take precedence over illustrative photos, organizations, metrics and controls in mockups. No invented popularity, avatars, dates, roles, readiness or successful publication.
- React primary navigation: Inicio / Explorar / Gestionar / Organizaciones. Authenticated primary routes remain protected; public app-entry/map/legal/contribution routes have their own access rules.
- Flutter primary navigation: Inicio / Explorar / Mi espacio. Guest Home is supported; personal space/profile/creation require authentication. Participation and management are distinct; liked projects are not counted as participation.
- Project/organization covers and original identities are preserved. User-requested blue favorites apply to the shared implementations; inspect legacy surfaces before claiming complete visual unification.

## Flutter approved experience

- Home removes the old introductory hero. Start with Continuar participando when the user has actual participation; otherwise show discovery without a large empty block. Participation cards are prominent, discovery compact. Counts are explicitly personal. Continue has a soft brand wash; Editar proyecto does not.
- Later onboarding work adds a dismissible, account/guest-scoped getting-started guide for newcomers; this is distinct from restoring the removed generic hero.
- Explore keeps the main header, prominent search, polished filters, organizations access and “Te puede interesar”. Recommendations use real prior participation topics and prioritize unparticipated projects; new users receive general recommendations. No declared registration preferences are invented.
- Project detail is immersive: edge-to-edge cover, rounded lower surface, overlaid back/share/options, green filled dot for Activo, metrics, description/topics and organization or creator attribution. Map/participation is the main action; ended projects use consultative copy.
- Participation explanation is complete on first encounter, compact after scrolling/later encounters; current memory is per-project within the session. Re-entry resets presentation without deleting persistent data.
- Observation form preserves answers/media while adjusting location. Confirmed location stays fixed; manual/GPS accuracy states must be honest. Errors retain work and duplicate immediate sends are prevented.
- Organizations use real types, permissions, contacts and images. Do not invent roles or expose a contact name as private without server authorization.
- Four-page animated onboarding: citizen science, explore, observe, create. Installation-scoped completed/skipped state; existing installations are not forced through it. Interrupted first onboarding resumes. Deferred project links and the real Navigator survive the overlay.

## React approved experience

- Home: corporate wave/search, Continuar participando, discovery and management/impact side panels. Participation uses personal counts, clock plus relative time, without the “Última observación” label. Discovery topics appear once over the cover with overflow handling.
- Search/filter/catalog, management and organizations retain their approved layouts. Official wave background is shared across four primary screens. Admin opens a separate tab above recent activity in Gestionar.
- Profile is one page: identity/account/community at left, personal stats and managed/participated/liked projects, organizations and recent personal observations at right. Keep section titles/descriptions; remove only their adjacent icons. Missing metrics are unavailable. Avatar uses initials because the current profile contract lacks an avatar image.
- New Project is a wide two-column introduction/name/resume flow. Current CTA is “Continuar al editor”: a name alone is not persisted. The next-step illustration is informational.
- Editor retains six tabs: project information, observation fields, map, success message, organizations, settings. Published scientific structure stays protected even with no observations.
- Responsive work optimizes distribution, horizontal/vertical rhythm, container widths and overflow. It does not authorize redesigning colors, icons, navigation or functionality.

## Approved intent not yet delivered end to end

- Private server draft from a name alone; cross-device/admin draft access with real authorization.
- Isolated test observations and atomic publish/cleanup, with success/share shown only after server confirmation.
- Server-published scientific map configuration and safe scientific values for participants.
- Reliable account-owned offline queue and idempotent/atomic observation transport.

These are pending or backend-blocked, not enabled product capabilities. See [BACKLOG](BACKLOG.md) and [BACKEND_CONTRACTS](BACKEND_CONTRACTS.md).
