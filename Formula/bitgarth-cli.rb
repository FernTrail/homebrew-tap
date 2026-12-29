class BitgarthCli < Formula
  desc "Command-line client for a paired BitGarth server"
  homepage "https://bitgarth.app/"
  license "AGPL-3.0-only"

  if OS.mac?
    url "https://github.com/BitGarth/bitgarth/releases/download/v0.5.1/bitgarth-cli-v0.5.1-macos-aarch64.tar.gz"
    sha256 "9474301f62aeebc9d714cb856357cc6dc8b9b86b00079928bb23dfb44d4862e0"
  else
    url "https://github.com/BitGarth/bitgarth/releases/download/v0.5.1/bitgarth-cli-v0.5.1-linux-x86_64-gnu.tar.gz"
    sha256 "007e26fec02163c53c841edef16160aa089671d3878b5d13d3e8d674ae4f2e24"
  end

  on_macos do
    depends_on arch: :arm64
  end

  on_linux do
    depends_on arch: :x86_64
  end

  resource "license" do
    url "https://raw.githubusercontent.com/BitGarth/bitgarth/v0.5.1/LICENSE.md"
    sha256 "0d96a4ff68ad6d4b6f1f30f713b18d5184912ba8dd389f86aa7710db079abcb0"
  end

  def install
    if OS.linux? && OS::Linux::Glibc.system_version < "2.39"
      odie "The prebuilt Linux binary requires system glibc 2.39 or newer."
    end

    libexec.install "bitgarth"
    (bin/"bitgarth").write_env_script libexec/"bitgarth", BITGARTH_CHANNEL: "homebrew"
    resource("license").stage { prefix.install "LICENSE.md" }
  end

  def caveats
    <<~EOS
      This package installs the client only. It pairs with an existing BitGarth
      server on this computer or another machine.

      You can install a server using Homebrew (bitgarth-web), Umbrel, Docker,
      or other methods listed at https://bitgarth.app/#install

      Pair with your BitGarth server:
        bitgarth auth login https://your-bitgarth.example.com/
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bitgarth --version")
    assert_match "bitgarth auth login", shell_output("#{bin}/bitgarth auth login --help")
  end
end
