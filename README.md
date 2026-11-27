# nemura0/tap

Homebrew casks for [NEMURA Stereometer](https://github.com/nemura0/nemura-stereometer), a
goniometer/vectorscope with correlation and balance meters for macOS.

```bash
brew install --cask nemura0/tap/stereometer          # the app (Apple Silicon, macOS 14.2+)
brew install --cask nemura0/tap/stereometer-plugins  # CLAP, VST3 and AU, in /Library/Audio/Plug-Ins
```

The app is signed but not notarized by Apple, so macOS blocks its first launch: open it once, then
click **Open Anyway** in System Settings › Privacy & Security, or run

```bash
xattr -dr com.apple.quarantine "/Applications/NEMURA Stereometer.app"
```

The casks print these steps after installing.

## How it stays current

`.github/workflows/update.yml` runs every six hours and on demand. It reads the latest published
release (drafts and pre-releases are skipped), downloads the `.dmg` and `.pkg`, checks each hash
against the release's `SHA256SUMS`, and commits the new version and hashes. The logic is
`scripts/update-casks.sh`, tested offline by `tests/update_casks_test.sh`.

## License

MIT, see [LICENSE](LICENSE).
