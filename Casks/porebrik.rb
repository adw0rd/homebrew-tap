cask "porebrik" do
  version "2026.12.15.4"
  sha256 "abf7d73039037070943e2a5192932aff9b7edd14159ac03f2cdc4868fa7865a2"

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
      e387ee2ec6d441b20bcabe0ff074bbe5525c8d12a302d4ac6f9354bb5ffd6eb6
      7d6ba1f8f5daef06775778c06f8d19af1fc35170220dd37eefd6cf0da1c418a1
      cf5f6cabc4b491478faf145e6d6020843d58196be0d0648453f3df7e1cde83f8
      fa4717d568a802714fa97245eca48c76026736f9f1e5217b16c35dfdd2e6b4d6
      eecb99d4e9fccba287228941063dcaade2124827cadad1468f081498701195bf
      89b7ccece75573d1707d1b613b1fbc4d8d5e84db968ce1b75eb82218444148cd
      816c3e406bd8647a40d665bf3d1e3ca64ddc688c14aa37c1e99be17bf7fef586
      9e3030348cd43e78a77b786476cb4b2373c6c7c7eafedfd8341f2ff16d584fed
      2f693cc0268442b11d02c650bf8c9572af642249d9927c999e4ffdeb860bdf9c
      8bf43bbffa3b91b6b61a6e5f259902401179dc106e278e40b03f349ee7d09a33
      6ad8d6698670c1b1085c26f9bf46a423a49d3925422be06f7c1eb0ac5107b2b2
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

    unless archive.sha256 == "77f2a46c5d3e1e38f0a333a93e347e23f6e39be8692cddd8a7c10e8ef177ea18"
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
