cask "porebrik" do
  version "2026.12.15"
  sha256 "7b0aebcf6c7d0bcb7bf7982a4edd09f439eb46c56832a858e61330cc2ed115e7"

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
      3727e7e6cc3ff5f4495226777e61331dec4bc3a90e1868b08bd67edb8016eb70
      3fab9d7703757ffaf51aa7e9b9564c3395942276945fd47ac61cb27f57dc00aa
      6f369f393923cf30804759634b2dc5d988afe220ea51db33a8a225901594b0fd
      2b01980ace2e64e3af7081041f1a6a823776e2cdfbfb4663c360c978d1ec1784
      989847d7cbe1d77d8e0aaeed42f9c15f25ffa49f12a88cd26673b3fead326942
      016248b1b4b3bd201e9b3dc6d9ee245eb9b76ceb68d05d089e23216aa40818f8
      22bf5236aee8dd77d7ccf692519753dcf8c2b40aa49679f4399c4ff5ad4679c0
      d87bab0b81a5b27272c88aee630a3fc44aec142dd03017b4c03839a5481e840f
      b7dbf039f109d7436855e37d240b3dc91808da8e238a6302fd1d4f5a2fbabcdd
      ab72165c67186644b7dfa2e6cc325f03bd65a65deedb0193a432d7275233d56f
      64bb991cb7a03ce8fed2a6abbf4d9f87f8ae4e4562ef1eaae74069ede9d679c5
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

    unless archive.sha256 == "37a1ee11858edd05685f40bff4efb768a8beea40f41e07f2e2630fa1e9fb3f3a"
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
