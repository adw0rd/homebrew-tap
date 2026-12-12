class Rcode < Formula
  desc "Терминальный агент разработки с GigaChat, Yandex AI Studio, OpenRouter и локальными моделями"
  homepage "https://github.com/adw0rd/rcode"
  version "0.14.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/adw0rd/rcode/releases/download/v0.14.0/rcode-v0.14.0-aarch64-apple-darwin.tar.gz"
      sha256 "dc766945f2bff33d67bbea139642db0a162029e19bb7609f48b2d59775d58000"
    end
    on_intel do
      url "https://github.com/adw0rd/rcode/releases/download/v0.14.0/rcode-v0.14.0-x86_64-apple-darwin.tar.gz"
      sha256 "b98adfe94cacec0f955a0254706dbd261f4c60548007b374fef4982392c00261"
    end
  end

  on_linux do
    depends_on arch: :x86_64

    on_intel do
      url "https://github.com/adw0rd/rcode/releases/download/v0.14.0/rcode-v0.14.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "86794a0af5ea2f257f979ae8d50ee9263a4304ddf3f06910459dc0d01edce5b7"
    end
  end

  def install
    bin.install "rcode"
  end

  test do
    assert_equal "rcode #{version}", shell_output("#{bin}/rcode --version").strip
    assert_match "Usage: rcode", shell_output("#{bin}/rcode --help")
  end
end
