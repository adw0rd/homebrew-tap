class Rcode < Formula
  desc "Терминальный агент разработки с GigaChat, Yandex AI Studio, OpenRouter и локальными моделями"
  homepage "https://github.com/adw0rd/rcode"
  version "0.13.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/adw0rd/rcode/releases/download/v0.13.0/rcode-v0.13.0-aarch64-apple-darwin.tar.gz"
      sha256 "422758407546a760057592b6f0625be302a6345d37dc3ce824f93d6d52e0db67"
    end
    on_intel do
      url "https://github.com/adw0rd/rcode/releases/download/v0.13.0/rcode-v0.13.0-x86_64-apple-darwin.tar.gz"
      sha256 "ce2e49a37d24b5ca3a011bce1380e5229f13ef521690355ae16bdf6d0da9ffe4"
    end
  end

  on_linux do
    depends_on arch: :x86_64

    on_intel do
      url "https://github.com/adw0rd/rcode/releases/download/v0.13.0/rcode-v0.13.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "3771d5a3a5aecc59695c9cd9f1f7307da70be3a0f498b7e6cdcbd5f24d45d82d"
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
