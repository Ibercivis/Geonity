# Scientific maps — final functional audit, 2026-12-13

Later product closure: the future multi-representation model is now approved in PRODUCT and implementation is deferred to backend/React/Flutter team tasks. Closure (local historical reference) corrects the misleading Flutter/local-status copy and records separately authorized image/neutral-outline/map-height fixes. This dated audit and its evidence remain intact; its “pending product evaluation” and uncorrected-copy observations describe the earlier audit boundary, not the current handoff.

Status: **audited; existing capabilities verified within the explicit synthetic/public-read scopes below; scientific publication and cross-platform delivery remain blocked/pending**. Date: Europe/Madrid. Audit only: no production client code, backend, Admin, real scientific values, dependencies, commits or push changed.

React has a functioning **browser-local editor for zero or one scientific representation**, in addition to General. Its native renderer can display that representation when suitable configuration and values are supplied. The actual project API has no published visual configuration or scientific values in its lightweight map contract. Flutter currently has **zero configurable scientific representations**: general points/clusters/H3 and local basemap preferences are separate capabilities. The proposed multiple-representation product model has not been implemented.

## Context and evidence boundary

Read root/application instructions, current SESSION_HANDOFF, REACT_STATE, FLUTTER_STATE, PRODUCT, ARCHITECTURE, DECISIONS, BACKEND_CONTRACTS, the existing map backend proposal and relevant source/tests. The 11.4.1 inventory is not available as a repository report: 11.4.2 recovery note (local historical reference) explicitly says it was delivered in the preceding conversation. That earlier conversation is unavailable here. This audit does not reconstruct its missing text; current source/contracts and later decisions govern. Planned 11.4.3/11.4.4 selectors/basemaps and later scientific persistence are not treated as delivered.

Three evidence levels are kept separate:

1. **Current implementation:** source, installed package APIs, actual client controls and payload construction.
2. **Synthetic execution:** immutable production React build, actual Mapbox GL point/H3 layers on a neutral synthetic background, intercepted/synthetic HTTP, isolated Flutter models/preferences/widgets. Supplying a hypothetical `map_config`/whitelisted `values` proves a conditional client reader, not server integration.
3. **Public read-only verification:** current public backend main is still `347f4df4d07bea39f5703d47e0d6eb6753fead46`; project 172 metadata and administrative field definitions were read anonymously. No observation values, accounts, private media or privileged administrative bulk results were requested. Public source HEAD is not proof of deployed revision.

The initial Git boundary is `design` / `3e350559904dfc4e11aecd70e1ef368e4d4f6b24`, staging empty, 7,042 fingerprinted nonignored paths including the new inventory script. Preserve the intentionally dirty workspace and all earlier audits. Boundary (local historical reference), summary (local historical reference), preservation (local historical reference).

Preservation closure passes: **7,036 original hashes unchanged / six allowed current-document updates**, zero missing/unexpected/configuration changes, **362 existing client production-source files**, **443 recovery files** and **91 Admin/API-pointer files** unchanged. HEAD/branch/staging unchanged; 106 tracked dirty files and 6,292 untracked paths at closure. New audit scripts/tests/evidence are additive. No earlier source, output or audit was deleted.

## Capability matrix

In this table, “local” means account/project/origin-scoped browser storage in React, or device preferences in Flutter. “Conditional” means tested with a server-contract fixture that is **not deployed scientific publication**. E1–E8 are linked below.

