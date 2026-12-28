# tim-agent (ta): a lean coding agent on pi's core packages. The release tarball is installed
# with npm, which comes with Homebrew's node (also the runtime ta needs).
class TimAgent < Formula
  desc "Lean coding agent (ta) built on pi's core packages"
  homepage "https://github.com/bikboy/tim-agent"
  url "https://raw.githubusercontent.com/bikboy/homebrew-tim-agent/main/tim-agent-0.8.64.tgz"
  sha256 "e522a7150c8636c8c08861deda3083266ed5d1b938eb0a2e395f89b22c28b706"
  license "MIT"

  depends_on "node"

  def install
    # npm ships with node; install the tarball into this formula's own prefix. Homebrew unpacks the
    # tarball on its own, so hand npm the unpacked package directory (npm turns it back into a
    # tarball it can read; passing the staged .tgz fails: it is gone by then).
    system "npm", "install", "--prefix=#{libexec}", "--no-fund", "--no-audit", "--ignore-scripts", "#{buildpath}"
    cli = libexec/"node_modules/tim-agent/dist/cli.js"
    chmod 0755, cli
    # One tiny launcher per command: the CLI is a node script with its own shebang (env -S node …),
    # which a Homebrew symlink keeps intact.
    %w[ta tim-agent].each do |cmd|
      (bin/cmd).write <<~SH
        #!/bin/bash
        exec "#{Formula["node"].opt_bin}/node" "#{cli}" "$@"
      SH
      chmod 0755, bin/cmd
    end
  end

  test do
    assert_match "tim-agent #{version}", shell_output("#{bin}/tim-agent --version")
    assert_predicate bin/"ta", :executable?
  end
end
