cask "porebrik" do
  version "2026.12.16.3"
  sha256 "f03e5e192713749b61a386039534f36bbaf39765a44ee41fdd5bc5414d8f9600"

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
      38075f8cee8557624e2e8f449ac83af08868d686ff68e4510ab20c03c6532d1b
      1df7fba88973a0189ecebbc34eaa545f46cba35530162ea23c64f8ae70f51a01
      d01161d4c5aa70033ac5183a9f27ae94f4de8888a3055c8def6398daddc79b61
      2a5207d7bb6bc5350bd650883b9131eb2e496326cf7dde94425bb83e594f6383
      cb36bb79248937ae86f8646029459fc747b54ea40aa2f175a6ff833763c5eadc
      342d815d5a2da597dcb07549bf3455c19574d61a0dd55b045b08b746ff10e875
      77cef32d8915fa227ddccb289e5285aa26c7c36e74529a52e69c07f960ecde8e
      d0132e9fc45f7ade425222d4e22d2aed4967176d52f44d5d33987fead13ec00e
      c9aecb024c275fabb527605461be3345932f4efda78f231179dff3ccde7409bc
      627cf38d4e5df8de6d095fee14303cf60b2d7c59389a9f38839961c6e6ea88c9
      8427fc9ee5659d3c7f105497b16a7583648b2ab425ef44c51a898d59dc1957d3
      4309987ef31360b1a2825784a2d5aaef137f7ab0dc1e585f10ac6a3c8b7dd2d3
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

    unless archive.sha256 == "e4d0de968fd84040c91b8b6af5cfc0c07542c38a65085c853b62ec80b8c95ea7"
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
