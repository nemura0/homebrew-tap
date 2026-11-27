cask "stereometer" do
  version "1.0.0"
  sha256 "c7bae72b7fd24a8a744fd7833d73cf46cbec4055bf4d5c6414cee47e8bc10339"

  url "https://github.com/nemura0/nemura-stereometer/releases/download/v#{version}/NEMURA-Stereometer-#{version}.dmg"
  name "NEMURA Stereometer"
  desc "Goniometer, vectorscope, correlation and balance meter"
  homepage "https://github.com/nemura0/nemura-stereometer"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "NEMURA Stereometer.app"

  zap trash: [
    "~/Library/Application Support/NEMURA/Stereometer",
    "~/Library/Preferences/dev.vicguerra.stereometer.plist",
    "~/Library/Saved Application State/dev.vicguerra.stereometer.savedState",
  ]

  caveats <<~EOS
    NEMURA Stereometer is signed but not notarized by Apple, so macOS blocks the first launch.
    Either open it once, then click Open Anyway in
      System Settings > Privacy & Security
    or remove the quarantine flag:
      xattr -dr com.apple.quarantine "#{appdir}/NEMURA Stereometer.app"

    To meter system audio, allow it when asked, or later under
      System Settings > Privacy & Security > Screen & System Audio Recording
      > System Audio Recording Only
    The audio is analyzed on this Mac and never recorded or sent anywhere.
  EOS
end
