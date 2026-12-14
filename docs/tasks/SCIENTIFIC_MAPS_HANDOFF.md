# Scientific maps — deferred development tasks

Status: **approved product model; implementation deferred**. The authoritative behavior is in [PRODUCT](../PRODUCT.md#scientific-map-product-model--approved-2026-12-13). This file defines work packages, not implemented API/features. Reuse the [audited components, contracts and synthetic demo](../context/SCIENTIFIC_MAPS_AUDIT_2026_12_13.md); retain every existing editor/renderer/test. No new dependencies or redesign are assumed.

## MAP-BE-01 — backend configuration and authorized scientific transport

Priority: P1; status: blocked by backend contract/test environment. Current evidence:
the 2026-12-13 scientific audit and retained synthetic regression fixtures.

Owner: backend team in Ibercivis/citsci-api. Dependencies: agree a versioned contract with React/Flutter before implementation; current single-view proposal is not deployed.

Deliverables:

- Persist/read/update project visual configuration with stable representation IDs, enabled General, one valid default, source-qualified form/admin field IDs, unit/type/category metadata, bands/palettes/legend and allowed base styles. Define migration from the current local singleton rather than silently accepting incompatible versions.
- Enforce project and organization/team permissions on configuration and scalar delivery, field visibility changes, exports and caches. Expose only authorized configured values; preserve zero/null/absent. Existing public detail and privileged admin bulk do not authorize every participant to obtain all results.
- Specify safe numeric/category H3 aggregates independently of count aggregation, privacy thresholds/resolution, scalable preview/map sampling/pagination/viewport/tiles and result/cache invalidation. Do not fetch foreign exact points to simulate fuzzy science.
- Supply revision/concurrency and validated config import/export/stable-ID remapping, publication/readback and clear errors. Use the existing backend proposal as a starting point; route naming remains a backend decision, not a live endpoint invented here.

Acceptance: isolated test service, owner/admin/participant/nonmember/anonymous matrix; private/fuzzy/nonpublic/admin fields, zero/missing, withdrawn IDs, stale edits, cross-session readback, public embed and JSON roundtrip. Include administrative IDs 46/40 only through authorized synthetic equivalents; never mutate Life-Nitrazens to satisfy tests.

## MAP-WEB-01 — React multi-representation workspace integration

Priority: P1 after MAP-BE-01; status: pending, deliberately not implemented.

Owner: React team. Depends on MAP-BE-01 contract and permitted test service.

Reuse MapConfigurationEditor, mapConfiguration/mapDraftStorage, ProjectMap/mapHelpers, observation detail/legend/filter, native Mapbox layers/ref and current navigation. Evolve singleton to a versioned list; add/edit/remove enabled representations, source-qualified field choices and a valid default. Offer General according to approved policy; omit selector when only one representation is enabled. Change active data/paint within the same map, preserving camera, zoom and approved ownership/selection signaling. Reconcile incompatible filters/selection explicitly; preserve original values/translations.

Integrate confirmed save/readback, permission/revision errors, authorized public values/aggregates, public embed, config-aware JSON and truthful local/unpublished/saved states. Keep current local work recoverable and distinct from published project config. Do not declare success on mock responses or local storage.

Acceptance: existing 22 map/authorship/presentation units and synthetic audit groups remain relevant; add list/default/General transitions, same native map/camera, keyboard/accessibility, categories/BOOL/units/zero/missing, role changes, failed/conflicting saves, fresh browser/device and JSON roundtrip. Verify hosted cartography separately from neutral-background fixtures.

## MAP-MOBILE-01 — Flutter scientific reader and controls

Priority: P1 after MAP-BE-01; status: pending, deliberately not implemented.

Owner: Flutter team. Depends on agreed versioned MAP-BE-01 contract and MAP-WEB-01 interoperability fixtures; no desktop editor redesign is implied.

Reuse MapScreen/native Mapbox sources/layers, MapObservationData/selection, Material/Provider/Navigator, ProjectMapPreferences and detail-value components. Implement real config parsing, authorized scalar/aggregate transport, numeric/category/BOOL paint, unit/legend/filter and active representation/default/General policy. Keep base styles and H3 counts independent. Preserve offline/account ownership, original science/media and precise/fuzzy location boundaries; define offline behavior explicitly.

Acceptance: identical versioned config/IDs/interval/category/unit semantics as React, absent/zero/false handling, nonpublic results denied, same camera during switching, local-vs-server state, permission/config/result updates, accessibility/text scale and representative Android/iOS native tests. Existing widget/model captures do not certify native cartography. Normal queued uploads must stay disabled or isolated during diagnostics.

## Tooling and initial evidence

Life-Nitrazens reference: project 172 / form 160; anonymous participant schema
access returned 401, so participant field IDs, types, choices and units must be
obtained through an authorized schema/test environment. Administrative numeric
definitions 46 (NO3, mg/L in label) and 40 (conductivity, microSiemens/cm in label)
are a different source namespace; their labels are not machine-readable units.
Do not match by label or invent participant IDs, convert values, infer thresholds,
read private results or modify that real project. Reproduce with synthetic
equivalents; actual unit/type/visibility metadata, lab updates, cache invalidation
and cross-client readback are acceptance requirements, not existing map support.

Use the [audit reproduction instructions](../context/SCIENTIFIC_MAPS_AUDIT_2026_12_13.md#evidence-index-and-reproduction), installed dependencies and a fresh output directory. `react/scripts/scientific-audit-server.mjs` has no API proxy and rejects mutations; `/audit-info` distinguishes current General from hypothetical config/scalar readers. `SCIENTIFIC_AUDIT_BUILD` selects a separately prepared immutable synthetic build without overwriting dated evidence. Browser and edge runners close their ephemeral servers; the interactive review process must be explicitly tracked/stopped when no longer needed. Flutter `test/scientific_map_audit_test.dart` uses mock preferences/HTTP; optional capture flags load installed fonts.

No package assumes backend implementation has begun. Close the product cartographic review now; schedule these three tasks with the development team when backend support is available.
