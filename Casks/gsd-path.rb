cask "gsd-path" do
  arch arm: "aarch64", intel: "x64"

  version "0.1.4"
  sha256 arm:   "87809db8632eb9d10fb3e045d674dc59aaff9f421ea3304647951c6d2f2de5e4",
         intel: "c2c2935de0c766cc2ca2ce0335252a7ef76668a7674ecb82104b98b34c64f46b"

  url "https://github.com/open-gsd/gsd-path/releases/download/app-v#{version}/OpenGSD.Path_#{version}_#{arch}.dmg"
  name "OpenGSD Path"
  desc "Desktop dashboard for the GSD Path AI agent workflow"
  homepage "https://github.com/open-gsd/gsd-path"

  livecheck do
    url :url
    regex(/^app-v(\d+(?:\.\d+)+)$/i)
    strategy :github_releases do |json, regex|
      release_arches = %w[aarch64 x64]
      json.filter_map do |release|
        next if release["draft"]

        # Upstream publishes desktop app builds as prereleases.
        match = release["tag_name"]&.match(regex)
        next if match.blank?

        release_version = match[1]
        next unless release_arches.all? do |release_arch|
          release["assets"]&.any? do |asset|
            asset["name"] == "OpenGSD.Path_#{release_version}_#{release_arch}.dmg"
          end
        end

        release_version
      end
    end
  end

  auto_updates true
  depends_on :macos

  app "OpenGSD Path.app"

  zap :not_required
end
