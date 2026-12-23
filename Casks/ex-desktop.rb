cask "ex-desktop" do
  version "7.5.3.3"

  on_arm do
    sha256 "05f15bd610f72150a14ca2409e7e4b266c0d3b22001f395cf5ca538215d78a0f"

    url "https://github.com/metawka/exDesktop/releases/download/v#{version}/exDesktop-macos-arm64.#{version}.dmg"
  end
  on_intel do
    sha256 "4c0e3e9c1f9f19cdfc4c45feab96b5690d518b53908009c0c92afb17da732595"

    url "https://github.com/metawka/exDesktop/releases/download/v#{version}/exDesktop-macos-x64.#{version}.dmg"
  end

  name "exDesktop"
  desc "Telegram Desktop client with extended customisation"
  homepage "https://github.com/metawka/exDesktop"

  auto_updates true
  conflicts_with cask: "ex-desktop@beta"
  depends_on :macos

  app "exDesktop.app"

  postflight_steps do
    run "/usr/bin/xattr",
        args:         ["-dr", "com.apple.quarantine", "{{appdir}}/exDesktop.app"],
        must_succeed: false
  end

  zap trash: [
    "~/Library/Application Support/exDesktop",
    "~/Library/Preferences/com.tdesktop.Telegram.plist",
    "~/Library/Saved Application State/com.tdesktop.Telegram.savedState",
  ]

  caveats <<~EOS
    exDesktop is built and signed by its upstream project, not by Homebrew.
    This cask clears the download quarantine; if macOS still blocks it,
    right-click the app and choose Open.
  EOS
end
