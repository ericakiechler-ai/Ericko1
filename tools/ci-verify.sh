#!/usr/bin/env bash
# The gate every build passes before it can reach a customer. CI ONLY.
#
# Used by .github/workflows/test.yml (every push and pull request) and by the
# verify job in .github/workflows/desktop.yml (before any installer is built),
# so both run exactly the same checks.
#
# It mints a THROWAWAY keypair: that overwrites keys/public-key.b64 in the CI
# workspace so the test licences match the build under test. Never run it in
# the checkout that holds your real signing key; make-keys refuses anyway.
set -euo pipefail

node tools/make-keys.mjs

# Build every released tool, so a broken build of any one of them fails here.
# products.json stays the single gate: unreleased tools are not built.
for tool in $(node -e "const t=require('./products.json').tools; console.log(Object.keys(t).filter(k=>t[k].released).join(' '))"); do
  node build.mjs --tool "$tool"
done

node tools/make-licence.mjs --org "Northgate Power Services" --site "Calgary Operations" --seats 12 --id LIC-2026-DAF43F --maint 2027-09-07
node tools/make-licence.mjs --org "Demo Expired" --seats 3 --expires 2020-01-01 --no-maint --id LIC-2026-EXP
node tests/run.mjs
