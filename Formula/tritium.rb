# The formula template. `make formula` fills in the version and the sha256 of
# each tarball from what `make dist` built, and the release workflow attaches
# the result to the GitHub release as `tritium.rb`. The tap at
# github.com/we-be/homebrew-tritium copies the latest one within the hour, so
#   brew trust we-be/tritium && brew install we-be/tritium/tritium
# installs the current release. (Homebrew no longer installs a formula from a
# bare file, so the attached one is the tap's source and a record of the
# checksums, not something to install directly.)
#
# Installs the five binaries (`tritium`, `tritium-cli`, `tritium-monitor`,
# `tritium-msg`, `tritium-load`) from the release tarballs — no compiler needed
# on the machine installing this, matching a zero-dependency project that ships
# as static binaries. (linux-arm, the GOARM=6 build for a Pi Zero, isn't
# packaged here — not a Homebrew target.)
class Tritium < Formula
  desc "RAM-only, zero-dependency key-value store that speaks the Redis protocol"
  homepage "https://github.com/we-be/tritium"
  license "GPL-3.0-only"

  livecheck do
    url :stable
    strategy :github_latest
  end

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/we-be/tritium/releases/download/v0.18.12/tritium-v0.18.12-darwin-arm64.tar.gz"
      sha256 "d2957c1683c2620e5e4d9730cdb24e73a4033b93f9d69a962b27da1d3153051e"
    else
      url "https://github.com/we-be/tritium/releases/download/v0.18.12/tritium-v0.18.12-darwin-amd64.tar.gz"
      sha256 "3283d6e97faa1317ed6a8617c30ca63a96d01df07cdc5439866d332c1e82a738"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/we-be/tritium/releases/download/v0.18.12/tritium-v0.18.12-linux-arm64.tar.gz"
      sha256 "b82bbb3b9a9c8ecc44d5ae97c54be9d01aa946a0a5fc2e04929345380940efc9"
    else
      url "https://github.com/we-be/tritium/releases/download/v0.18.12/tritium-v0.18.12-linux-amd64.tar.gz"
      sha256 "2e587a1101bd8c2b31bcfa5854c3cdef47cc9787086b72918957fe6d48f8f3f3"
    end
  end

  def install
    bin.install "tritium", "tritium-cli", "tritium-monitor", "tritium-msg", "tritium-load"
  end

  test do
    # No live node needed: run with no subcommand and tritium-cli prints its
    # usage and exits 2, which is enough to prove the binary is the real one.
    output = shell_output("#{bin}/tritium-cli 2>&1", 2)
    assert_match "usage: tritium-cli", output
  end
end
