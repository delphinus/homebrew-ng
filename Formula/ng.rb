# typed: false
# frozen_string_literal: true

# Shougo/ng supports only Linux. This builds its main branch as ng.app with a
# small patch for macOS. See the README of this tap.
class Ng < Formula
  desc "Minimal Neovim GUI client, patched for macOS"
  homepage "https://github.com/Shougo/ng"
  license "MIT"
  revision 1
  head "https://github.com/Shougo/ng.git", branch: "main"

  depends_on "go" => :build
  depends_on "pkgconf" => :build
  depends_on "fontconfig"
  depends_on "freetype"
  depends_on :macos
  depends_on "sdl3"

  patch do
    file "patches/macos.patch"
  end

  # Not specific to macOS; meant for upstream.
  patch do
    file "patches/box-drawing.patch"
  end

  def install
    contents = buildpath/"ng.app/Contents"
    (contents/"MacOS").mkpath
    (contents/"Resources").mkpath

    ldflags = "-s -w -X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:, output: contents/"MacOS/ng"), "./cmd/ng"
    system ENV.cc, "-O2", "-Wall", "-framework", "CoreFoundation",
           "-o", contents/"MacOS/ng-launcher", "macos/ng-launcher.c"
    cp "macos/Info.plist", contents

    iconset = buildpath/"ng.iconset"
    iconset.mkpath
    [16, 32, 128, 256, 512].each do |size|
      icons = buildpath/"assets/icons/hicolor"
      cp icons/"#{size}x#{size}/apps/ng.png", iconset/"icon_#{size}x#{size}.png"
      retina = size * 2
      double = icons/"#{retina}x#{retina}/apps/ng.png"
      cp double, iconset/"icon_#{size}x#{size}@2x.png" if double.exist?
    end
    system "iconutil", "--convert", "icns", "--output", contents/"Resources/ng.icns", iconset

    system "codesign", "--force", "--sign", "-", "ng.app"
    prefix.install "ng.app"
    # A script, not a symlink, so that macOS finds the bundle of the binary.
    bin.write_exec_script prefix/"ng.app/Contents/MacOS/ng"
  end

  def caveats
    <<~EOS
      ng.app lives in the Cellar. To open it from Finder and Spotlight:
        ln -sfn #{opt_prefix}/ng.app ~/Applications/ng.app

      ng.app starts nvim from a login shell: fish if Homebrew has it, or else
      zsh. nvim must be on the PATH that the shell sets up.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ng --version")
    system "codesign", "--verify", "--strict", prefix/"ng.app"
  end
end
