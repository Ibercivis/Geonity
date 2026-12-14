# Performance evidence and constraints

Delivery note (2026-12-13): `react/scripts/performance-baseline.mjs`,
`performance-warm.mjs` and `flutter/tool/performance_baseline_test.dart` linked
below are historical, local-only capture helpers; some require generated dated
caches. Their measurements and limitations are retained here, but those helpers
are not application dependencies or part of the portable runner selection. See
the developer guide and final delivery manifest for current reproducible checks.

## Phase 15 — measured client optimizations (2026-12-12)

Implemented and verified within synthetic scope: Router-native lazy loading for existing editor/profile/organization pages reduces Home/Explore/Manage loaded JS 2,515,541→1,881,251 bytes (−25.21%; gzip estimate 743,985→567,739). Initial JS resources increase 6→25; total emitted JS grows 0.23%. Sequential localhost heading timings are not LCP or production network evidence; Profile/Edit slightly regress. Eight settled React pairs are byte-identical. No query TTL, permissions or scientific payload change.

Quill document-change subscription eliminates 50 redundant HTML conversions per 50 cursor moves; 500-paragraph host-debug CPU median 304.576→0.463ms, not native FPS/raster performance. Editor capture is byte-identical. Current host-map baseline 100/1k/10k is 0.981/2.272/29.431ms, not an optimization comparison. Android ARM64 profile compiles offline with sync disabled; no device/installation/launch. Complete comparison, ranges, tradeoffs, validation and retained failures (local historical reference), machine-readable summary (local historical reference). Older measurements below retain their dated scope.

## Phase 11.4.2 - bounded cartographic tools comparison (2026-12-11)

Original production build/reference captured before edits. Frozen final build, separate offline and authorized hosted native GL JS/GeoJSON runs, always synthetic Geonity API/media: one map/context and zero adaptation data reads; native scale adds measurable DOM layout/style work. Corrected compiled CSS is explicitly checked for active 6px blur; earlier measurements with the dropped standard property are superseded, retained as diagnostics. Sequential 90-update before/after and blur-enabled/disabled samples, trace summaries and exact bundle totals are in the phase report (local historical reference). Headless rAF is not presented FPS; overlapping compositor events are not GPU duration. No speedup/free-blur claim. Hosted four-basemap loading and synthetic science are verified in the named desktop cases; physical GPU/device and broader content costs remain pending.

## Phase 11.3.1 — scoped measurements (2026-11-30)

Comparable owner panel header 155→113px; at 1366px panel 382.47→421.5px and gallery 421.92→371.63px. These are layout measurements, not runtime speedups. Existing 7 initial GETs plus 1 detail GET unchanged; viewer/zoom add no API requests and zoom adds no image requests. Retained canvas/camera, geojson.loadData remains 1. Isolated development Profiler: 2 zoom actions / 2 commits, 30-step pan / 0 commits; zoom-to-next-rAF 4.2/3.9ms is not CPU/GPU/FPS certification. Emitted assets 5,792,579→5,803,791 bytes (+11,212, ~0.19%). Methodology, scope and artifacts (local historical reference).

## Phase 11.3 — bounded consultation measurements (2026-11-30)

Same synthetic 40ms detail transport and frozen baseline/current bundles: first open 180.75→193.71ms; four subsequent openings median52.20→63.98ms. No speedup claim. Four width changes add zero observation API/geocoding requests; geojson.loadData stays1, retained WebGL canvas/context and camera; eight backing-size attribute mutations are a resize proxy. Isolated development Profiler open/navigate/close commits11→9 is not production timing. Emitted assets5,760,421→5,792,563 bytes (+32,142, ~0.56%); catalog excluded. Measurements, methodology and build/date limits (local historical reference).

## Home approval and checkpoint - 2026-11-27

Product visually approved Home after phase 9.2.2; no further design interventions are planned except confirmed defects or future functional needs. This is not a performance approval: coordinated header transitions add layout/style preparation cost. Local headless samples retained 18ms p95, no >34ms interval or recorded long task; blur-enabled/disabled ranges overlap, without a negligible GPU-cost claim. The phase-9.2.2 paired build delta was +1,601 bytes; measurements and limits (local historical reference). Checkpoint verification (local historical reference) distinguishes fresh checks from reused evidence. Phase-6 diagnostics remain outside this checkpoint; next product work is 9.3 appearance, then 9.4 mobile strategy.

