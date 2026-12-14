# Developer guide

Geonity provides citizen-science projects, multilingual dynamic observation
forms, organizations and maps. React is the web client; Flutter is the native
client. Admin is a separate application and api is a pointer to the external
backend. Their source is unchanged from this delivery's base.

Read AGENTS, the current SESSION_HANDOFF and the relevant application state.
PRODUCT defines behavior; DESIGN_SYSTEM preserves identity/tokens; ARCHITECTURE
and TECHNOLOGY_CATALOG map existing components; DECISIONS records decisions;
BACKEND_CONTRACTS and BACKLOG define pending authority and work.

## Toolchain and setup

The reviewed installed toolchain is Node 24.18.0, React 19.2.4, TypeScript 6.0.2,
Vite 8.0.7, ESLint 9.39.4, Tailwind 4.2.2, Mapbox GL JS 3.21.0/react-map-gl 8.1.0;
Flutter 3.47.9/Dart 3.13.7, Mapbox Flutter 2.18.0 and Quill 11.6.0. Lockfiles pin
resolution; manifest ranges are not installed versions. No package was installed
or upgraded during consolidation. Dart's declared ^3.10.4 minimum was not tested.

On a newly authorized machine, restore packages with npm ci in react and flutter
pub get in flutter. These are future setup commands, not operations performed
by consolidation. Android needs a compatible installed SDK/JDK; Gradle wrapper
scripts/JAR/properties are included. iOS requires macOS/Xcode/signing and a
separate native review.

Copy react/.env.example to a local environment file and supply authorized values
for VITE_API_URL, VITE_MEDIA_URL, VITE_MAPBOX_TOKEN, VITE_OBSERVATIONS_API_KEY and
VITE_ADMIN_URL. VITE values are browser-visible and cannot hold private server
credentials. Copy Flutter secrets.example.dart to ignored secrets.dart; keep
local.properties and signing configuration out of Git. Release signing can fall
back to debug in the existing configuration, so a build is not release approval.

## React validation and synthetic review

From react, use installed dependencies:

```text
npm run build
npm run lint
node --experimental-strip-types --test tests/*.test.mjs
npx --no-install tsc -p dev-ui/tsconfig.json
```

PowerShell may need npm.cmd/npx.cmd. Normal npm run dev uses the configured
API/media proxies and can write real data; localhost alone is not isolation.
For a safe frozen review, from react in PowerShell:

```powershell
$env:VITE_API_URL='/api-proxy'
$env:VITE_MEDIA_URL='/media-proxy'
$env:VITE_MAPBOX_TOKEN='pk.synthetic-offline'
$env:VITE_OBSERVATIONS_API_KEY='synthetic-disabled'
$env:VITE_ADMIN_URL='http://admin.invalid'
npm.cmd run build -- --outDir audit/design-review-build
$env:SCIENTIFIC_AUDIT_BUILD='audit/design-review-build'
node scripts/scientific-audit-server.mjs
```

The localhost /audit-info page serves static assets and fixed synthetic GETs,
rejects mutations and has no API upstream. General and hypothetical science
readers are clearly distinct; this is not server publication. Basemap/glyphs are
synthetic, not hosted cartography certification. Use an unused port via
SCIENTIFIC_AUDIT_PORT when needed. Never overwrite an evidence bundle in use.

Current npm run test:main reviews main/profile screens; test:editor:browser runs
scientific editor regression. Both need the frozen build above. Set QA_OUTPUT
to a fresh audit directory. QA_BROWSER_EXECUTABLE selects an already installed
Chromium/Chrome; nothing is downloaded. The fixture generator/checkpoint JSON is
entirely synthetic, with embedded review images and no real image cache.
Additional runners: scientific-audit-edges.mjs; final-delivery-qa.mjs; and
run-frozen-qa.mjs dev-environment-route-qa.mjs <fresh-output>. Use
--experimental-strip-types for direct Node imports of TypeScript.

## Flutter checks

From flutter:

```text
flutter analyze --no-pub
./tool/run_safe_tests.ps1
flutter build apk --no-pub --profile --target-platform android-arm64 --dart-define=GEONITY_DISABLE_SYNC=true
```

The PowerShell runner accepts -Flutter <installed executable> and -Output <fresh
directory>. It runs every test except offline_integrity with sync disabled, then
that reviewed MockClient/in-memory suite with the normal flag default. Unix
users can run those two explicit modes by enumerating the other test files.
Do not enable real queued synchronization just to make mocks pass.

The Android compilation recorded here uses the included wrapper with --offline,
installed Gradle/SDK/JDK caches, assembleProfile, target-platform=android-arm64,
target=lib/main.dart and dart-defines equal to the base64 encoding of
GEONITY_DISABLE_SYNC=true. It does not install/launch the APK. A diagnostic app
run must also carry that flag. No profile/debug result certifies production
performance, normal sync, physical GPS/camera/QR/map rendering or iOS.

## Functional boundaries and continuation

Use native/shared components and semantic tokens; retain Router/TanStack/auth
and Flutter Provider/Navigator/services/Sqflite. Preserve IDs, raw translations,
original scientific values/media and fuzzy-location restrictions. Required
BOOL/FILE semantics, durable queue ownership/legacy recovery, idempotent/atomic
transport, server draft/privacy/publication, independent avatar and external
organization approval remain pending. Local concurrency guards are not exactly
once delivery. Flutter local project drafts, scientific browser drafts and
queued observations are separate storage domains.

General maps, ownership/selection and H3 counts remain operational. React has
zero/one additional local science representation; Flutter has no configurable
science renderer. Future multiple representations are deferred under PRODUCT
and the three tasks in docs/tasks/SCIENTIFIC_MAPS_HANDOFF.md. Basemaps and H3
counts are separate from scientific variable representations.

Main's parallel draft/photo-compression work and authentication/federation/SDK
branches require future team coordination. This independent review targets
remote design, not an automatic main integration. See the current delivery
report and backlog for verification limits and known lint debt.

## Evidence and contribution

Historical links into audit folders, prior checkpoints/design notes and dated
local reports refer to evidence retained in the original workspace, not required
application files. Disposable builds, captures, caches, private paths, security
dossiers and recovery copies are not packaged. Missing archival links are marked
as local historical references; current entry points and application resources
are checked. No real catalog fixture is shipped.

The portable file/hash manifest is docs/delivery/design-delivery.json. Use
node scripts/verify-delivery.mjs to verify delivered source after checkout.
Source hashes normalize LF for text and preserve binary bytes; the manifest's
own digest is deliberately omitted. The private technical clearance and final
product approval are separate requirements before any push. Keep the existing
original design workspace/branch/index intact; use explicit path lists and the
preparation worktree for authorized commits. No blanket add, dependency upgrade,
force push, automatic PR, merge or deployment.
