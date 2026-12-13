class Rcode < Formula
  desc "Терминальный агент разработки с GigaChat, Yandex AI Studio, OpenRouter и локальными моделями"
  homepage "https://github.com/adw0rd/rcode"
  version "0.15.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/adw0rd/rcode/releases/download/v0.15.0/rcode-v0.15.0-aarch64-apple-darwin.tar.gz"
      sha256 "001f383400dceb30f36a575f8f7a89f2e13b4ef90036b0f232c1ee6f089d254e"
    end
    on_intel do
      url "https://github.com/adw0rd/rcode/releases/download/v0.15.0/rcode-v0.15.0-x86_64-apple-darwin.tar.gz"
      sha256 "789ae86c7187620cf541242338897f2c282d937ce9e596ee33eb95c379821cee"
    end
  end

  on_linux do
    depends_on arch: :x86_64

    on_intel do
      url "https://github.com/adw0rd/rcode/releases/download/v0.15.0/rcode-v0.15.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "e2dd77ac12b95688e90a3ba0ac4599ca423dfd21f887bc20c9ffe96e45c3c586"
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
