cask "ex-desktop" do
  version "7.5.3.1"

  on_arm do
    sha256 "2ee86075d13f218351c1ff1a5c37d3b2c69da43247528255f778192d9834d293"

    url "https://github.com/metawka/exDesktop/releases/download/v#{version}/exDesktop-macos-arm64.#{version}.dmg"
  end
  on_intel do
    sha256 "1a6ba59890016aa62fd1dc7022a8264d5e508d5e7d853eb2003f9d6b7dcb8df8"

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