## Later UI verification is not a performance optimization

Phases 7-9.2.1 retain the phase-6 runtime baseline below; it has not been repeated as a new speed claim. Latest normal production output is 35 files / 5,710,910 raw bytes; phase 9.2.1 adds 1,672 bytes over 9.2, with no new dependency or API request in comparable fixture scenarios. Navbar sequence changes state twice and listener balance is 1/1/0 across SPA/unmount; these are bounded-behavior checks, not CPU/FPS gains. Build/configuration and synthetic-data limits: 9.2.1 report (local historical reference). Existing large-chunk warnings and lint debt remain pending; no full performance audit or library replacement is justified by these UI refinements.

## Phase 6 baseline — 2026-11-26

Reference: `28933842abd05a6d813da46668bc8dde679bd66c`, branch `design`. This is a short laboratory baseline, not production telemetry or an optimization comparison. No application code/design, dependencies, API contracts or Admin files changed. The 20 intentional dirty entries from phase 5.2 were preserved. New changes are diagnostic scripts, small JSON evidence and documentation only; no commits or push.

Evidence: `react/audit/performance-baseline-2026-11-26/{manifest,baseline,summary,warm-navigation}.json`, and `flutter/audit/performance-baseline-2026-11-26/host-diagnostic.json`. Scripts: web baseline (local historical reference), warm SPA (local historical reference), Flutter host diagnostic (local historical reference). Previous dated results below remain historical.

### Environment and boundaries

Windows 10.0.26300, Intel Core i5-10300H, 8 logical processors, 17,008,959,488 bytes RAM; Node 24.18.0, Chrome 157.0.8103.80 headless, 1600×900 CSS viewport/default DPR 1. Host reports Intel UHD/NVIDIA GTX 1650 displays at 1920×1080 with 144/60 Hz; headless render events are not certified display presentation intervals. Renderer/GPU backend was not recorded. Background editors/dev servers were not stopped; battery/thermal mode was not controlled. Results are sequential runs, not randomized A/B measurements.

Each accepted scenario: two discarded warmups and ten recorded samples; median and min–max below. Fresh browser contexts and Playwright routing disable HTTP cache for route runs, but OS/process/disk caches are warm: **not true cold startup**. SPA runs retain Query/cache/context. Synthetic API responses are immediate; local static HTTP serves uncompressed production assets. Real CDN compression, TLS, server latency and actual production APIs are not represented. All account data/API writes are intercepted; no real accounts, uploads or map tiles are used.

The synthetic catalog contains 1,000 generated projects with neutral names, no covers/organizations/topics; it exercises loaded collections, not every real image/content shape. Existing fixture helper fixes Date. Route timings use Node wall clock; long tasks use native PerformanceObserver. Window paint/heap APIs were unavailable in that fixture context; CDP heap measurements below are separate. React Profiler commit counts/durations were **not** measured: ordinary production React is not a profiling build. Timings include Playwright navigation/selector overhead.

### React production measurements

Production build passed with explicit non-secret synthetic configuration (`VITE_API_URL=/api-proxy`, `VITE_MEDIA_URL=/media-proxy`, empty Mapbox token). Output was a new temporary directory, leaving existing served bundles intact. Total emitted JS across **all** chunks: **4,551,254 bytes**, not the initial-route transfer size.

| Largest JS asset | Raw bytes | gzip estimate (Node default compression) |
| --- | ---: | ---: |
| Mapbox GL | 1,730,401 | 465,101 |
| index | 1,267,438 | 365,948 |
| LanguagePicker | 556,241 | 154,977 |
| tabs | 527,293 | 165,194 |
| StatsRangeControls | 400,777 | 112,916 |

Chunk labels do not establish which package accounts for all their contents. Actual transfer/compression and parse attribution require a network/CPU trace; bundle size alone is not a demonstrated need to replace a component.

| Route | Heading visible median ms (min–max) | Largest observed long task ms | First-run API calls |
| --- | ---: | ---: | ---: |
| Inicio | 434.3 (388.7–478.7) | 112 | 8 |
| Explorar (`/explorar`) | 445.4 (394.8–546.5) | 133 | 6 |
| Perfil | 448.7 (380.4–562.7) | 135 | 12 |
| Project detail | 460.4 (383.5–592.0) | 153 | 4 |
| Detail/map entry query | 431.4 (400.2–587.5) | 153 | 4 |
| Editor, empty synthetic question schema | 498.3 (471.6–573.8) | 130 | 6 |

