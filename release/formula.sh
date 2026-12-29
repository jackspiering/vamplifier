#!/bin/sh
# Prints the Homebrew formula for one release.
#
# usage: formula.sh VERSION BASE_URL SHA256SUMS
set -eu
version=$1 from=$2 sums=$3
sum() { grep -E "[ *]$1\$" "$sums" | cut -d ' ' -f 1 | grep -E '^[0-9a-f]{64}$'; }
mac=$(sum vamplifier-macos-arm64.tar.gz)
arm=$(sum vamplifier-linux-aarch64.tar.gz)
intel=$(sum vamplifier-linux-x86_64.tar.gz)
cat <<RUBY
# Written by Vamplifier's release workflow. Don't change it by hand.
class Vamplifier < Formula
  desc "Hi-fi internet radio player for the terminal"
  homepage "https://github.com/jackspiering/vamplifier"
  url "$from/vamplifier-macos-arm64.tar.gz"
  version "$version"
  sha256 "$mac"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :sequoia
  end

  on_linux do
    on_arm do
      url "$from/vamplifier-linux-aarch64.tar.gz"
      sha256 "$arm"
    end
    on_intel do
      url "$from/vamplifier-linux-x86_64.tar.gz"
      sha256 "$intel"
    end
  end

  def install
    bin.install "vamplifier"
    bin.install_symlink "vamplifier" => "vamp"
    pkgshare.install "licences"
  end

  test do
    assert_match "Vamplifier #{version} ", shell_output("#{bin}/vamp version")
  end
end
RUBY
