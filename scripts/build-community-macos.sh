#!/usr/bin/env bash
# Community build for personal use. Keep UI, local access and app data isolated.
set -euo pipefail
cd "$(dirname "$0")/.."

unset POSTHOG_PROJECT_TOKEN
export VITE_COMMUNITY=1
# Community build for personal use. A distinct identifier also disables upstream updates.
config='{"productName":"Voicetypr Community","identifier":"io.github.jerryno6.voicetypr.community"}'
pnpm tauri build --features community --config "$config" --bundles app

# Community build for personal use. Install only a verified, complete bundle.
name="Voicetypr Community.app"
bundle="src-tauri/target/release/bundle/macos/$name"
app="/Applications/$name"
codesign --verify --deep --strict "$bundle"
if [[ -e "$app" || -L "$app" ]]; then
  [[ ! -L "$app" && "$(plutil -extract CFBundleIdentifier raw "$app/Contents/Info.plist")" == io.github.jerryno6.voicetypr.community ]] || {
    echo "Unexpected app at $app. Installation skipped." >&2
    exit 1
  }
  if diff -qr "$bundle" "$app" >/dev/null; then
    echo "Already installed at $app"
    exit 0
  fi
  if pgrep -fx "$app/Contents/MacOS/voicetypr" >/dev/null; then
    echo "Quit Voicetypr Community and rerun this script to install the new build." >&2
    exit 1
  fi
fi

stage=$(mktemp -d /Applications/.voicetypr.XXXXXX)
trap 'rmdir "$stage" 2>/dev/null || /usr/bin/trash "$stage"' EXIT
ditto "$bundle" "$stage/new.app"
codesign --verify --deep --strict "$stage/new.app"
if [[ -d "$app" ]]; then
  mv "$app" "$stage/previous.app"
fi
if ! mv "$stage/new.app" "$app"; then
  [[ ! -d "$stage/previous.app" ]] || mv "$stage/previous.app" "$app"
  exit 1
fi
echo "Installed $app"
