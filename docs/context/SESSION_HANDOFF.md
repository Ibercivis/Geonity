# Delivery handoff — 2026-12-14

Status: source verified and consolidated in four selective local commits in the
isolated preparation worktree. Push remains blocked pending technical clearance and final product
authorization. Destination is exclusively refs/heads/design in Ibercivis/Geonity.
No automatic PR, main merge, force push, other branches/tags or deployment.

Preparation base: d9ff32aa75c41d668f8baac13fefb19986601891, verified as a remote
ancestor. The original design workspace, 15 commits, private configuration,
excluded Admin/API changes and recovery/evidence remain intact. This delivery
transfers the approved source state rather than publishing those 15 commits.

Read [delivery status](DESIGN_DELIVERY_2026_12_14.md),
[developer guide](../DEVELOPMENT.md), [React state](REACT_STATE.md),
[Flutter state](FLUTTER_STATE.md), PRODUCT, BACKEND_CONTRACTS and BACKLOG.
The final file/hash manifest is in docs/delivery/design-delivery.json.
Detailed security communication is private and is not included in this branch.

Production source/styles/assets are preserved. Tooling now uses generated
synthetic-main-pages.json and embedded images, with no real catalog fixture,
image cache or private reference paths. Gradle wrapper bootstrap is included
from the existing installed toolchain; no dependency was installed or updated.

Keep scientific maps explicitly local/unpublished: General remains operational,
React has zero/one additional local science view, Flutter has no science renderer.
The approved future multi-representation model is deferred; reuse the three
scientific work packages. Avatar, organization approval, queue ownership and
atomic/idempotent transport still require their documented backend/client work.

Main integration remains pending: six previously identified conflict files,
draft endpoint/permissions, photo compression/original scientific media, and
parallel federation/authentication/SDK/configuration branches require team
coordination. Do not resolve these by blindly selecting ours/theirs or changing
this independent review to main. Native iOS, physical GPS/camera/maps and actual
server synchronization/authorization are not certified by synthetic checks.

Tests and remaining diagnostics are recorded in the delivery status. Normal
Flutter sync defaults remain enabled: use the diagnostic flag or isolated mock
targets; never run the normal app against field queues for review.
