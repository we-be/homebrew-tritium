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
      url "https://github.com/we-be/tritium/releases/download/v0.18.10/tritium-v0.18.10-darwin-arm64.tar.gz"
      sha256 "8bfd2a669cc5de835a5177168556d220fc77c7837ca713a655a21c8147638310"
    else
      url "https://github.com/we-be/tritium/releases/download/v0.18.10/tritium-v0.18.10-darwin-amd64.tar.gz"
      sha256 "9f29ff531e5a0acc2845c6a403dec3460074047ce0daf3f1e16ecc45a84579f6"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/we-be/tritium/releases/download/v0.18.10/tritium-v0.18.10-linux-arm64.tar.gz"
      sha256 "6bad9e429a6cf2b8e7209ee52d58982a921b66c2e88a45ed4a2f949efd7c7717"
    else
      url "https://github.com/we-be/tritium/releases/download/v0.18.10/tritium-v0.18.10-linux-amd64.tar.gz"
      sha256 "df9d5a3ac747e40caf40689e06ac21acdf4b12abf3c9b48d4141f75cb181d4b6"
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
