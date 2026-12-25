#!/usr/bin/env python3
"""Refresh the configured casks from their latest GitHub releases.

casks.toml holds each cask's repository, release channel, asset names and
metadata. The GitHub release API already carries a sha256 digest for each
asset, so the common path needs no download.
"""

from __future__ import annotations

import hashlib
import json
import os
import sys
import tomllib
import urllib.error
import urllib.request
from pathlib import Path

API = "https://api.github.com"
ROOT = Path(__file__).resolve().parent.parent
CASKS = ROOT / "Casks"
TOKEN = os.environ.get("GITHUB_TOKEN", "")


def token_for(cask: dict | None = None) -> str:
    if cask:
        env_name = cask.get("token_env")
        if env_name and os.environ.get(env_name):
            return os.environ[env_name]
    return TOKEN


def fetch(url: str, token: str = "") -> bytes:
    request = urllib.request.Request(url, headers={"User-Agent": "fermata-tap"})
    if token:
        request.add_header("Authorization", f"Bearer {token}")
    with urllib.request.urlopen(request, timeout=120) as response:
        return response.read()


def latest(repo: str, token: str = "") -> dict | None:
    try:
        return json.loads(fetch(f"{API}/repos/{repo}/releases/latest", token))
    except urllib.error.HTTPError as error:
        if error.code == 404:
            return None
        raise


def latest_prerelease(repo: str, token: str = "") -> dict | None:
    try:
        releases = json.loads(fetch(f"{API}/repos/{repo}/releases?per_page=30", token))
    except urllib.error.HTTPError as error:
        if error.code == 404:
            return None
        raise
    return next(
        (r for r in releases if r.get("prerelease") and not r.get("draft")), None
    )


def version_of(release: dict, prefix: str = "v") -> str:
    tag = release["tag_name"]
    return tag.removeprefix(prefix) if prefix else tag


def digest(asset_item: dict, token: str = "") -> str:
    value = (asset_item.get("digest") or "").strip()
    if value.startswith("sha256:"):
        return value.removeprefix("sha256:")
    data = fetch(asset_item["browser_download_url"], token)
    return hashlib.sha256(data).hexdigest()


def asset(release: dict, name: str) -> dict | None:
    return next((a for a in release.get("assets", []) if a["name"] == name), None)


def write(path: Path, text: str) -> bool:
    if path.exists() and path.read_text() == text:
        return False
    path.write_text(text)
    return True


def ruby_url(template: str) -> str:
    return template.replace("{version}", "#{version}")


GITHUB_PRIVATE_RELEASE_STRATEGY = """\
require "download_strategy"
require "utils/github"

# Downloads a release asset from a private GitHub repository. The release asset
# URL on github.com only works for public repositories, so the asset's API URL
# is looked up with Homebrew's GitHub credentials (gh CLI, config or
# HOMEBREW_GITHUB_API_TOKEN) and fetched with Accept: application/octet-stream.
class GitHubPrivateReleaseDownloadStrategy < CurlDownloadStrategy
  def fetch(timeout: nil)
    match = url.match(%r{\\Ahttps://github\\.com/([^/]+)/([^/]+)/releases/download/([^/]+)/(.+)\\z})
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
end"""


def url_line(url: str, private_release: bool) -> str:
    line = f'    url "{ruby_url(url)}"'
    if private_release:
        return f"{line}, using: GitHubPrivateReleaseDownloadStrategy"
    return line


def render(cask: dict, release: dict) -> str | None:
    token = cask["token"]
    auth = token_for(cask)
    version = version_of(release, cask.get("tag_prefix", "v"))
    assets = cask["asset"]
    urls = cask["url"]
    private_release = bool(cask.get("private_github_release"))
    configured = (
        ["universal"]
        if "universal" in assets
        else [key for key in ("arm", "intel") if key in assets]
    )
    if not configured:
        raise SystemExit(f"{token}: no assets configured")
    names = {key: assets[key].format(version=version) for key in configured}
    checksums = {}
    for key in configured:
        item = asset(release, names[key])
        if item is not None:
            checksums[key] = digest(item, auth)
    if not checksums:
        if cask.get("on_missing_asset") == "skip":
            return None
        raise SystemExit(f"{token} {version} is missing {', '.join(names.values())}")
    keys = [key for key in configured if key in checksums]

    lines = [f'cask "{token}" do', f'  version "{version}"']
    if keys == ["universal"]:
        lines += [
            f'  sha256 "{checksums["universal"]}"',
            "",
            url_line(urls["universal"], private_release),
        ]
    else:
        lines.append("")
        for key in keys:
            lines += [
                f"  on_{key} do",
                f'    sha256 "{checksums[key]}"',
                "",
                url_line(urls[key], private_release),
                "  end",
            ]
        lines.append("")

    lines += [
        f'  name "{cask["name"]}"',
        f'  desc "{cask["desc"]}"',
        f'  homepage "{cask["homepage"]}"',
        "",
    ]
    if cask.get("auto_updates"):
        lines.append("  auto_updates true")
    if cask.get("conflicts_with"):
        lines.append(f'  conflicts_with cask: "{cask["conflicts_with"]}"')
    lines += [f"  depends_on {cask['depends_on']}", "", f'  app "{cask["app"]}"', ""]
    if cask.get("clear_quarantine"):
        lines += [
            "  postflight_steps do",
            '    run "/usr/bin/xattr",',
            f'        args:         ["-dr", "com.apple.quarantine", "{{{{appdir}}}}/{cask["app"]}"],',
            "        must_succeed: false",
            "  end",
            "",
        ]
    lines += ["  zap trash: ["]
    lines += [f'    "{path}",' for path in cask["zap"]]
    lines += ["  ]", "", "  caveats <<~EOS"]
    lines += [f"    {line}" for line in cask["caveats"]]
    lines += ["  EOS", "end", ""]
    text = "\n".join(lines)
    if private_release:
        text = f"{GITHUB_PRIVATE_RELEASE_STRATEGY}\n\n{text}"
    return text


def release_for(cask: dict) -> dict | None:
    token = token_for(cask)
    if cask.get("channel") == "prerelease":
        return latest_prerelease(cask["repo"], token)
    return latest(cask["repo"], token)


def main() -> int:
    CASKS.mkdir(exist_ok=True)
    with (ROOT / "casks.toml").open("rb") as config_file:
        casks = tomllib.load(config_file)["cask"]

    changed = []
    for cask in casks:
        token = cask["token"]
        channel = cask.get("channel", "latest")
        release = release_for(cask)
        if release is None:
            if cask.get("required"):
                raise SystemExit(f"{token} has no {channel} release")
            print(f"{token}: no {channel} release yet, leaving the cask alone")
            continue
        cask_text = render(cask, release)
        if cask_text is None:
            print(f"{token}: release is missing a macOS asset, leaving the cask alone")
            continue
        if write(CASKS / f"{token}.rb", cask_text):
            changed.append(token)

    print("updated: " + (", ".join(changed) if changed else "nothing"))
    return 0


if __name__ == "__main__":
    sys.exit(main())