These are **heading readiness**, not LCP, full content readiness, input responsiveness or map usability. The `?tab=map` URL is the same detail screen; it is not an independent map tab benchmark. The real Mapbox component was deliberately disabled by empty token in these route measurements. Accepted samples have no recorded runtime errors/error heading. The editor fixture has no questions: this does not measure a large dynamic form.

Warm SPA navigation: Inicio → Explorar median **57.0 ms** (44.4–71.3), return **41.5 ms** (34.7–55.3), ten cycles after two warmups. No additional API calls in these cycles: **Correcto**, cache reuse works in this scenario. It does not cover expiry, focus/online invalidation, account changes or retries. Profile repeats paths `/users/profile/`, `/users/me/impact/`, `/observations/my/` during initial load; counts omit query parameters/concurrency, so **optimización potencial pendiente de comparación**, not proof of a deduplication bug.

CDP JS heap during warm cycles: median **17,422,436 bytes**, range **13,094,468–21,615,700**; first/last recorded **13,094,468 / 18,774,728**. No forced GC or retained-object analysis; this is not RSS, GPU memory, total memory or proof of a leak. DOM/layout counts and per-run heap are retained in warm-navigation.json. Lists were scrolled as part of warm cycles, without a reliable list-specific frame/interaction metric; virtualization is not justified by this experiment.

An initial production artifact lacked valid local API configuration and rendered an error; its route timings are rejected. A second attempt used `/explore` (wildcard fallback to Home) and an incorrect observation fixture response shape; those rows are also rejected. Corrections were made only to the diagnostic harness, not application code. `first-attempt.json` and `route-attempt2.json` retain the reasons/data; final summary uses only corrected routes. Valid engine samples from the first attempt are retained separately within baseline.json; they do not depend on the application's API configuration.

### Mapbox GL JS 3.21.0 isolated engine measurements

Offline inline-style harness, 1200×700 map, deterministic grid near (-3, 40), IDs 0..n-1, GeoJSON + circle clusters/points, cluster radius 60/max zoom 16. It exercises SDK source updates, clustering, a 300 ms zoom and rendered-feature queries, followed by map.remove on each run. This is a **subset harness**, not a replacement for ProjectMap: no hosted basemap, glyph count labels, H3, scientific legend/filter, user puck, app overlays or native Flutter engine. No production layers were changed. The default SDK fade can contribute to ~317 ms idle readiness; it is not pure data preparation.

| Points | Source update → idle median ms (min–max) | Create/add → idle median ms (min–max) | Rendered-feature query median ms |
| --- | ---: | ---: | ---: |
| 100 | 7.45 (7.0–15.5) | 317.10 (314.0–328.6) | 0.55 |
| 1,000 | 14.50 (11.9–14.7) | 318.35 (313.7–324.7) | 0.85 |
| 10,000 | 42.20 (33.2–68.9) | 317.65 (314.5–350.8) | 1.55 |

Generated JSON sizes: 10,708 / 112,291 / 1,145,221 bytes. Feature-array construction was sampled only once per size: 0.10 / 0.30 / 1.20 ms; these are **single diagnostic observations**, not median CPU preparation or the application's GeoJSON adapter. Queries cover visible layers, not the exact product click/hit-box logic. Render-event interval medians ~7 ms are recorded, but are **not presented-frame FPS**; sample minima below 1 ms and unknown renderer/cadence preclude that interpretation. Asynchronous source-update latency is not a frame-budget overrun by itself.

Classification: native layers/clustering **Correcto** for these fixture runs; source-update scaling **optimización potencial pendiente de comparación** in the actual app. No 100,000-point stress was run: the short baseline did not justify additional memory/GPU work. Actual map first-use, style switching, H3/filters, viewport/backend payloads, memory retention and device-native zoom remain **pendiente de medición**; safe scientific tiles/aggregates remain **bloqueado por backend**.

### Flutter: host diagnostic, not representative profile performance

