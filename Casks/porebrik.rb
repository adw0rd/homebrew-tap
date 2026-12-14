cask "porebrik" do
  version "2026.12.15.2"
  sha256 "0b8286d10a05fc63d0092040d0655d2da58d42dadfe9f6d72f676d8862b357eb"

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
      d485ca25300e97e184a0a7fe383e6e7896ba8463db8ad705d177e19cf48553fe
      a434b8b250f5119fd605e443ff012b80c4db9831f679c380329d1d075ac48273
      640657ee4b4c4ad1e749be652fabb9dbb66852d9a000589298ba9405466628fa
      b4843ac0126a8c2f8da8c4ab1f43db313bfbad565a0cebaea9d9eac6cd1d6a3e
      96c6fb520152bae48d8369af8f5c701b59bcbf74bb4ba1077de02e61057fcefa
      b2495658704bf6e16fba5c0b9b745e0689e45e198c4b434f521a679f6538fa23
      9d2b1e2cdf057fe439f0ca25a539196a7e2f21fa3084f8a1369226f7afa5cea2
      df7eb752973fc3601664fddb1a0a0f3fd5a7cb2d6c1283aa0fc4172cdb9c0380
      07aee61b7c12b91778b26d8cc618f4097dca6412f6d85163975837e397683e07
      1743e06e1f18a6fe1ef18963c5207a4e2b0efb6338ceddef4776b54b62994c27
      556b92b2c9acb0cdfcbcf2d652a6abe2e8522544ba9433151e46c833993f758f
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

    unless archive.sha256 == "cb61fd63b462ee77b062f7887da3efe471ba106d02a4ce19fc0231311eff7de2"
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
