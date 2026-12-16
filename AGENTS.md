# Agent Notes — WaitPaste

- **GitHub account:** Always use `bobber205` (`gh auth switch -u bobber205`) when pushing, creating PRs, or publishing releases, then switch back to `alexanderwait`.
- **Release versioning (required on every release):**
  1. Bump `CFBundleShortVersionString` (semver, e.g. `0.1.0` → `0.2.0`) and increment `CFBundleVersion` in `build.sh` before building.
  2. Commit and push to `main`.
  3. Run `./package-dmg.sh` to build `dist/WaitPaste.dmg` stamped with the new version and git SHA.
  4. Tag `v<version>`, push the tag, and publish a GitHub Release with `dist/WaitPaste.dmg` attached so in-app **Check for Updates…** detects the new version.
  5. Update `version` and `sha256` in `~/personal/wait-projects/homebrew-tap/Casks/wait-paste.rb` and push to `bobber205/homebrew-tap`.
