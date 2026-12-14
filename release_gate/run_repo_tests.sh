#!/usr/bin/env bash
set -euo pipefail
log() { printf '[policyguard-ci] %s\n' "$*"; }
log "egg-scripts: Node 14; install fixture deps + egg-cluster 1.24; restore tracked fixtures; run start + cli tests (ts fixture excluded: TS2.9 vs 2026 @types)"
npm ci || npm install --no-audit --no-fund
npm install --no-save --no-audit --no-fund coffee@4.1.0 egg-cluster@1.24.0
for d in test/fixtures/example test/fixtures/ts test/fixtures/ts-pkg test/fixtures/status test/fixtures/egg-app; do
  if [ -f "$d/package.json" ]; then
    (cd "$d" && npm install --no-save --no-audit --no-fund && npm install --no-save --no-audit --no-fund egg-cluster@1.24.0) || true
  fi
done
git checkout -- test/fixtures
npx egg-bin test test/start.test.js test/egg-scripts.test.js
if command -v syft >/dev/null 2>&1; then
  log "generating SBOM"
  syft dir:. -o cyclonedx-json=sbom.cdx.json
else
  log "syft not installed; SBOM step skipped"
fi
log "done"
