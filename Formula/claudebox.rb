class Claudebox < Formula
  desc "Claude Code container runtime — scoped per project, runs in Docker or Apple Container"
  homepage "https://github.com/bpeterme/claudebox"
  url "https://github.com/bpeterme/claudebox/archive/refs/tags/2026.12.10.1.tar.gz"
  sha256 "b1ce1697ae6de09b8aa8c5a9f34eba05d5515ab1a3e3fb3f8dac4aa39202897f"
  license "MIT"

  head "https://github.com/bpeterme/claudebox.git", branch: "dev"

  depends_on :macos

  def install
    version_str = build.head? ? "HEAD-#{`git rev-parse --short HEAD`.chomp}" : version.to_s
    inreplace "cbox.sh", '_CBOX_VERSION="dev"', "_CBOX_VERSION=\"#{version_str}\""
    bin.install "cbox.sh" => "cbox"
    (share/"claudebox").install "dockerfile", "cbox.env.example"
    # Newer files, only where the source has them (a tap formula may build an
    # older release, or HEAD before the tap was updated)
    %w[agents dockerfile.example].each { |f| (share/"claudebox").install f if File.exist?(f) }
    # Copied into each container at session start, for the agent to read
    (share/"claudebox").install "README.md", "CHANGELOG.md", "docs"
    zsh_completion.install "completions/_cbox"
  end

  def caveats
    <<~EOS
      claudebox requires Apple Container (macOS) or Docker to run containers.

      Build the container image before first use:
        cbox rebuild

      To configure claudebox, copy the example config:
        mkdir -p ~/.config/claudebox
        cp #{share}/claudebox/cbox.env.example ~/.config/claudebox/cbox.env
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cbox version")
  end
end
