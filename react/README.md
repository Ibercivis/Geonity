# Geonity web client

React/TypeScript/Vite, Tailwind/shadcn/Radix, Router, TanStack Query and Mapbox GL.
Read [the developer guide](../docs/DEVELOPMENT.md) and [application instructions](AGENTS.md).

Use npm ci only on an authorized new setup. Copy .env.example to local config;
never commit actual values. npm run dev uses API/media proxies and is not a
test-data boundary. npm run build runs TypeScript/Vite; npm run lint retains
known lifecycle debt. Node units and the frozen synthetic browser commands are
documented in the guide. Current npm test:main and test:editor:browser entries
use no real images, private reference files or API upstream.

The isolated component catalog is in dev-ui; it reuses production components and
tokens. Published scientific maps and other server-dependent capabilities stay
explicitly deferred. See [current delivery status](../docs/context/DESIGN_DELIVERY_2026_12_14.md).
