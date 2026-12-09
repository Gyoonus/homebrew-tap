# Homebrew tap for Deoptfuscator

[Deoptfuscator](https://github.com/Gyoonus/deoptfuscator) undoes
counter-based control-flow obfuscation in Android apps and gives coding
agents tools to read their code. Everything is static: no APK is installed
or run. The project is extending to native code: a research prototype on
its [`research/native`](https://github.com/Gyoonus/deoptfuscator/tree/research/native#native-libraries-research-prototype)
branch removes O-LLVM-style bogus control flow from ARM64 and x86-64 `.so`
libraries. This formula installs the release, which does not include it
yet.

```sh
brew install gyoonus/tap/deoptfuscator
```

Apple silicon, macOS 15 or later. The formula installs the release's
macOS tarball:

- `redex-all` with the DeoptfuscatorPass, and the Boost and JsonCpp
  libraries it was built with. It is on `PATH`, where the agent tools
  (for example the Claude Code plugin's MCP server) find it.
- `deoptfuscator`, which runs the `deoptfuscator` package from PyPI at the
  formula's version with `uvx` (downloaded on first use). It uses the
  `redex-all` above unless `REDEX` is set. The package comes with its
  `llm` extra, so `deoptfuscator suggest-names` and the jadx plugin's
  "Suggest names with Claude" work; they send code to the Claude API with
  your own credentials (`ANTHROPIC_API_KEY`, or `ant auth login`).

```sh
deoptfuscator app.apk --no-sign   # -> app_deobfuscated.apk
deoptfuscator overview app.apk
deoptfuscator suggest-names app.apk --dry-run   # names from Claude: estimate first
deoptfuscator mcp                 # the MCP server, over stdio
```

Brew downloads are not quarantined, so macOS does not ask about each
library as it does for a tarball downloaded with a browser.

## Updating the formula for a release

In `Formula/deoptfuscator.rb`, set `url` to the release's
`deoptfuscator-<tag>-macos-arm64.tar.gz`, `version` to the PyPI version
(tag `v2.1` is version `2.1.0`) and `sha256` to the tarball's checksum
(`shasum -a 256`). Then `brew install --build-from-source
gyoonus/tap/deoptfuscator && brew test deoptfuscator`.
