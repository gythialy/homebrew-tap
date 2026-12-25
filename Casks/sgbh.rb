require "download_strategy"
require "utils/github"

# Downloads a release asset from a private GitHub repository. The release asset
# URL on github.com only works for public repositories, so the asset's API URL
# is looked up with Homebrew's GitHub credentials (gh CLI, config or
# HOMEBREW_GITHUB_API_TOKEN) and fetched with Accept: application/octet-stream.
class GitHubPrivateReleaseDownloadStrategy < CurlDownloadStrategy
  def fetch(timeout: nil)
    match = url.match(%r{\Ahttps://github\.com/([^/]+)/([^/]+)/releases/download/([^/]+)/(.+)\z})
    if match
      owner, repo, tag, filename = match.captures
      asset = GitHub.get_release(owner, repo, tag).fetch("assets").find { |a| a["name"] == filename }
      raise CurlDownloadStrategyError.new(url, "no asset #{filename} in #{owner}/#{repo} #{tag}") if asset.nil?

      @url = asset.fetch("url")
      @meta = meta.merge(headers: [
        "Accept: application/octet-stream",
        "Authorization: bearer #{GitHub::API.credentials}",
      ])
    end
    super
  end
end

cask "sgbh" do
  version "0.2.137"

  on_arm do
    sha256 "91e4662fff9bb3d301bd6036ba4e8295ea5bdc5aeb8c37afe03977db991270a0"

    url "https://github.com/gythialy/sgbh/releases/download/v#{version}/SGBH-darwin-arm64.zip", using: GitHubPrivateReleaseDownloadStrategy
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
    SGBH is distributed from a private repository. Homebrew downloads it with
    your GitHub credentials (gh CLI login, keychain or HOMEBREW_GITHUB_API_TOKEN).
    SGBH is ad-hoc signed, not notarized; this cask clears the download quarantine.
  EOS
end
