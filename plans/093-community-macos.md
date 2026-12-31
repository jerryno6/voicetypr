# Community build for personal use on macOS

1. Isolate the personal build with Cargo feature community, a dedicated bundle ID and a separate app name. Disable production updates and analytics.
2. Provide local access without starting a trial, reading paid credentials or contacting licensing services. Preserve provider authentication, permissions and default build behavior.
3. Remove account, purchase and trial prompts from the Community UI. Keep first-run microphone, accessibility and model setup.
4. Test both build modes, review the changes and build an ad-hoc signed macOS app. Check its identity and launch. Leave microphone, hotkey and paste checks for the owner.

## Rebuild and sync

Keep main identical to ideaplexa/main. Run these in the community worktree
after committing local changes. Resolve any conflict in favor of new upstream
behavior for normal builds and retain the Community-specific hooks.

```sh
git fetch https://github.com/ideaplexa/voicetypr.git main
git merge FETCH_HEAD
pnpm install --frozen-lockfile
bash scripts/build-community-macos.sh
```

The script builds in `src-tauri/target/release/bundle/macos/` and copies the verified app to `/Applications/Voicetypr Community.app`. Quit the app before updating.
Its separate identifier keeps automatic production updates off. Keep that
identifier stable when rebuilding. The app is signed locally for testing.

## Merge checklist

Search for `Community build for personal use` with `git grep`. Keep these hooks small.

- The script selects the Cargo feature, Vite flag and unique bundle identifier together. Keep the exact ID in sync with the reset directory allowlist.
- Rust supplies in-memory access at the shared status check and skips account, trial and purchase operations. Keep microphone and model permissions and cloud provider credentials intact.
- The UI keeps permissions and model selection, then goes straight to completion. Check the sidebar, settings, macOS Help menu and tray after upstream UI changes.
- Run `pnpm exec vitest run src/components/Community.test.tsx` and, in src-tauri, `cargo test --lib --features community community_` and `cargo test --lib commands::license::`.
- Launch the rebuilt app. Check that local dictation works after relaunch with the network disconnected and a model already installed. Confirm the shortcut pastes into TextEdit.
