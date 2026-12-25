cask "sgbh" do
  version "0.2.137"

  on_arm do
    sha256 "91e4662fff9bb3d301bd6036ba4e8295ea5bdc5aeb8c37afe03977db991270a0"

    url "https://github.com/gythialy/sgbh/releases/download/v#{version}/SGBH-darwin-arm64.zip", header: "Authorization: Bearer #{ENV.fetch('HOMEBREW_GITHUB_API_TOKEN', '')}"
  end

  name "SGBH"
  desc "Desktop shell for the SGBH web game"
  homepage "https://github.com/gythialy/sgbh"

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
    SGBH is distributed from a private repository. The download needs a token
    with read access to gythialy/sgbh in HOMEBREW_GITHUB_API_TOKEN, for example
    export HOMEBREW_GITHUB_API_TOKEN=$(gh auth token).
    SGBH is ad-hoc signed, not notarized; this cask clears the download quarantine.
  EOS
end
