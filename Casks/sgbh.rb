cask "sgbh" do
  version "1.0.12"

  on_arm do
    sha256 "723a9abcfa78d1c57c6d4ab524ba6a49841372d7d55f8780a2e98b8c02fdb846"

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
