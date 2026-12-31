cask "sgbh" do
  version "1.0.11"

  on_arm do
    sha256 "e061aeb450b9be7a84fb27cf2749e97068e269cceea92a773c689080c443f49d"

    url "https://github.com/gythialy/sgbh-helper/releases/download/v#{version}/SGBH-darwin-arm64.zip"
  end

  name "SGBH"
  desc "Desktop shell for the SGBH web game"
  homepage "https://github.com/gythialy/sgbh-helper"

  depends_on :macos

  app "SGBH.app"

  postflight_steps do
    run "/usr/bin/xattr",
        args:         ["-dr", "com.apple.quarantine", "{{appdir}}/SGBH.app"],
        must_succeed: false
  end

  zap trash: [
    "~/Library/Application Support/SGBH",
    "~/Library/Caches/com.sgbh.desktop",
    "~/Library/Preferences/com.sgbh.desktop.plist",
    "~/Library/Saved Application State/com.sgbh.desktop.savedState",
    "~/Library/WebKit/com.sgbh.desktop",
  ]

  caveats <<~EOS
    SGBH is distributed from the public repository gythialy/sgbh-helper.
    SGBH is ad-hoc signed, not notarized; this cask clears the download quarantine.
  EOS
end