| Functionality | React | Flutter | Available configuration | Actual visualization | Persistence | Backend dependency | Evidence | Limitation |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| General map | Implemented | Implemented | Existing location/privacy policies | Points, clusters, selection and ownership | Server observations; transient display | Existing point/mine/detail endpoints | E1, E3, E4 | This is not a scientific variable representation |
| Numeric participant variable | Local editor + conditional reader | No scientific renderer | NUM/INT/FLOAT client types; one field | Native point colors in preview/fixture | React local only | Published config + safe scalar delivery absent | E1, E2 | Actual reference participant schema requires auth; not end-to-end certified |
| Categorical participant variable | Local editor + conditional reader | No scientific renderer | CHOICE stable values, labels/colors; up to 50 categories | Matching category colors; unknown/missing gray | React local only | Same publication/data contract | E1, E2 | Multi-choice/text/media are excluded |
| Boolean participant variable | Local editor, as category | No scientific renderer | BOOL → string keys `true`/`false`, Sí/No | True/false colors; null missing | React local only | Confirm observation validation/type support | E1, E2 | Renderer fixture support does not certify server BOOL creation/validation |
| Numeric classification | Implemented locally | No | Automatic equal-width suggestions; manual 1–12 half-open intervals | Lower inclusive / upper exclusive, last open | Local | Server validation needed for publication | E1, E2 | No quantile/Jenks/health semantics; cuts are visual suggestions |
| Palettes/custom colors | Implemented locally | General style only | Four palettes; per-band/category and missing color | Actual native point paint | Local | Versioned visual config absent | E1, E2 | Colors do not imply scientific interpretation |
| Legend/title/unit | Implemented locally | No scientific legend | Editable title, labels, optional unit text | Reactive legend, hide/recover, ownership key | Local editor configuration; visibility transient | Typed units/config need contract | E1, E2 | No unit conversion or inferred unit metadata |
| Cartographic filters | Implemented | Own/all filter implemented | React legend bucket/missing and own/all; Flutter own/all | Loaded subsets + displayed counts | Session display state | Authorization/filtering remains server-owned | E1, E2, E3 | Client filters are not access control, complete pagination, viewport queries or semantic aggregation |
| H3 | Count mode implemented | Count mode implemented | Existing fuzzy policy / zoom resolution | Aggregate polygons/counts | Existing server contract | Scientific aggregate contract absent | E1, E3, E5 | No numeric/category/boolean scientific H3; never download foreign exact points to simulate it |
| Scientific result from team | Not selectable in map editor | Detail display only | No map-variable source for admin fields | Authorized individual public values can display in detail | Admin values exist on server | Origin/type/visibility + map delivery needed | E2, E4, E5 | A visible result does not authorize or supply every value for a map |
| Multiple scientific representations | Not implemented | Not implemented | Singleton `science`, no representation list | General + at most one science button | No server publication | Future config schema plus both client implementations | E1, E2 | Choosing a second variable replaces the first |
| Default representation | Local only | General only | `initialView: general/science` | Conditional reader uses initial state | Browser-local only | Persisted version/revision/default needed | E1, E2 | Not a published project default |
| Hide General / hide selector with one view | Not implemented | No scientific selector | No `generalEnabled` or equivalent current option | React always renders General and its view bar | None | Future product/config policy | E1 | Existing two-button view bar is not the proposed representation dropdown |
| Basemaps | Four visual IDs | Three local preference IDs | React light/dark/terrain/satellite; Flutter light/streets/satellite, editor exposes street/satellite | Native style changes, independently of scientific data | React editor initial defaults local; runtime choice transient; Flutter device-local | Hosted style/token availability | E1, E3 | Not scientific representations or H3 modes; no verified terrain/elevation science |
| Scientific public embed | Not wired | Not applicable | Existing public map settings/endpoint | General public points/H3, no science selector | No scientific config | Public-safe config/scalar/aggregate delivery | E1, E2, E5 | Main conditional project reader must not be mistaken for public embed integration |
| Scientific JSON transfer | Not implemented | No science authoring/reader | React structural import/export; Flutter local document may retain unknown metadata | Does not restore a published science view | React visual draft is separate; Flutter raw retention is not consumption | Versioned import/export + stable reference migration | E2, E3 | Import ignores `map_config`; server export does not contain browser-local draft |

## Actual reference fields and their origins

