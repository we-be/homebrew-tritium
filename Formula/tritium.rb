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
      url "https://github.com/we-be/tritium/releases/download/v0.18.16/tritium-v0.18.16-darwin-arm64.tar.gz"
      sha256 "3e0363a41fd16fa075db8003048eb15a892ba00236056496da964134c69c2465"
    else
      url "https://github.com/we-be/tritium/releases/download/v0.18.16/tritium-v0.18.16-darwin-amd64.tar.gz"
      sha256 "78d64fc949e00d4ab284f971cdccf57e8b264b1c33d51370aeedb79531772d1d"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/we-be/tritium/releases/download/v0.18.16/tritium-v0.18.16-linux-arm64.tar.gz"
      sha256 "2cc56eae1ed1fd1d0cb22b3a928ccfb53c3603ca2128d9472ae25fb57a7deb20"
    else
      url "https://github.com/we-be/tritium/releases/download/v0.18.16/tritium-v0.18.16-linux-amd64.tar.gz"
      sha256 "eccc77a024292f995bcc7f91d27e4f4c04e5a862779215aa5a7bf06cce6904b8"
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
