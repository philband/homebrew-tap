class Dotenvsec < Formula
  desc "Fail-closed SOPS environment loader"
  homepage "https://github.com/philband/dotenvsec"
  license "MIT"

  depends_on "sops"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/philband/dotenvsec/releases/download/v0.8.1/dotenvsec_0.8.1_darwin_arm64.tar.gz"
      sha256 "0b3c7f99b64f767c797163d8a984ed0ce0fff8d958a21ceb47f7203c449fbace"
    else
      odie "dotenvsec supports macOS arm64 only; Intel macOS is not supported"
    end
  end

  on_linux do
    if Hardware::CPU.intel?
      url "https://github.com/philband/dotenvsec/releases/download/v0.8.1/dotenvsec_0.8.1_linux_amd64.tar.gz"
      sha256 "4107b7e72c63c2c44c4dc46ccfb14ef149f791c025e469bd21db81c5dd7f1f8c"
    else
      odie "dotenvsec supports Linux amd64 only; Linux arm64 is not supported"
    end
  end

  def install
    bin.install "dotenvsec"
    bin.install "dotenvsec-provider-sops"
  end

  test do
    assert_match "dotenvsec", shell_output("#{bin}/dotenvsec --help")
    assert_predicate bin/"dotenvsec-provider-sops", :executable?
  end
end
