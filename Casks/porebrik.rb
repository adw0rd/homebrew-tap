cask "porebrik" do
  version "2026.12.17"
  sha256 "10c85a1aa10b33218e3f5df2f2debb19b2aa18c72f98bf811892caa5b7f3a54f"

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
      989a48a32d30c3e1e686c4098dc3cd1233af9cfc41a289da86d99acbe65faec4
      02ae1757943acfe8033a2ebb3d928b6581469ce47922505a2690ad090e21951b
      0a0ede18c70c74de7feb19690976ab2a833ea8f24d93b3ab7ec15806ea697f2c
      bee7d6108abc55bb38b2b2147c3268b06892ed900a141691de5c53d7ed62db17
      aa355ba65faa72c46819912d614a8dfc2feb1dea2c0646a358e08df0e105a3d3
      d024f42b0b148846f131d3c4859d010b949381dfb51d782de6db785d6cc3924f
      89624f3fa0dfa66cf720c4a8881ddd318dc3100f891402569384b53cd865777a
      aa903d2caa2ec041fd17d85676cd1c510ce052db2b166dfa1d58cd2288fef5ee
      da0979aca700987ae342c608a4b70058181f6013256646b2db973326352dd9f6
      98102957fbaa2c60bf62ec43603b5f1f5ac1fcb7a79eba38a47e63350d7ecfac
      17e1862a66738aa9bd6c669376feb7331df9528571ce4b062fc5ca9fbe1a9eed
      77b811bdf372af5698adc333a35396d4e1a5ab82813e8d364ff8856df7425664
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

    unless archive.sha256 == "aa047ee2a75d88c8e948ecb3f38112acbcbe18de42194f8f09e4bea7e2b2878c"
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
