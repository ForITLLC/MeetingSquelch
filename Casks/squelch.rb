cask "squelch" do
  version "1.3"
  sha256 "127cede24f6707e15c85cce2233041b52ecefc297b27ca6be5fdc23788c78310"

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
