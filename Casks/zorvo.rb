cask "zorvo" do
  version "0.30.0"
  sha256 "dff5fbaf80cf4c37e81c7faa347464fc4f11cfc210be893d9720b6b1cea81974"

  url "https://github.com/zakyirsyaad/zorvo/releases/download/v#{version}/Zorvo_#{version}_universal.dmg"
  name "Zorvo"
  desc "Desktop app for Claude Code, Codex, Qwen Code and other ACP coding agents"
  homepage "https://ai.zorvolabs.xyz/"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on :macos

  app "Zorvo.app"

  zap trash: [
    "~/Library/Application Support/xyz.zorvo.desktop",
    "~/Library/Caches/xyz.zorvo.desktop",
    "~/Library/Preferences/xyz.zorvo.desktop.plist",
    "~/Library/WebKit/xyz.zorvo.desktop",
  ]
end