Anonymous `GET /api/project/172/` confirms Life-Nitrazens, field form **160**, `fuzzy=false`, `private_data=false`, and **no `map_config` property**. `GET /api/field_forms/160/?raw=true` returns **401**. Therefore the exact participant question IDs, names, categories and units for turbidity/color/typology are **not verified** here. No names or IDs are reconstructed from historic example text or label similarity.

Anonymous `GET /api/projects/172/observation-fields/` returns these **administrative definitions**, not observation results:

| Real field ID | Stable key | Returned label | Returned type | Public values | Unit property |
| --- | --- | --- | --- | --- | --- |
| 46 | `no-mg-l` | NO₃ (mg/L) | number | true | Absent |
| 40 | `conductividad-s-cm` | Conductividad (µS/cm) | number | true | Absent |
| 42 | `muestra-validacion` | Muestra (Validación) | bool | false | Absent |
| 43 | `dato-validacion` | Dato (Validación) | bool | false | Absent |
| 53 | `replica-cada-10` | Réplica cada 10 | number | false | Absent |
| 44 | `estado` | Estado | choice | false | Absent |
| 45 | `observaciones` | Observaciones | text | false | Absent |

The labels explicitly contain mg/L and µS/cm, but there is no separate machine-readable unit. These **administrative IDs are not participant question IDs**. No result value was read. The field-definition listing being readable does not mean private field values are public. Public metadata (local historical reference), schema access boundary (local historical reference), definitions (local historical reference).

The inspected server has distinct `Question` and `ProjectObservationField`/`ObservationFieldValue` models. Administrative definitions have stable ID, project, key, label, type, choices, order/help and `public`; public defaults false. The public-detail/list serializer exposes selected public admin values as **key/label/value**, without their definition ID/type/unit. The privileged bulk endpoint **already exists**: `GET /api/projects/{id}/observation-admin-values/`, restricted to creator/administrator in public source; it supplies definitions and values keyed by observation. Neither current map client consumes it. It was **not requested** during this audit. It is not a public-map transport and must not be indiscriminately reused for participants.

