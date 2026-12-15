cask "porebrik" do
  version "2026.12.15.3"
  sha256 "6f79bc1ce975be939f9962418a768dfd76dd82f1bdbb85ae992e73ca2aaf788d"

  url "https://github.com/adw0rd/homebrew-tap/releases/download/porebrik-v#{version}/porebrik-mac.zip.001"
  name "Поребрик"
  name "Porebrik"
  desc "Экшен в открытом мире Санкт-Петербурга от третьего лица"
  homepage "https://adw0rd.itch.io/porebrik"

  depends_on macos: :ventura
  container type: :naked

  # GitHub hosts the same Universal ZIP as itch.io in independently verified parts.
  # Use Homebrew’s cache so a dropped connection only costs one part.
  preflight do
    require "resource"

    checksums = %w[
      acc4c5bb88df633814dfd40fb785298658aaa49c0c50331875d234ea53e9cc87
      984439e8f5ffe2f0902db7e1c4a3cdf98b57b87b995afaafc06664fe0f9e8f71
      f706a672b4a7674a3d80d6bef9b0b20fa66831f34ddf722c91957cac15cffbab
      49ebc61710cd25e5006ae12e7f701082aea31631e3f3bfc8dba9d50ddb3249ac
      c350a325f0382d28e3f1f82928375feb083ec503ade79a800bdf8328d7e7dff9
      e650177bd269b0475a719b9f794ea144474d54ad156432ef6767b106d9c00204
      deb1452f10b13c242443fdb8c8460bb28e5ca1ec59312d1a13326929526ca3ba
      ace6e15fde239a07edbfce1b21f6213026981aee07b74e8c1bf84ddfd4446946
      0ad25463d4959dd8aa6fbc7ef03e190ad4dc53406b9806846aa3de7a3680b32f
      c5b1455324f807200ba68e896d8291297412a927b64c8ca51e08ac59ece5ed93
      2b6444f3f0fe3eab1a663c2cde92681fc209cd9dcfcb0c2b9dd1102299bca520
    ]
    first = staged_path/"porebrik-mac.zip.001"
    archive = staged_path/"porebrik-mac.zip"
    archive.open("wb") do |zip|
      IO.copy_stream(first, zip)
      checksums.each.with_index(2) do |sha, index|
        suffix = format("%03d", index)
        part = ::Resource.new("porebrik-mac.zip.#{suffix}")
        part.url cask.url.to_s.sub(/001\z/, suffix)
        part.version version.to_s
        part.sha256 sha
        IO.copy_stream(part.fetch, zip)
      end
    end

    unless archive.sha256 == "9077ff55feb64b2d67427b94ae9824b2a08eba2effc2202a8c2009bc703cb159"
      raise "Porebrik ZIP checksum mismatch"
    end

    system_command "/usr/bin/ditto", args: ["-x", "-k", archive, staged_path]
    archive.unlink
    first.unlink
  end

  app "porebrik.app", target: "Поребрик.app"

  postflight do
    system_command "/usr/bin/xattr",
                   args: ["-dr", "com.apple.quarantine", "#{appdir}/Поребрик.app"],
                   sudo: false
  end

  zap trash: [
    "~/Library/Application Support/Godot/app_userdata/Поребрик",
    "~/Library/Saved Application State/com.adw0rd.porebrik.savedState",
  ]
end
