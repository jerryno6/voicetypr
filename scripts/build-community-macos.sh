#!/usr/bin/env bash
# Community build for personal use. Keep UI, local access and app data isolated.
set -euo pipefail
cd "$(dirname "$0")/.."

unset POSTHOG_PROJECT_TOKEN
export VITE_COMMUNITY=1
# Community build for personal use. A distinct identifier also disables upstream updates.
config='{"productName":"Voicetypr Community","identifier":"io.github.jerryno6.voicetypr.community"}'
pnpm tauri build --features community --config "$config" --bundles app
