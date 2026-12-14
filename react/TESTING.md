# Current test entry points

See [DEVELOPMENT](../docs/DEVELOPMENT.md) for installed-tool commands, safe frozen
configuration, fresh output directories and current browser runners. Units use
local test objects; synthetic-main-pages.json is generated test data and has no
real image dependency. No real catalog fixture or image-cache helper is shipped.
Browser/API tests intercept writes; static review servers have no API proxy.
Host and native/server validation limits remain separate.
