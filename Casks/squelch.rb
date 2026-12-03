cask "squelch" do
  version "1.4"
  sha256 "e65ba3b34adae96ec233e3152bb1e1aa595c4ee8f6d06369657de5b10abbec97"

  url "https://github.com/ForITLLC/MeetingSquelch/releases/download/v#{version}/Squelch.dmg"
  name "Squelch"
  desc "Global shortcut for call mute on Mac"
  homepage "https://squelch.forit.io/"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :sonoma

  app "Squelch.app"

  uninstall quit: "io.forit.squelch"

  caveats "Squelch requires macOS 14.2 or later and Accessibility permission."
end
