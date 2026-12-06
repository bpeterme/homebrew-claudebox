class Claudebox < Formula
  desc "Claude Code container runtime — scoped per project, runs in Docker or Apple Container"
  homepage "https://github.com/bpeterme/claudebox"
  url "https://github.com/bpeterme/claudebox/archive/refs/tags/2026.12.06.0.tar.gz"
  sha256 "2419d10aaa4d8bba5eb43dc6ee63bbfc9fb95acea2bc736cfad435edaeda103f"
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
