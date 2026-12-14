# Backend contracts, compatibility and blockers

## Deferred scientific model and organization/avatar dependencies — 2026-12-13

The future scientific product model is now [approved in PRODUCT](PRODUCT.md#scientific-map-product-model--approved-2026-12-13), superseding the proposed single-view limit as a future requirement only. No scientific endpoint/persistence has been implemented. [MAP-BE-01](tasks/SCIENTIFIC_MAPS_HANDOFF.md#map-be-01--backend-configuration-and-authorized-scientific-transport) owns the pending versioned contracts; React/Flutter tasks reuse the current editor/renderer. Keep historical V1/local behavior and do not send unknown fields or simulate publication.

Public source was rechecked read-only for closure: Profile model/serializer still expose cover, not an independent avatar. Organization-project association is a direct relation; inspected models/routes have no request approval lifecycle. Product requires a durable, authorized association request to an external organization, approved/rejected by its responsible owner, without granting membership/admin or exposing pending links as confirmed. Define transitions, duplicate/cancel/retry behavior, listing/notifications and guards against direct-write bypass before client controls. This is separate from existing membership invitations; route/field names remain backend decisions, not invented live endpoints. No account data or real mutations were used to test these blockers. Read-only evidence (local historical reference).

## Scientific-map audit — 2026-12-13

Public backend main rechecked at 347f4df4d07bea39f5703d47e0d6eb6753fead46, not a deployed-revision certificate. Anonymous Life-Nitrazens project 172 read confirms form 160 and no map_config; participant schema returns 401. Public administrative definitions identify numeric public fields 46 (`no-mg-l`, NO₃ (mg/L)) and 40 (`conductividad-s-cm`, Conductividad (µS/cm)), plus five nonpublic fields. Units are in labels, not a unit property. No observation/admin results, accounts or private media requested. [Evidence, contracts and matrix](context/SCIENTIFIC_MAPS_AUDIT_2026_12_13.md).

Existing `GET /projects/{id}/observation-admin-values/` is creator/admin-only in inspected source and returns bulk definitions/results; current maps do not consume it. Public individual admin_values expose key/label/value only. Neither implies participant map-wide authorization/light-map scalars. Current light map returns IDs/locations; H3 count geometry only; project model/serializers have no science-config persistence. Existing one-view proposal remains unimplemented. Product multi-view/default/General policy needs a future schema decision, source-qualified form/admin references, typed unit metadata, whitelisted scalars/safe H3, revisions/privacy/cache/import-export and scale contracts; no new endpoint claimed live. Flutter also needs a science-config reader/renderer. Tests synthetic except named public reads, no real mutation/readback validation or backend change.

## Phase 14 — profile image boundary

Re-read pinned public `users/models.py:Profile` and `users/api/serializers.py:ProfileSerializer` at `347f4df4d07bea39f5703d47e0d6eb6753fead46`: only `cover` supports profile images, matching the Flutter/React adapters. Independent avatar editing is **blocked by backend**; no cover repurposing or simulated persistence. No real profile request/write or deployed-revision verification. Topics reuse public catalog metadata; basemap preferences remain device-only and do not publish React scientific configuration. Investigation and source links (local historical reference).

## Phase 13 - source boundaries, not deployment (2026-12-11)

Public HEAD was re-read at the same `347f4df4d07bea39f5703d47e0d6eb6753fead46`. `MyAdminProjectsView` restricts rows to creator OR administrator for the authenticated requester; React Explore reuses this fully paginated collection for Drafts/All. Broad `MyDraftProjectsView` and `ExploreDraftsView` return all drafts with authentication only and are not used. Their existing server confidentiality blocker remains; frontend filtering cannot repair them. Ordinary membership does not grant draft access. No real project/account data was requested.

Organization `is_global` defaults true; `countries` is ISO validated and required when false. This does not establish international institutional activity. Keep behavior with country-selection guidance; omit unchanged optional geography in PATCH to preserve historical values. `type` is a many-to-many lookup accepting multiple primary keys; reads can be nested. Public type metadata returned IDs 1–6: Gubernamental, ONG, Académica, Sector privado, Dirigido por la comunidad, Consorcio. The proposed 13-category taxonomy needs server-owned records/IDs, labels/translations and history policy; lookup expansion need not require a schema migration. No client aliases/new IDs were created. Inventory, correspondence and exact source links (local historical reference).

Project confirmation retains the single multilingual message/show flag. Independent next-step titles/actions/order remain unsupported; informational editor blocks were removed and proposals retained in BACKLOG. JSON/save/scientific contracts are unchanged. Synthetic browser mutations/downloads do not certify deployed persistence, permissions or validation.

## Phase 11.3 presentation boundary (2026-11-30)

No API endpoint, persistence or authorization change. Existing question schema has no unit metadata; administrative values expose key/label/value without type/unit metadata. The panel renders only returned answers/admin values and retains existing private-project gates. Public image question_id is preserved by the web adapter; absent image IDs are permitted in its presentation type rather than invented. Native Clipboard uses only the already exposed WKT precision. Synthetic role checks do not certify server authorization. Source audit (local historical reference).

## Client-only phases 7-9.2.1 boundary

No backend endpoint, permission, publication, persistence, scientific contract or dependency was changed by these phases. Home greeting consumes only already available profile/auth first_name and local account/browser flags; a generic greeting does not prove an API defect. Actual private-account name-field availability has not been inspected. No name is derived from email or activity. Local onboarding flags are not backend onboarding capabilities. All new UI checks use intercepted/synthetic account/API responses; they do not close the test-environment or server blockers below. Planned phase 9.2.2 adds no approved API scope.

As consolidated 2026-11-26. **There is no backend source in this checkout.** [api/README](../api/README.md) points to `Ibercivis/citsci-api`. Public source was inspected read-only at `347f4df4d07bea39f5703d47e0d6eb6753fead46` (commit dated 2026-11-11). That is a historical source reference, not proof of the revision deployed to any server. No backend changes/deployments were performed.

## Existing client contracts

- Project catalog, detail, personal administered/participating/liked collections, observation APIs and organization APIs are reused. Arrays and DRF `count/results/next` both occur; follow only validated same-origin/resource pagination, avoid cycles, deduplicate IDs, detect incomplete totals and session changes.
- Personal observations/counts/dates are never global totals. Missing metadata/creator flags are not permission grants or zero metrics.
- Some new aggregate endpoints are optional: `/home/continue/`, `/users/me/impact/`, `/users/me/pending-count/`, management/catalog adapters. Frontends retain older endpoint fallbacks; do not assume an endpoint exists because an adapter names it.
- Profile `/users/profile/`: nullable/string normalization is necessary. `created_projects` is an authoritative created-project relation, distinct from administered projects. Country can arrive in different display shapes; a blank country PATCH is rejected in the inspected serializer, so React omits an unset country. No avatar-image field is available in that contract.
- Keep question IDs/raw multilingual objects and server-owned fields. A localized display string is not a complete translation document. Published forms are client-protected even when empty; backend enforcement needs its own confirmation.

## Blockers, not completed capabilities

| Capability | Inspected restriction / needed contract | Client behavior now |
| --- | --- | --- |
| Name-only private draft | Creation requires name, description, cover and field form/questions. Need authenticated owner assignment and incomplete-draft create/update validation. | Flutter owner-scoped local document; React opens editor without claiming persistence. |
| Draft confidentiality/admin collaboration | Inspected draft listing/detail read permissions are insufficiently scoped. Restrict all reads/exports/media by creator/admin and accepted membership. | Client role filtering improves display only; no privacy guarantee or fake admin sharing. |
| Test observations + publish | No isolated test flag/lifecycle/atomic cleanup. Inspected legacy publish validation requires more than ten observations. | Flutter Test/Publish remain blocked and explained; React keeps confirmed existing save/publish/error behavior. No production records created/deleted to test this intent. |
| Published-schema protection | Client forbids structural editing after publication, even without observations. Inspected server protections are not equivalent to that desired policy. | Preserve guards; server must enforce same policy, including imports and stale clients. |
| Remote cover deletion / empty organization association | Existing PATCH does not reliably express these removals. Need explicit supported deletion/empty-list semantics. | Do not announce removal success unless server confirms; local replacement/removal remains distinct. |
| Organization contact-name privacy | No server-side role-based privacy for the inspected field. | Flutter control is disabled; this does not remediate pre-existing server exposure. |
| Raw editable translations/version conflicts | Need authorized raw metadata and revision/ETag semantics. | Avoid overwriting unknown translations; retain current permission/version checks. |
| Idempotent observation sync | Need stable operation IDs, deduplication, transactionality of observation and media, and confirmable retry status. | Local concurrency guards are not exactly-once delivery. |
| Scientific map publication | Need versioned persisted map config and safe public variable values/aggregates. | React config stays browser-local and explicitly unpublished. |

Draft/publication details and acceptance tests: React backend proposal (local historical reference), Flutter creation analysis (local historical reference). Source files are models/serializers/views in the external repository; do not recreate a backend copy inside `api/` from old history.

## Scientific map contract (proposal)

Reuse [MAP_BACKEND_CONTRACT](../react/docs/MAP_BACKEND_CONTRACT.md), not a competing schema. Proposed versioned `map_config`: initial general/science view, enabled/initial basemaps, at most one compatible public numeric/category variable, bands/categories/missing color. A dedicated authorized update route, strict validation and concurrency control remain proposals, not live endpoints.

The lightweight map response does not currently provide all scientific answers. A safe extension should expose only the configured public variable, preserving zero/missing distinctions and excluding admin/private answers. Never accept arbitrary question IDs as a privacy bypass. Diffuse location requires server-authorized aggregate values; count-only H3 is not enough to infer scientific results. The public embed is not fully wired to a published scientific configuration.

Current editor preview can fetch full observations before limiting rendered points to 1,000. Backend paging/sampling/viewport/tiles and safe aggregates are needed for scale.

## Testing and rollout requirements

- The user has requested a separate test backend; its URL, deployed revision, authorization, accounts and permitted mutations have not been supplied. Do not guess them or use production as that environment.
- Before integration, confirm owner/admin/outsider/anonymous access; private/fuzzy data; create/edit/delete/import/export/public-map/media routes; accepted versus pending invitations; stale revisions; repeated requests and partial media failure.
- Test lost response after acceptance and atomic publication/cleanup without losing real records. Sharing a URL must never create administrator permission.
- Cross-check actual deployed contracts again when authorized server access is provided. Historical source inspection and mocked browser tests are not proof of deployment or end-to-end server behavior.
- Statistics endpoint notes remain in [STATS_API_FRONTEND](STATS_API_FRONTEND.md); inspect the deployed response instead of treating that document as confirmation every proposed endpoint is live.
