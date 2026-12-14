# Geonity

Citizen-science web and mobile applications by Ibercivis: multilingual projects,
observation forms, organizations and maps.

| Directory | Responsibility |
| --- | --- |
| react | Geonity web client, React/TypeScript/Vite |
| flutter | Native Flutter client, Android/iOS |
| admin | Separate administrative application, unchanged from the delivery base |
| api | Pointer to the external backend, unchanged |
| docs | Product, design system, architecture, contracts, backlog and development |

Start with [the developer guide](docs/DEVELOPMENT.md), [AGENTS](AGENTS.md) and
[the current handoff](docs/context/SESSION_HANDOFF.md).
[Delivery status](docs/context/DESIGN_DELIVERY_2026_12_14.md) records validation
and the pending team-integration limits.

This branch is an independent code review delivery intended for remote design.
It does not merge main's parallel changes or certify production. Publication
requires separate technical clearance and final product authorization. Do not
push other branches/tags, change the original design tracking or deploy.

Real configuration, scientific/account data, image caches, recovery copies and
build outputs are excluded. Copy configuration examples and obtain authorized
values separately. All retained test fixtures and review images are synthetic.
See [LICENSE](LICENSE).
