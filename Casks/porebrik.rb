cask "porebrik" do
  version "2026.12.16.2"
  sha256 "2c1c91ba2748570cbd15a1ffea5a9f7dbcfb596cb962c223184b2a2f3d39d290"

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
      278e499ffc217c363286fc5f0f3f2d643ff2ef45907949b76b6e9684aba16d62
      fef4104ae44925f3b577e79c4d5e971f054258af31e5b669b0774bcc540c2798
      f2b2382e00fcb2fe972d5e2dcbacf135d9233e0d2d5f9fd1c9c540efffe70296
      bcdbc6c7d545707c1967ea5a385d25e194dbcc07354b9dbbd3448b71456f1f7c
      46c6cce24dc6c4688d8583410b07f02e6c66a5591b789c9668da843a59e770ac
      9041e3357b7f0f241bba0a891cb4404769ad92b20e7550e65142ab0fb046bb1f
      2a2816920aaf14db19079219602af9512b51d97c6583b489480d7ac69e70be9f
      d49003788a4279ae765a673d5a1f959508b013d312c744530c4ab0eaf1abe6cb
      a15139a5dd47a4b2e9b26426f515fc36b4307d40bc6c862c22e28e3d958b5aa9
      62469889a4f8d859684b097c05be98d029e1304139b35f07e54e05b858982881
      496474b88338783b12073c0e6fa9bd2a49eeb30a4207acd852e7d6e1b75984e5
      9d0de28b32be5a7230d9c7bdc9996f6dc2aeea3e4621b7c0621946f50d0ad6cd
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

    unless archive.sha256 == "05ae87d3816602b19179a191e70c5f688410c46a3fe16dcff77bddeead3aa3d4"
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