Public source references, verified read-only at the pinned revision: [administrative model](https://github.com/Ibercivis/citsci-api/blob/347f4df4d07bea39f5703d47e0d6eb6753fead46/markers/models.py#L66), [public admin-value serializer](https://github.com/Ibercivis/citsci-api/blob/347f4df4d07bea39f5703d47e0d6eb6753fead46/markers/api/serializers.py#L242), [bulk permission and payload](https://github.com/Ibercivis/citsci-api/blob/347f4df4d07bea39f5703d47e0d6eb6753fead46/markers/api/views.py#L624). Recorded source symbols/excerpts (local historical reference).

## Editor and persistence audit

React's Map tab uses the real editor fields and their persistent IDs where available, filters compatible public fields and maps BOOL to categories. The new-project flow deliberately disables map saving/configuration until there is an existing project/IDs. Only creator/admin can edit. Numeric previews can request the complete observation list before slicing to 1,000 rendered rows; the limit is **not** a transport/sample/pagination guarantee. Its “Observaciones reales” option means the existing observation API path; in this audit that path returns synthetic fixtures, not real data. The separate built-in demo generates 48 points and explicitly labels them simulated.

Controls work for one variable: enable/remove science, choose/replace variable, select palette, customize band/category/missing colors, change intervals/labels/title/unit, choose initial General/science and enabled/initial basemaps, preview/select/filter. There is no add/edit/delete list of independent representations. “Vista participante” hides editor controls around the same local preview; it is not publication or a new access grant. General cannot be disabled.

`saveMapDraft` writes `geonity:map-draft:v1:{userId}:{projectId}` to localStorage, with no scientific records. Reload in the same context recovers it; another browser context/account/project does not. It is local to the origin too: localhost ports and production domains do not share it. The main project/detail consumes only `project.map_config`, never that draft. General project Save/Publish payloads do not include the local map configuration. Structural JSON export calls the existing server endpoint; import reads form/project structure and does not restore `map_config`. The synthetic export/import tests confirm these client boundaries, not remote write success.

Public backend model/serializer inspection shows no persisted `map_config` or supported visual update endpoint. The lightweight `ObservationMapView` selects only IDs/geopositions; its serializer has no participant/admin values. H3 supplies centroids/polygons/counts only. Thus existing scientific rendering hooks cannot make a server-published scientific map appear merely by setting a local draft. Normal `fuzzy`, `public_map`, `private_data` flags are separate existing project settings, not this missing scientific configuration. No real Save/Publish/import mutation was performed.

Flutter's Project model does not read React's `map_config`. The general map native encoding contains IDs, coordinates and ownership, not scientific values/colors; keeping raw answers/results in the observation object for a detail does not color the map. The editor document can preserve unknown raw metadata locally, but its service writes only existing editable fields. This is **data retention, not science compatibility**. Flutter's map-settings page exposes only a local street/satellite preference; consultation supports light/streets/satellite. Preferences are per device/project, not an account-scoped scientific configuration.

One product-text discrepancy is retained as a finding: Flutter's existing settings message suggests advanced desktop configuration is preserved by the app. Raw document retention and general-map preferences exist, but the normal map has no scientific-config reader or scientific representation. Do not promise mobile scientific visualization from that text. Audit restrictions prohibit changing it here.

## Functional fixtures and results

One synthetic form has two numeric questions, CHOICE, BOOL, a client-private numeric question and public administrative result fixtures. Eight observations include 0, negative numbers, null, absent answer, unknown category, true/false, missing lab results, three owned and five other observations. IDs 990xxx and `u.a.` are artificial; interval cuts 10/20/30 are visual test boundaries, **not scientific or health thresholds**. Lab/public and private metadata never come from a real observation.

| Check | Result | What it establishes |
| --- | --- | --- |
| Immutable React production build | Pass | Installed TypeScript/Vite, synthetic Mapbox token and API/media addresses; no production CSS/client edit |
| Existing map/authorship/observation units | 22/22 | Numeric parsing/half-open intervals/zero-missing, categories, ownership and presentation |
| Actual React UI/native point renderer | 22 groups pass | Two numeric choices/category/BOOL, public/admin exclusion, colors, editable bands, unit/legend, local reload, singleton replacement, fresh-context isolation, General/science transitions, own/all 3/8 and camera retention, selected public team result |
| Conditional publication fixtures | Included above | One numeric/category/BOOL reader when a **hypothetical** configuration and whitelisted scalars are supplied; actual current-contract project stays General |
| Defensive client gates / JSON | 10 groups pass | Private-project nonmember gate, project private_data, client-private/retired question, admin-field mismatch, fuzzy fallback, absent scalar disables science, structural export/local omission, import ignores map config, server rejects PATCH |
| Flutter models/editor/preferences | 26/26 | Existing map-data/project-editor regressions plus five new focused cases; zero/null/boolean/admin values preserved, encoded map has no science, H3 drops unrelated values, local base preference, actual settings controls |
| New Flutter test analysis | Zero diagnostics | Native analyzer, new file in test scope, no ignore/suppression |
| Real service reads | Public metadata/definitions pass; participant schema 401 | Actual reference IDs/visibility and missing `map_config`; no observation results or write contracts certified |
| Native Flutter map screenshot/runtime | Pending | Windows widget capture shows the actual settings screen, not Android/iOS Mapbox rendering. No normal app, device installation or synchronization launched |

The visible map counters match the selected loaded subset: eight total, three owned; numeric missing includes null/absent without treating zero as missing; category missing also includes unknown values; BOOL null is not false. Cluster counts are numbers of records, **not averages or multicolor science summaries**. H3 science remains disabled; no foreign exact-point fallback was used.

General/science toggling and base switching preserve native map/camera in the exercised loaded scenario. The editor also changes its React key on initial-view/base/source changes. The final settled probe after changing an initial default records native-map reuse and the same sampled camera; a previous diagnostic row's tentative name anticipated a reset, but its values did not show one. No claim is made for a future multi-representation selector or every later refit/asynchronous update; that needs explicit implementation and camera-lifecycle regressions.

Source review remains separate from server permission testing. Synthetic private-field flags are defensive client fixtures; the current Question serializer has no per-question unit/public metadata. No authenticated owner/admin/outsider server test environment was supplied. The existing public-source scientific-creation validation limitations (including BOOL/type consistency) are not closed by renderer fixtures.

Retained diagnostic limitations: initial empty glyph bytes caused the synthetic font decoder error; the valid synthetic protobuf and settled captures replace that attempt. Synthetic glyphs do not establish hosted labels/count glyph rendering. An overly broad test route initially returned project metadata for invitations, and the JSON diagnostic initially expected an alert dialog rather than the real dialog/Confirm action; corrected exact-path/current-UI runs pass. The first Flutter capture waited on file IO in the fake clock; retry uses runAsync and real installed Roboto/Material/Phosphor fonts. Automatic review initially refused termination of that test because ownership of the child process had not been freshly verified; after verifying its full process chain, only that owned attempt was stopped. Prior logs/captures remain. No production fix was made for these harness failures.

## Demonstration and captures

Open **[isolated synthetic review](http://127.0.0.1:5273/audit-info)**. The landing page distinguishes current-contract General from conditional future-contract scientific readers. This is a separate origin from the normal web app at 5200. Automatic synthetic auth, fixed fixtures, no API proxy, HTTP mutations 403, document CSP/external fetch blocking. No real credentials/project/data are needed. Basemap is a neutral synthetic background, not hosted cartography. The original source server is preserved.

Personal review sequence: open the editor link, select Map, enable results, select either numeric field/typology/confirmation, customize colors/legend/unit and save **map draft**. Reload to verify local recovery. Open current-contract detail: it stays General. Conditional reader links demonstrate the existing renderer with the missing server contract simulated; changing links changes synthetic project IDs, **not representations inside one project**. Try legend missing/category filters, own/all, point selection, General/science and base control. Export/import only the synthetic JSON; its local visual draft is not transferred. The mutation rejection prevents real project publication even if ordinary Save/Publish is clicked.

| Requested view | Capture / status |
| --- | --- |
| Real editor Map tab | General/editor (local historical reference) |
| Variable, palette, interval/unit/legend controls | Editor science (local historical reference) |
| Interval controls below the editor scroll | Actual band/color/label inputs (local historical reference) |
| Numeric final client / legend | Conditional numeric (local historical reference) |
| Categorical final client / legend | Conditional category (local historical reference) |
| Boolean final client | Conditional boolean (local historical reference) |
| Existing view selector | Visible General + one science button in conditional captures; multiple-view dropdown does not exist |
| Individual public team result | Selected synthetic observation (local historical reference); result is displayed, not mapped |
| Actual current-contract React detail | General only (local historical reference) |
| H3 / public embed | Count-only H3 (local historical reference), public General (local historical reference) |
| Actual Flutter settings | Widget capture with real fonts (local historical reference); scientific visualization not implemented |
| Final native Flutter science map | Unavailable: no scientific renderer/config reader. No native scientific screenshot fabricated; general-map device/runtime remains pending |

Native Mapbox GL draws the actual application layers in React captures, with original blue/coral/orange signaling untouched. The background and glyph responses are synthetic. These are not measurements or certification of hosted tiles, basemap geography, physical GPU, GPS, scientific accuracy, server authorization or Flutter native rendering.

## Product model assessment — no implementation

One cartographic space with a configurable representation list is compatible with the broad React architecture: the existing Mapbox source/layers, scalar classification, legend/filter and native map ref can be reused. It still needs a versioned list model, stable representation IDs, enabled/default policy, General visibility, a conditional selector, source-qualified variables and state reconciliation. Keep camera/zoom and clear incompatible filters/selection when changing representation. Avoid keying/remounting the whole map just to change active variable. Current singleton/state keys are not a completed multi-view design.

Flutter can reuse its native map/context/selection/ownership/H3 architecture, but must actually implement configuration parsing, safe value transport, scientific source properties/paint, legend, filtering and representation controls. Changing backend config alone cannot enable those missing client paths. Base styles and H3 count mode stay independent.

Frontend-only work could prototype those controls/models/classification and session state. **Published shared configuration, field authority/permissions and safe scientific values/aggregates require backend support.** Do not expand the existing one-view proposal into an allegedly live contract. [Existing backend proposal](../../react/docs/MAP_BACKEND_CONTRACT.md) remains a proposal; the multi-view extension is under evaluation here only.

Concrete backend requirements, not implemented endpoints:

1. Persist/read a versioned project visual configuration; authorized creator/admin updates, validation, size limits and revision/ETag conflict handling, separate from scientific form edits/publication.
2. If product adopts multiple views, evolve the proposed singleton schema to stable representation IDs/list, enabled General, valid default and compatible migration. Define one-view/no-selector semantics. This is a new schema decision, not an existing `map_config` capability.
3. Reference each variable by explicit source (`form` vs `admin`) and stable server field ID. Do not conflate admin keys/IDs with question IDs or match labels.
4. Deliver only the authorized configured scalar(s), preserving zero/null/absent and ownership/account boundaries. Existing lightweight points lack values; privileged admin bulk does not constitute participant authorization.
5. Add authoritative unit/type/category metadata where required; preserve original values and choices. Unit text embedded in labels cannot safely drive conversion or semantic classification.
6. Enforce public/private/fuzzy policies on direct requests, config read/write, values, caching, exports and permission/schema changes. Revalidate withdrawn/private fields; avoid leaking private values via category colors/counts/filters.
7. Define scientific H3 aggregates separately: allowed resolutions/privacy thresholds and actual statistic/distribution semantics, not count-to-value inference. Preserve exact-location restrictions.
8. Add sampling/pagination/viewport/tiles suited to map scale and an authorized preview contract; local first-1,000 slicing is insufficient. Support config-aware JSON import/export and stable-ID remapping, publication/readback and cache invalidation when lab results/config change.

Existing bulk administrative values reduce part of the future authorized-team data-fetch work; no new bulk endpoint needs inventing for that role. The exact deployed integration/permission behavior still requires the separate authorized test environment.

## Explicit answers to product

1. **Map from participant answers?** Yes in React local preview for compatible fields; conditional reader works with supplied safe values. Not a published interoperable capability with the actual current server. Flutter has no scientific renderer.
2. **Map from returned scientific-team results?** No in either current map interface. Real admin definitions and authorized/public detail/bulk contracts exist, but source selection/config/data transport are not integrated. Individual detail display is not a map capability.
3. **Several scientific representations per project?** No. React singleton zero/one; Flutter zero. Multiple basemaps or H3 do not increase that number.
4. **Choose default?** React local General/science preference only; no persisted project-wide scientific default. Flutter General.
5. **Science exclusively, without General?** No. General is always rendered; no current enable/disable-General option.
6. **Are configurations really saved?** React draft saves in this browser/user/project/origin; Flutter base preference on this device/project. Scientific config is not saved/published to the current backend; JSON structural transfer does not carry the local draft.
7. **Between devices/platforms?** No scientific configuration interoperability. Local storage/preferences do not synchronize; Flutter ignores `map_config` for scientific display. Existing general map APIs are shared, subject to current native/server gates.
8. **Concrete backend changes?** Versioned authorized config/list/default/source-qualified references, typed unit/category metadata, whitelisted scalars and safe aggregates, privacy/revision/cache/import/export/publication and scale contracts listed above. Both clients also require implementation; backend alone is insufficient.
9. **Ready to hand to colleagues?** Existing general map/ownership/selection/count-H3/basemap code and documented contracts; the functioning React local science editor/conditional renderer as **explicitly unpublished** groundwork; synthetic fixtures, captures and regressions. Not ready as a cross-device published scientific-results feature or multi-representation product. Earlier release/authorization/native gates remain.

## Evidence index and reproduction

- **E1:** [map model/classification](../../react/src/components/map/mapConfiguration.ts), [local storage](../../react/src/components/map/mapDraftStorage.ts), [editor](../../react/src/components/map/MapConfigurationEditor.tsx), [renderer](../../react/src/components/map/ProjectMap.tsx), [project integration](../../react/src/pages/ProjectDetailPage.tsx), [form/import/save](../../react/src/pages/ProjectFormPage.tsx), [public embed](../../react/src/pages/PublicMapPage.tsx).
- **E2:** 22 browser groups (local historical reference), 10 edge groups (local historical reference), captured requests in the same folders. Existing 22 units (local historical reference).
- **E3:** Flutter [point/H3 encoding](../../flutter/lib/models/map_observation_data.dart), [MapScreen](../../flutter/lib/screens/map_screen.dart), [settings](../../flutter/lib/screens/project_workspace_screen.dart), [preferences](../../flutter/lib/services/project_map_preferences.dart), [project model](../../flutter/lib/models/project.dart), [editor write whitelist](../../flutter/lib/services/project_editor_service.dart).
- **E4:** [Public team detail presentation](../../react/src/components/map/ObservationTeamData.tsx), [Flutter observation model](../../flutter/lib/models/observation.dart), 26 Flutter cases (local historical reference), [new isolated tests](../../flutter/test/scientific_map_audit_test.dart).
- **E5:** Public source symbols (local historical reference), excerpts (local historical reference), reference metadata (local historical reference), [current contracts](../BACKEND_CONTRACTS.md).
- **E6:** [Synthetic fixture](../../react/scripts/scientific-audit-fixture.mjs), [fail-closed server](../../react/scripts/scientific-audit-server.mjs), [browser audit](../../react/scripts/scientific-audit-browser.mjs), [edge audit](../../react/scripts/scientific-audit-edges.mjs).
- **E7:** React build (local historical reference), Flutter new-test analyzer (local historical reference), machine summary (local historical reference).
- **E8:** Preservation verification (local historical reference): every pre-existing file/config/source boundary, Git branch/HEAD/staging and recovery/evidence retained. Normal Vite 5200 remains; only synthetic review server 5273 is deliberately left running.

Reproduce using installed tools only. From React, use the immutable build with explicit synthetic `VITE_API_URL=/api-proxy`, `VITE_MEDIA_URL=/media-proxy`, `VITE_MAPBOX_TOKEN=pk.synthetic-offline`, synthetic observation key and nonproduction Admin address. Do not rebuild into consultation bundles or reuse evidence paths. `node scripts/scientific-audit-server.mjs` serves the fixed demo on 5273; browser/edge scripts use ephemeral servers, require fresh QA_OUTPUT directories and close their browsers/servers. Their imports use installed Node TypeScript stripping. From Flutter, `flutter test --no-pub --dart-define=GEONITY_DISABLE_SYNC=true test/scientific_map_audit_test.dart test/map_data_test.dart test/project_editor_test.dart`; optional REVIEW_FONT/SCIENTIFIC_AUDIT_CAPTURE flags reproduce the real-font widget capture. No main app/real synchronization is needed.

No production client source or styles were changed. Additions are diagnostic scripts/tests, synthetic fixtures/evidence and current documentation. No account/scientific mutation, raw real observation payload, credentials, device identifier, dependency/lockfile change, Admin/backend edit, commit or push. The audit makes no new performance or blanket native/permission/release claim.
