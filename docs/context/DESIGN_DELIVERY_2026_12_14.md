# Independent design delivery — 2026-12-14

Status: verified consolidation in four selective local commits. Publication is pending
private technical clearance and final product authorization. The only approved
remote destination is `refs/heads/design` in `Ibercivis/Geonity`; no push, PR,
main integration or deployment is included in this preparation.

## Source and selection

The independent preparation branch is `prepare/geonity-design-20261214`, based
on `d9ff32aa75c41d668f8baac13fefb19986601891`. Fetch verified that this common
ancestor belongs to remote main's history. Remote main was
`a56caca4da7297f6238d4f922f4af97aca1d2769`; no remote design existed when checked.
Recheck both before any authorized publication.

The cumulative 504 candidates were reviewed, rather than only the incremental
166. The final selection contains 423 files (168 React, 189 Flutter, 37 tools/config,
29 documentation). It retains 414 of the 504 candidates plus nine reviewed
delivery/bootstrap/tool files; 90 historical/private candidates stay excluded.
The final portable selection and LF-normalized text/binary asset hashes are
in [design-delivery.json](../delivery/design-delivery.json). Four commit groups
remain React, Flutter, tools/configuration and documentation. Run
`node scripts/verify-delivery.mjs` from the repository root to verify the delta.
The manifest deliberately omits its own digest; Git records its complete blob.

Production source, styles and assets match the approved original workspace in
493 files (text normalized for line endings, binary assets compared exactly).
No production code was changed during consolidation. Admin/API have no delta
against the preparation base. Existing base content is inherited, not recertified
as new client work. The original 15 local commits are not ancestors of this
preparation branch; none of their historical real catalog fixture is transferred.

Retained tools use generated fixed synthetic projects/organizations/topics,
fixed dates/counts, embedded review images and intercepted requests. No real
catalog snapshot, image cache, account/scientific payload, private environment,
SDK path, signing file, recovery copy or massive evidence bundle is packaged.
Historical notes/inventories and full security details stay in the original
workspace. The private technical-owner message is drafted and has not been sent.
Known-signature and exact historical-literal checks cover new text content;
these checks do not certify live credential status or universal data-loss safety.

Gradle's existing wrapper scripts/JAR are included as reproducible build bootstrap,
with the Unix script executable. They are the explicit build-tool exception to
generated-artifact exclusions. Dependencies and production resources were not
installed, upgraded or redesigned.

## Verification on the prepared source

| Check | Result | Scope / limitation |
| --- | --- | --- |
| React TypeScript + Vite build | Passed | Fresh synthetic frozen build |
| React unit tests | 58 passed | Local fixtures |
| Geonity UI TypeScript | Passed | Existing component catalog |
| ESLint | 4 errors, 1 warning remain | Existing EditOrgDialog / PublicMapPage lifecycle debt; no rule disabled |
| Main/profile browser review | 18 passed | Light/dark, desktop/mobile, profile dialogs |
| Visual comparison | 18/18 PNG pairs byte-identical | Same synthetic fixture and settled image/font readiness against approved frozen build |
| Scientific editor/reader browser review | 22 groups passed | Local unpublished configuration and synthetic rendering |
| Scientific edge cases | 10 groups passed | Mocked contracts and request isolation |
| Capture / object URL lifecycle | 9 records passed | 8 safe cases and the explicit known BOOL/FILE semantic gap |
| Route regression | 7 passed | Frozen synthetic app |
| Flutter analyze --no-pub | 0 errors, 3 warnings, 145 infos | Exit 1; analysis remains active for lib/test/tool |
| Flutter safe suite | 255 passed | Sync disabled, no real queue |
| Flutter offline suite | 7 passed | Reviewed MockClient/in-memory test, normal flag default |
| Android ARM64 profile | Passed | Existing Gradle/SDK/JDK caches, --offline, GEONITY_DISABLE_SYNC=true |

The Flutter info count is two lower than the original 147 CLI infos because an
obsolete local performance helper is not shipped; production analysis rules and
scope were not reduced. Analyzer debt and React lint debt are still visible.
The Android APK was neither installed nor launched. Synthetic checks do not
certify iOS, GPS/camera/QR, native hosted maps, real backend authorization,
production synchronization or performance. No real API writes were performed.
Raw local logs/captures remain outside the selected branch.

Git's whitespace check reports one existing blank line at EOF in
`HomePromotionGate.tsx`. It matches the approved source and was retained without
formatting production code; tooling/documentation pass the whitespace check.

## Local commit groups

| Group | Commit | Files |
| --- | --- | ---: |
| React | adf519f67449f300c3964ddc56ac60821c3e8230 | 168 |
| Flutter | 5a5f30397653e91382e56b20a1ac0e1f1d3d6a7f | 189 |
| Tools/configuration | 4fff32dd55eac7abf9571516d28378e8e24e968e | 37 |
| Documentation | This report's final commit (branch HEAD) | 29 |

The fourth commit cannot embed its own hash. Obtain all four with
`git log --reverse --format="%h %s" d9ff32aa75c41d668f8baac13fefb19986601891..prepare/geonity-design-20261214`.

## Coordination before integration with main

Main's four exclusive commits (draft filtering and photo compression) were not
automatically incorporated. The prior three-way text probe identified six files
with 12 conflict blocks; no merge or ours/theirs resolution was performed:

- `react/src/api/explore.ts`
- `react/src/components/home/ExploreProjectCard.tsx`
- `react/src/components/observation-form/ObservationForm.tsx`
- `react/src/components/observation-form/fields.tsx`
- `react/src/pages/ExplorePage.tsx`
- `react/src/pages/ProfilePage.tsx`

Coordinate main's `/explore/drafts/` with the approved owner/admin collection
`/project/my_admin_projects/` before changing permissions. Reconcile compression
and upload limits with preservation of original scientific media, coordinates
and double-submit protection. Review locale content even where text merges.
Ibercivis authentication, federation, SDK/lockfile and configuration-example
branches remain parallel team work. This independent branch does not replace them.

General maps remain operational. Scientific multiple representations and server
publication stay deferred under PRODUCT/BACKEND_CONTRACTS and the three
[scientific work packages](../tasks/SCIENTIFIC_MAPS_HANDOFF.md). Required BOOL/FILE
semantics, avatar transport, external organization approval, durable queue
ownership and idempotent/atomic transport retain their documented pending work.

## Publication procedure — not executed

After technical clearance and final product authorization, recheck origin's URL,
remote main/design, the four local commits, manifest and security checks. If
someone created remote design meanwhile, stop and coordinate; do not overwrite
it. Do not set upstream for the original local design or push other refs/tags.

```text
git -c push.followTags=false push origin refs/heads/prepare/geonity-design-20261214:refs/heads/design
```

The original design branch, index, 15 commits, dirty changes, private settings and
recovery/evidence are preserved. The committed preparation is a separate review
history. Later main integration and release require team coordination and their
own authorization and validation.
