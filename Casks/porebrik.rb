cask "porebrik" do
  version "2027.01.01"
  sha256 "0d9133c6e86533f52a3ecd5650aaeb303fab191d7f19d03b8871d4292335b288"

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
      c044cda1cef43a254b00da0514b1c5d0cf986979adacd965f61e92ea84bc5b21
      e0742bf3c68858cb4500a1df99b5ef2d032447c26676b7b8fd4be175720bb1cb
      ee02111c16b264de8907fb575f0350a544a458070a47f05bf12ec661eed67113
      cdd1b5a012b7dd23bbd239a99ccaa745458cee43ad5b2b7f64833eff6a1ab1de
      647ea1dce7e00a1715033ec76e0d1293c809251b912009fed9bdfe936318fe99
      3684f0ea0cf61288fef79f436fee513eff9779d802a6587fa0b348d69ed650d0
      ffbdec7e54977c1269b5cf63e6c2c2e99034a74bef6b1bc857f52d82a410b04b
      d3671db4a841e39526fdf1390ae3e8172ff995bcfbf9c0ad5c566f20038059dd
      bcee800d0a9670974b973cc0355547dbf80f9de4afff6e1a881ef043a5349b98
      7feae26b34e9e97406fc01137647342bc6f1832d945a1e1ad32be8b403d511c3
      3e67eeb77284deba0ce2f23da35cbe9de61ad4f3ace0e8e458b11d7c22524a97
      4b41b0b1a4eba7daa3673246d03f0793cebe00995d3f4e01365f4a0a06feac01
      665d3eea86f724fe3c39a1046d844db371849cbc50436f5512b2cfae8f1f3d09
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

    unless archive.sha256 == "5eeadc774a764b9f1d456d5cd66b8bb0a8d0af2f48dd315eaacd792d4659ba58"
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
