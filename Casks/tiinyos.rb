cask "tiinyos" do
  arch arm: "arm64", intel: "amd64"

  version "1.1.6"
  sha256 arm:   "cdddb4ae2cad618c9ce59bf3180118d619a61f3ec4813ea39d4ed289c7d3472b",
         intel: "4d31a6244a7a963a46d1447a189951d247e3357fba43ac78cbf5daf80477817b"

  on_arm do
    depends_on macos: :sequoia
  end
  on_intel do
    depends_on macos: :ventura
  end

  url "https://files.tiinycdn.com/update/blobs/tiinyos-#{version}-macos-#{arch}.pkg"
  name "TiinyOS"
  desc "Desktop client for the Tiiny Pocket AI computer"
  homepage "https://help.tiiny.ai/#/account"

  livecheck do
    url "https://help.tiiny.ai/docs-data.js"
    regex(%r{https://files\.tiinycdn\.com/update/blobs/tiinyos-(\d+(?:\.\d+)+)-macos-(arm64|amd64)\.pkg\)}i)
    strategy :page_match do |page, regex|
      # The Updates page ships its release notes as Markdown in a JavaScript bundle.
      updates = JSON.parse(page.strip.delete_prefix("window.DOC_CONTENT = ").delete_suffix(";")).fetch("updates")
      download_row = updates.each_line.find { |line| line.start_with?("**Download**:") }
      versions = download_row.to_s.scan(regex).to_h { |version, arch| [arch, version] }
      versions["arm64"] if versions["arm64"] == versions["amd64"]
    end
  end

  auto_updates true

  pkg "tiinyos-#{version}-macos-#{arch}.pkg"

  uninstall launchctl: "ai.tiiny.pcsvr",
            quit:      "com.tiinyai.TiinyOS",
            pkgutil:   [
              "com.tiinyai.TiinyOS",
              "team.tiiny.pcsvr",
            ],
            delete:    [
              "/Library/LaunchDaemons/ai.tiiny.pcsvr.plist",
              "/usr/local/bin/tiiny_svr",
            ]
end
