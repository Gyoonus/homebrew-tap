class Deoptfuscator < Formula
  desc "Undo counter-based control-flow obfuscation in Android apps"
  homepage "https://github.com/Gyoonus/deoptfuscator"
  url "https://github.com/Gyoonus/deoptfuscator/releases/download/v2.3/deoptfuscator-v2.3-macos-arm64.tar.gz"
  version "2.3.0"
  sha256 "344a702924d77d0ec1a74327ae8d25a3a5fbf61944fe36c9082e8aa27c919c82"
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
    (bin/"deoptfuscator").write <<~SH
      #!/bin/bash
      export REDEX="${REDEX:-#{opt_libexec}/bin/redex-all}"
      exec "#{Formula["uv"].opt_bin}/uvx" --from "deoptfuscator==#{version}" deoptfuscator "$@"
    SH
  end

  def caveats
    <<~EOS
      `deoptfuscator` runs the deoptfuscator #{version} package from PyPI with
      uvx, which downloads it on first use. `redex-all` is on PATH, where the
      Claude Code plugin's MCP server finds it.
    EOS
  end

  test do
    assert_match "DeoptfuscatorPass", shell_output("#{bin}/redex-all --show-passes")
  end
end
