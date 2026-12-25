cask "ex-desktop" do
  version "7.5.4.1"

  on_arm do
    sha256 "1699e60ac1935aa57c2ed53bf2c137a6323555ffce80cbdca840aab83f374001"

    url "https://github.com/metawka/exDesktop/releases/download/v#{version}/exDesktop-macos-arm64.#{version}.dmg"
  end
  on_intel do
    sha256 "f17a766b86f2dcde8b477b2de2985789cf675755e950b21f03a2bac171e6f8e4"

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
