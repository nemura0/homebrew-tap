cask "stereometer-plugins" do
  version "1.0.0"
  sha256 "bdf25b9df2f959d8cdc2deb5dde66d696088083266723dd02ce3141c75a266d0"

  url "https://github.com/nemura0/nemura-stereometer/releases/download/v#{version}/NEMURA-Stereometer-Plugins-#{version}.pkg"
  name "NEMURA Stereometer Plug-ins"
  desc "Stereometer plugin (CLAP, VST3, Audio Unit) that can send audio to the app"
  homepage "https://github.com/nemura0/nemura-stereometer"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :sonoma

  pkg "NEMURA-Stereometer-Plugins-#{version}.pkg"

  uninstall pkgutil: [
              "dev.vicguerra.stereometer.plugin.pkg.au",
              "dev.vicguerra.stereometer.plugin.pkg.clap",
              "dev.vicguerra.stereometer.plugin.pkg.vst3",
            ],
            delete:  [
              "/Library/Audio/Plug-Ins/CLAP/NEMURA Stereometer.clap",
              "/Library/Audio/Plug-Ins/Components/NEMURA Stereometer.component",
              "/Library/Audio/Plug-Ins/VST3/NEMURA Stereometer.vst3",
            ]

  zap trash: "~/Library/Application Support/NEMURA/Stereometer"

  caveats <<~EOS
    The CLAP, VST3 and Audio Unit plugins are installed for all users in
      /Library/Audio/Plug-Ins
    Rescan plugins in your DAW. For Audio Units the installer already refreshed macOS's list;
    if a host still misses it, run: killall -9 AudioComponentRegistrar

    The plugins are signed but not notarized by Apple. Hosts load them normally once installed.
  EOS
end
