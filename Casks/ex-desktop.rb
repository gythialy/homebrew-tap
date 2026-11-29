cask "ex-desktop" do
  version "7.4.4.3"

  on_arm do
    sha256 "26b421a97d568ae5b00d3f0a64826462fb9b49ab71106825e08e714a9b4c52c7"

    url "https://github.com/metawka/exDesktop/releases/download/v#{version}/exDesktop-macos-arm64.#{version}.dmg"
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
    exDesktop is built and signed by its upstream project, not by Homebrew or
    Fermata. This cask clears the download quarantine; if macOS still blocks
    it, right-click the app and choose Open.
  EOS
end