ADB read-only enumeration found **zero devices**. No APK was installed, no app launched and no device data/cache was touched. Therefore no new Flutter profile startup, build/raster frame timings, widget rebuild counts, native map performance, image-cache retention or navigation measurements are available. Existing `tool/audit_profile.dart` includes a 100k stress case and native Mapbox/image work; it was not launched on an unauthorized installation. Flutter DevTools profile work needs a separately authorized diagnostic package/device.

The isolated host test directly exercises current MapObservationData and its 10k isolate path, with deterministic Observation objects and semantic count/index checks. Flutter test **debug** on this Windows host; sync disabled, no real services/queue/media. Two warmups + ten samples:

| Points | Snapshot/index/encoding median ms (min–max) | Encoded JSON bytes |
| --- | ---: | ---: |
| 100 | 1.207 (0.713–1.828) | 9,919 |
| 1,000 | 2.081 (1.698–3.905) | 102,511 |
| 10,000 | 33.057 (22.810–43.315) | 1,036,531 |

Classification: **pendiente de medición** on profile/device. Different JSON properties/grid and debug-vs-browser execution prohibit cross-platform speed comparisons. These values neither replace nor show improvement over the historical Android AOT measurements below.

### Reproduction and next decisions

From react, using installed dependencies and a new temporary output (no reinstall):

```powershell
$env:VITE_API_URL='/api-proxy'
$env:VITE_MEDIA_URL='/media-proxy'
$env:VITE_MAPBOX_TOKEN=''
npm.cmd run build -- --outDir "$env:TEMP/geonity-phase6-react-build"
$env:PERF_BUILD=Join-Path $env:TEMP 'geonity-phase6-react-build'
$env:PERF_OUTPUT='audit/performance-baseline-new-run'
node scripts/performance-baseline.mjs
node scripts/performance-warm.mjs
```

The baseline helper is generated from the existing QA setup under node_modules/.cache; synthetic project data replace catalog identities/covers, and external requests are blocked. The warm script reuses that helper and build. Ports 5197/5198 must be free. Choose a fresh `PERF_OUTPUT`; both scripts refuse to overwrite their existing result file. `PERF_SKIP_MAP=1` and `PERF_ROUTES` are recovery/debug options for the recorded attempts; normal reproduction runs all cases. No successful route timing should be accepted without checking its heading/runtime-error status. These output guards were syntax-checked after measurement; they do not change measurement algorithms.

From flutter: `flutter --no-version-check test --no-pub tool/performance_baseline_test.dart --dart-define=GEONITY_DISABLE_SYNC=true --reporter expanded`. Retain the `GEONITY_BASELINE` JSON line; it is explicitly a host debug diagnostic. Host SDK access may need permission outside the sandbox; no pub resolution is required.

No component substitution is demonstrated as necessary by this baseline. Preserve Radix/native controls, Query, lazy Flutter builders, GeoJSON layers and clustering. Long tasks of 112–153 ms in accepted page samples are a measured main-thread concern, but attribution and user-visible impact remain to be investigated. Proposed next five scoped interventions, without implementation authorization:

1. Capture one short CPU/network trace on Inicio/Perfil to attribute initial long tasks and actual route transfer/parse cost before considering chunk changes. **Optimización potencial pendiente de comparación**.
2. Compare Profile request keys/parameters and auth bootstrap with one controlled repeat to determine which repeated reads are redundant; retain correct account/freshness boundaries. **Optimización potencial pendiente de comparación**.
3. Prepare a profiling React diagnostic build and 20/100-question synthetic form, image-decode and list-interaction cases. Keep accessibility and maintenance findings distinct. **Pendiente de medición**.
4. Obtain a physical device and explicit installation scope for an isolated sync-disabled Flutter profile target; measure cold/warm startup, build/raster, rebuilds and retained images/routes. **Pendiente de medición**.
5. Measure the actual ProjectMap/native SDK with authorized offline fixtures, H3/filter/basemap parity, repeated entry and memory, then decide whether source/filter work merits a comparison. **Pendiente de medición / bloqueado por backend** for safe server transport.

Launch priorities remain scientific integrity, offline ownership/idempotency, permissions and real test-backend/iOS validation; synthetic speed does not resolve these. Accessibility fixes and shared component cleanup are **mejora de accesibilidad/mantenimiento**, not measured performance gains. Extra heatmaps, framework migrations and 100k stress without an observed need are **no prioritario para el lanzamiento**.

As consolidated 2026-11-26. Measure before changing behavior. These are historical measurements and current source observations, not benchmarks rerun during documentation consolidation.

