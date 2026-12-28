# tim-agent (ta): a lean coding agent on pi's core packages. The release tarball is installed
# with npm, which comes with Homebrew's node (also the runtime ta needs).
class TimAgent < Formula
  desc "Lean coding agent (ta) built on pi's core packages"
  homepage "https://github.com/bikboy/tim-agent"
  url "https://raw.githubusercontent.com/bikboy/homebrew-tim-agent/main/tim-agent-0.8.65.tgz"
  sha256 "b0bf16be8fa83aec791b810681ac3a89f0e5fa8c26e59a6e79a614191b5b1df7"
  license "MIT"

  depends_on "node"

  def install
    # npm ships with node; install the tarball into this formula's own prefix. Homebrew unpacks the
    # tarball on its own, so hand npm the unpacked package directory (--install-links: copy it, not
    # symlink the temporary build dir; passing the staged .tgz fails: it is gone by then).
    system "npm", "install", "--prefix=#{libexec}", "--no-fund", "--no-audit", "--ignore-scripts", "--install-links", "#{buildpath}"
    cli = libexec/"node_modules/tim-agent/dist/cli.js"
    chmod 0755, cli
    # One tiny launcher per command, on Homebrew's node. Same node flag as the CLI's own shebang
    # (a smaller young generation: less memory per tab).
    %w[ta tim-agent].each do |cmd|
      (bin/cmd).write <<~SH
        #!/bin/bash
        exec "#{Formula["node"].opt_bin}/node" --max-semi-space-size=1 "#{cli}" "$@"
      SH
      chmod 0755, bin/cmd
    end
  end

  test do
    assert_match "tim-agent #{version}", shell_output("#{bin}/tim-agent --version")
    assert_predicate bin/"ta", :executable?
  end
end
