cask "popup" do
  version "v2.0.1,ad74f50f3e84adb9520c82b340a21ce34c27133c"
  sha256 "5efdaadfa323fbb3de7fcb5d71c2d72cc72b3d6f058774c090c55b611a9b9d0c"

  url "https://raw.githubusercontent.com/cshen/Popup_macOS/#{version.csv.second}/Popup.dmg",
      verified: "raw.githubusercontent.com/cshen/Popup_macOS/"
  name "Popup"
  desc "Context-aware floating menu for selected text"
  homepage "https://github.com/cshen/Popup_macOS"

  depends_on macos: ">= :ventura"

  app "Popup.app"
  binary "#{appdir}/Popup.app/Contents/MacOS/popext"

  postflight do
    system_command "/usr/bin/xattr",
                   args: ["-r", "-d", "com.apple.quarantine", "#{appdir}/Popup.app"]
  end

  caveats do
    <<~EOS
      Popup needs Accessibility permission to detect text selections in other apps.
      Grant it in System Settings > Privacy & Security > Accessibility after launch.
    EOS
  end

  zap trash: [
    "~/.config/Popup",
    "~/Library/Application Support/Popup",
    "~/Library/Preferences/com.example.Popup.plist",
  ]
end
