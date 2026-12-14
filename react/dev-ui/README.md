# Geonity UI

This isolated Vite entry composes the actual production components/tokens with
local examples; it is not a second design system or a production route. From
react use npx --no-install tsc -p dev-ui/tsconfig.json for its type check and
npx --no-install vite --config dev-ui/vite.config.ts --host 127.0.0.1 for local
review. Production builds are deliberately rejected by the catalog plugin.
See SEMANTICS and the root developer guide; retain synthetic fixtures and strict
request isolation. Historical capture helpers are outside this delivery.
