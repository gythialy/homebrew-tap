# gythialy/tap

A personal Homebrew tap for the apps I use on macOS. It is not meant to cover
every piece of software; more apps may be added over time.

```sh
brew tap gythialy/tap
brew trust --tap gythialy/tap
brew install --cask fermata
brew install --cask ex-desktop        # stable
brew install --cask ex-desktop@beta   # upstream pre-release channel
brew install --cask sgbh               # private repo; needs a token, see below
```

## Current casks

The supported casks are listed in
[docs/supported-casks.md](https://github.com/gythialy/homebrew-tap/blob/main/docs/supported-casks.md).

## First launch

These apps are outside the Mac App Store. Fermata is ad-hoc signed and not
notarized; exDesktop is signed by its upstream project. The casks clear the
download quarantine in a `postflight_steps` step. If macOS still blocks an
app, right-click it in Applications and choose **Open**, or allow it in
**System Settings → Privacy & Security**.

## Uninstall

```sh
brew uninstall --cask fermata ex-desktop        # keep settings and data
brew uninstall --cask --zap fermata ex-desktop  # also delete the leftovers
brew untap gythialy/tap
```

## License

The casks are metadata. Fermata is MIT; exDesktop is GPL-3.0 and is distributed
by its own project.

## Private casks

`sgbh` is released from a private repository. GitHub's `/releases/download/...`
URL returns 404 for private repositories, so the cask uses a small custom
download strategy (`GitHubPrivateReleaseDownloadStrategy`) that looks up the
asset through the GitHub API with Homebrew's own GitHub credentials (macOS
keychain, `gh` CLI login, or `HOMEBREW_GITHUB_API_TOKEN`) and downloads it with
`Accept: application/octet-stream`:

```sh
gh auth login                     # or export HOMEBREW_GITHUB_API_TOKEN=...
brew fetch --cask sgbh
```

The scheduled update workflow reads the private release with the `SGBH_TOKEN`
secret.

## Updates

A scheduled workflow runs every two hours and on demand. It reads the latest
stable release of each upstream, takes the release asset's SHA-256 digest,
rewrites the matching cask, and pushes the change to `main`. There is no manual
bump.

Each cask is versioned from its configured release tag. `ex-desktop@beta`
tracks the newest non-draft pre-release; when upstream has none, the workflow
leaves that cask untouched.

Upgrade them with:

```sh
brew upgrade --cask fermata
brew upgrade --cask --greedy-auto-updates ex-desktop ex-desktop@beta
```

Both exDesktop casks set `auto_updates true` because the app ships its own
updater, so `brew upgrade` skips them by default; `--greedy-auto-updates`
forces a brew-managed reinstall when you want the tap's build instead.

## Cask API

The casks track the Cask DSL of the latest Homebrew release: `depends_on macos:
:ventura` instead of the deprecated `depends_on macos: ">= :ventura"` string
form, and declarative `postflight_steps` blocks with `run` steps instead of the
deprecated Ruby `postflight` blocks. `scripts/update.py` renders every cask, so
a Homebrew DSL change has to be made there and in `Casks/` together. Release
sources and per-app metadata live in
[`casks.toml`](https://github.com/gythialy/homebrew-tap/blob/main/casks.toml);
adding an app needs a config entry there and a row in
[docs/supported-casks.md](https://github.com/gythialy/homebrew-tap/blob/main/docs/supported-casks.md).
