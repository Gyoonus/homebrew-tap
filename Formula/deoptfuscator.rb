class Deoptfuscator < Formula
  desc "Undo counter-based control-flow obfuscation in Android apps"
  homepage "https://github.com/Gyoonus/deoptfuscator"
  url "https://github.com/Gyoonus/deoptfuscator/releases/download/v2.5/deoptfuscator-v2.5-macos-arm64.tar.gz"
  version "2.5.0"
  sha256 "f0979e7317a34ace104aee9cbba368e56a5acd238ff06b322cfd7d596354ca45"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  # The release tarball holds redex-all for Apple silicon, built on macOS 15,
  # with its Boost and JsonCpp libraries in lib/.
  depends_on arch: :arm64
  depends_on macos: :sequoia
  depends_on "uv"

  def install
    libexec.install Dir["*"]
    # A script, not a symlink: redex-all finds its libraries through
    # @executable_path/../lib.
    bin.write_exec_script libexec/"bin/redex-all"
    # The command line and the MCP server are the deoptfuscator package from
    # PyPI, at this formula's version; deobfuscate uses the redex-all above.
    # The llm extra adds the anthropic package, which suggest-names (and the
    # jadx plugin's "Suggest names with Claude") needs.
    (bin/"deoptfuscator").write <<~SH
      #!/bin/bash
      export REDEX="${REDEX:-#{opt_libexec}/bin/redex-all}"
      exec "#{Formula["uv"].opt_bin}/uvx" --from "deoptfuscator[llm]==#{version}" deoptfuscator "$@"
    SH
  end

  def caveats
    <<~EOS
      `deoptfuscator` runs the deoptfuscator #{version} package from PyPI with
      uvx, which downloads it on first use. `redex-all` is on PATH, where the
      Claude Code plugin's MCP server finds it. `deoptfuscator suggest-names`
      sends code to the Claude API with your own credentials
      (ANTHROPIC_API_KEY, or `ant auth login`).
    EOS
  end

  test do
    passes = shell_output("#{bin}/redex-all --show-passes")
    assert_match "DeoptfuscatorPass", passes
    # From v2.5 on: the driver needs it for dex 037 and later input.
    assert_match "DeoptfuscatorDeadValuesPass", passes
  end
end
