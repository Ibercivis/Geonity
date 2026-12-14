# Flutter instructions

Read [root instructions](../AGENTS.md) and [current Flutter state](../docs/context/FLUTTER_STATE.md). Preserve the native Flutter application and its Provider/Navigator/services/Sqflite architecture.

Before any screen design, redesign or implementation, consult the [technology catalog](../docs/TECHNOLOGY_CATALOG.md) and existing components, applying the root instructions' ordered reuse/customization hierarchy and visual-identity, replacement-justification and measurement rules. Within that hierarchy, prioritize native widgets, Material 3, `ThemeData` and `ColorScheme`, Provider, `ListView.builder`, Slivers and other lazy construction mechanisms, and Mapbox Maps SDK. For maps, prefer the engine's rendering, interaction and styling capabilities before custom mechanisms.

- Authenticated primary destinations remain Inicio, Explorar, Mi espacio; Mi espacio separates Participación and Gestión. Without a local session, open login/registration directly, without guest app content or introductory onboarding. Preserve project-link IDs for the existing post-login/consent resume flow. This user decision supersedes the earlier anonymous-discovery startup.
- Primary pages keep the Geonity header. Secondary detail/editor/map/location pages use contextual navigation, without duplicated primary header or bottom navigation.
- Returning to Inicio/Explorar/detail resets scroll and transient presentation. Preserve loaded data where appropriate, editor documents, account preferences and observation answers. Older IndexedStack/PageStorage notes do not authorize restoring the previous scrolled position.
- Reuse `AppTheme`, `AppIcons`, `ScreenInsets` and the existing feature widgets. `ScreenInsets.horizontalScale` is currently **0.75**, a user-requested spacing trial; 0.5 was rejected as too tight. It scales outer horizontal authored insets, not SafeArea, vertical space or every internal padding.
- Keep native text scaling and wrapping. The personal participation CTA currently uses a smaller 12 dp font and at least 48 dp tap height; do not force one line by clipping enlarged accessibility text.
- Use Phosphor semantic constants where available. Some later native Material references remain; the historical icon-migration report is not proof of zero remaining Material icons. Preserve original logos and native Mapbox controls.
- Local project editor drafts are account-scoped and recoverable. They are not server-synchronized drafts, shareable administrator workspaces or scientific observations. Remote changes require current permissions and confirmed PATCH success.
- Do not activate test observations or publication using ordinary production records. Read [backend contracts](../docs/BACKEND_CONTRACTS.md).
- Observation location confirmation freezes the selected point. New GPS readings must not move it until the user explicitly chooses GPS again. Manual points must not display invented GPS accuracy.
- Preserve observations, media, original timestamps and scientific privacy. Fuzzy projects use server H3 aggregates, not downloaded exact foreign points. Local display decode limits do not justify recompressing original scientific files.

## Startup, offline safety and native review

- The SVG is authoritative for the splash; the GIF is motion reference only. Android 12+ uses the native animated vector before Flutter starts. Do not replace it with a Flutter-only animation or add a fixed minimum delay.
- Main splash waits for the visible initial route's data/error/offline readiness; it does not preload the whole app. Preview targets have artificial waits and are not the production startup.
- Normal sync is enabled by default. Opening the normal installed app can upload queued observations. For non-writing diagnostics use an isolated `tool/` target or `--dart-define=GEONITY_DISABLE_SYNC=true`; clearly distinguish that build from normal defaults.
- Do not clear app data, reinstall destructively, remove drafts/media or bypass the phone's USB input restrictions. `adb install -r` preserves data when package/signature are compatible. Recheck device/package/build before any installation.
- Windows cannot certify a native iOS build. Android debug installation is not profile/release performance evidence. Never claim an iPhone, GPS, camera or offline integration check from widget screenshots with substituted maps.

## Checks and delivery

Use flutter analyze --no-pub and tool/run_safe_tests.ps1 (installed SDK). The
runner separates the general sync-disabled suite from the reviewed in-memory/
MockClient offline file. No normal app/real queue is needed. Production sync
remains enabled by default and is not certified by a diagnostic build.

Use the developer guide for configuration examples, offline Android profile
compilation and current results. Retain all active lib/test/tool analysis and
existing rules. Localization generated from ARBs is production source, not a
disposable artifact. Actual private configuration, signing, SDK paths, local
changelog records and builds are excluded. Gradle bootstrap files are included.
See [current delivery status](../docs/context/DESIGN_DELIVERY_2026_12_14.md);
iOS and real device/server gates remain. Update state/handoff before continuing.
