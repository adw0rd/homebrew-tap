cask "porebrik" do
  version "2026.12.14.2"
  sha256 "8b5cbee873a40e512993d0738524832775520e817dbabec8974c6ae7d9f729aa"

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
      30cb0cf1ed0ba33c422fab8530cbb69820234582ad9dbdef939ad0c9d2a6a584
      e3639001e094125caf07f00c3fa7a572c1bd6c7dd98dfc9b4369068a64e5b7fc
      1505097bde31be635859430ce24b3dc21712a094def44ee9ba82cbd201eab9e5
      5e96b63d94db8d17d78febb80e05d2e3d76345cedbeb86627a821f5b33dcc80d
      679d4824e59fb0889eb08860c690fe6f48c77afa97f7bb3f8ecca4a9e45c9027
      b0f47bd67bba03453da13f5d11ce277e2cc3de1445585487cba0b81ee9c9fe86
      d3b2d18190f989dfe9ae4bba3342ac86ebdebf834f0b11427417dd7e1febe31e
      e56108b8044fee908294854221da6131e6137cb92f2add10216e00cb57ec7a8c
      df06040a74c88f614cb1d9de0e4a2ea5a272f7f215d640de80859eedbfc23c01
      3a6df2e19d566ebebaa5292138d308dc5b99aa852543d431893ce9a622dcb037
      f93e05ce99afb0ef8dddaf33f31c6077899a3e4e749cddabd942729db731d9d8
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

    unless archive.sha256 == "2a7473ae159adb967230efa565903cc270bd593b6866ef732260075135323a75"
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
