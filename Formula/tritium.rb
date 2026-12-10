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
      url "https://github.com/we-be/tritium/releases/download/v0.18.15/tritium-v0.18.15-darwin-arm64.tar.gz"
      sha256 "d4d6e6a7957864c4823d0c314572c2126e3171bfaea6408befca37724ab5ab9c"
    else
      url "https://github.com/we-be/tritium/releases/download/v0.18.15/tritium-v0.18.15-darwin-amd64.tar.gz"
      sha256 "95506207dce1405a64cc4b251a99051f5974d74152ae4f3850af2a65c5614269"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/we-be/tritium/releases/download/v0.18.15/tritium-v0.18.15-linux-arm64.tar.gz"
      sha256 "0dcf5690c6d43071313ad5b75aca865f8ac798fd568ee17335091466fa3449a0"
    else
      url "https://github.com/we-be/tritium/releases/download/v0.18.15/tritium-v0.18.15-linux-amd64.tar.gz"
      sha256 "a291f36fa130a4ec74710f4e28860afd0df0e47606882b2d67b52725fc434dc6"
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