## Flutter measurements, 2026-11-23

Source: technical audit (local historical reference), `flutter/audit/metrics-2026-11-23.json`, `flutter/tool/audit_profile.dart`. Android 15 ARM64, profile/AOT, isolated app with deterministic in-memory geometries/media; no account, sync or scientific API writes. Medians of five samples after two warmups.

| Measurement | Recorded result / correct interpretation |
| --- | --- |
| Re-encoding 10k points | Old encoder 29.752 ms; reusing the existing snapshot <0.001 ms. Excludes native Mapbox work. |
| First 10k-point preparation | Snapshot/index/transfer/isolate 51.735 ms total; UI work moves off-thread, but initial latency is not faster than the old 29.752 ms encoder. |
| Re-encoding 100k points | Old 386.652 ms; repeated work avoided. Initial asynchronous preparation was 414.019 ms. |
| 20 late-ID lookups in 100k | Old 33.732 ms versus indexed lookup <0.001 ms; excludes index construction/network. |
| Native source update example | Eight calls versus one; 232.541 vs 221.395 ms in one representative run. Variability prevents a general FPS/rendering claim. |
| Empty source | Native cluster disappears correctly; no stale markers retained. |
| 4000×3000 PNG output buffer | 48,000,000 bytes vs 97,200 at width 180. These are decoded RGBA output bytes, not process RSS or peak decoder memory. |
| Decode duration for that PNG | 151.132 vs 151.493 ms: no speedup demonstrated. |

Implemented: source-data updates rather than needless layer rebuilds, marker reuse per style, snapshot/ID index, compact isolate transfer from 10k points, obsolete H3 response rejection, integer-zoom compatibility, safe complete pagination, duplicate request/SQLite-open suppression, bounded thumbnail decode resolution and one removed unused Home request.

Release artifact comparison recorded approximately 101.9 MB universal vs 56.5 MB ARM64 split, with equivalent ARM64 libraries and static ELF/ZIP 16 KB alignment checks. Not a runtime test on a 16 KB-page device. Do not use debug builds or the fixed-duration splash preview as startup/performance evidence.

## Startup

The app's splash lasts for visible first-route readiness, with recovery bounds: local initialization/native coordination 5 s, initial content 30 s, optional first-cover warmup up to 3 s for at most four covers. Exit fade is 240 ms; blue motion accelerates once for 800 ms then cruises at 1.2 s/turn. These are motion/recovery parameters, not a fixed total startup time.

A recorded debug run showed Home around second 14 after an animated splash; that is one network/device/build observation, not a universal load time or SLA. The benchmark/review app is separate. Native iOS and pre-Android-12 startup remain unverified physically.

## React

- Optional aggregate endpoints fall back to complete older collections; personal summaries may still traverse many observations. Paginating in the client does not replace server aggregates.
- The scientific editor preview downloads a full response before rendering up to 1,000 points. No million-point scalability claim is supported.
- Latest Vite build passes with existing >500 kB chunk warnings. No React performance trace establishes a broad speedup from the responsive work; layout fixes are not performance benchmarks.
- At constant width 1440, measured Home padding grows 18→28 px across heights 600→1440; CTA stays 36 px and discovery columns stay unchanged. This verifies bounded density, not rendering speed.
- Browser screenshots use isolated account fixtures. Real Mapbox style/tile HTTP 200 was checked separately at four widths; no production scientific uploads were benchmarked.

## Next measurements before optimization

The 2026-11-26 [technology catalog comparison protocol](TECHNOLOGY_CATALOG.md#reproducible-comparison-protocol-pending-execution) defines deterministic datasets, cold/warm paired runs, frame/rebuild/network/memory boundaries, offline scenarios and semantic acceptance gates. It is pending execution; the technology audit added no new runtime benchmark results.

Use an authorized test backend and release/profile builds. Separate cold/warm startup, route readiness/API latency, native map frame times, peak memory, response/download size, image decode and retained caches. Record device/build/dataset/sample count and compare the same workload. Preserve scientific accuracy, IDs, privacy and original media before chasing synthetic speed.

Highest-impact dependencies: account-owned offline recovery, atomic/idempotent transport, server spatial paging/H3 aggregation, authenticated conditional summaries and authorized thumbnail derivatives. See [BACKLOG](BACKLOG.md).
