cask "porebrik" do
  version "2026.12.16"
  sha256 "d1b7be1c0f7e4c2c00b93c0ccd6f91f0560f2bf1a767ce24ef968b3907af74e8"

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
      5fb1aa3185b74856f13ef2146f3bee5b242d32e9c6e0595e06531d0790c04ab6
      b19b2715c04797b57f9ab5b9dcf6d27c32ca205779e4743d0fec91e6057511df
      d9306cd9354c81b9fd6d9f7bbbf60495b78aa431980713bc7b570090992a6795
      33dd1420f464ccee0979c9f90c559004620ae3e787f9e2b365df437c96a23598
      791ce6564aa0f8c3eeac718f61a7fc32969bab38f235e5bca5df4c199c6a6521
      dd140fcc9c1c421f071e435a7ba68d6301c12b46b7d14973b0c792de4e0ea9df
      3c88e7c081bdf5c8febb80d381e7742df778cb72836c65d3c50b066e6bcc6357
      311ed8599ecc4c5d223db2088d33a88d18082dc0d2488b1d1090c76e4d75c3c5
      3214f837a6c9fb2fdc6b631e1d29d828e04c595962a00929ab8dacd7e0ac772a
      05277db76237c55f9e6ac17407cc0af5cae81383e65b61b1fea935bc61d7ef82
      e533d94a93c2770fc4e182fbe03df21d44d69d55541da6ed6914f8a525ae9ad3
      f5bdfdc9e8a0a49ca75e76b4bf81b42021fc8172726930f1b05f6bf103a69e2e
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

    unless archive.sha256 == "9881f70c9eba875132048e3c673579d9bb9d7ae79959def1f9956385cae818a4"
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
