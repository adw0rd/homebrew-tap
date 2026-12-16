cask "porebrik" do
  version "2026.12.16.4"
  sha256 "33b4f739217a68e08169b4c1e511a0b13bf4c7a7262a87a3b4051c8f175d6b08"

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
      5ff7ba78f7f1f51a37bb21b6031762e99054d6d3b678b64cc56a92e2c8a9d074
      4c5060576cc432fa9053434d2619497be42a12120267901cb092fa8909a0f5a2
      da8c50593c9ebd81f5c2c25316239736ccbe2a30145022887bda6ea989878a93
      bf5a1ccea37b9696e1dddd27386d938b3b1b050cbca64f81cbf2975f90cc466c
      203a7cd32d84e4907f0332fd0b7e017f0bda53d790e7ca57cca035a35f84b73e
      bd6f2aa5736a988d0ef81113ce8742f9e825f1c727445843e8960e7e7287290a
      f9e074c8380d90216d749295d8974a198fa8c37cd2a8edbfd90961b554f1bbf7
      1253344363dc9bcccf9aefbf1d639f6aad02e6142bc6f79ad79af1b74aa7b0ae
      8adab3bc564a9bb7a8b86e041d489f566da751d444471dca605d9f6f51476296
      5c9fb6dc24ef9d51c6b19a76f549e10c9d0ea5222ca4f3ab6f774f3e7ec6c850
      73f64d38bb4e5ba60c8c34cba90c2224a094ac4359fe595aefe4576ec6590c5b
      45c0a6057ad589a2948349f2f68c4846bd69c7fc6d75492a6ff2433c0fde5938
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

    unless archive.sha256 == "a6aad22cf2996214bdc4edc6ca00372df0f8dde57a880de3ff74e1fb784d0f84"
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
