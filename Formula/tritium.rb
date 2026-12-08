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
      url "https://github.com/we-be/tritium/releases/download/v0.18.13/tritium-v0.18.13-darwin-arm64.tar.gz"
      sha256 "fb9d9e1c8c169b21542638f054cd018bc12b7eac4d994c99e72f898d25b1f900"
    else
      url "https://github.com/we-be/tritium/releases/download/v0.18.13/tritium-v0.18.13-darwin-amd64.tar.gz"
      sha256 "161c43588dcf5d4b238bbbd9626e8fa2f2efb44d0e23601bfdcede164883dc52"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/we-be/tritium/releases/download/v0.18.13/tritium-v0.18.13-linux-arm64.tar.gz"
      sha256 "f39bf7ce0148021d5d4af5cec83bb43eaee0d9f90703b10e36721b9c0d1cdf89"
    else
      url "https://github.com/we-be/tritium/releases/download/v0.18.13/tritium-v0.18.13-linux-amd64.tar.gz"
      sha256 "2e2fce19ed6cac3935c8e6314280e2e573d1d1c3ccc35f2e74ef72a92362f438"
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
