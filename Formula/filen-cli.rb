class FilenCli < Formula
  desc "Command-line interface for Filen encrypted cloud storage"
  homepage "https://github.com/FilenCloudDienste/filen-rs/tree/main/filen-cli"
  url "https://github.com/FilenCloudDienste/filen-rs/archive/refs/tags/filen-cli@v0.3.1.tar.gz"
  sha256 "745d8431cbe1c95d27c3bbdf247bdfb7f0962fedab9f5b95b7f9b95aa3b33209"
  license "AGPL-3.0"
  head "https://github.com/FilenCloudDienste/filen-rs.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_tag
    regex(/^filen-cli@v?(\d+\.\d+\.\d+)$/i)
  end

  bottle do
    root_url "https://github.com/fraluc06/homebrew-tap/releases/download/filen-cli-0.3.1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "3e6bb724062f0138935972259976614cbc8ed36de678dd71dd70d797effdc10a"
    sha256 cellar: :any,                 x86_64_linux: "e72304f034c6e251d7aa81fd592220c480d118319a4221285e0a15ba4011b446"
  end

  # cmake is required by heif-decoder/build.rs to compile libde265 and libheif
  depends_on "cmake" => :build
  # rustup is needed to install the nightly toolchain required by the project
  depends_on "rustup" => :build

  def install
    # Isolate rustup/cargo from the user's home directory
    ENV["RUSTUP_HOME"] = buildpath/".rustup"
    ENV["CARGO_HOME"] = buildpath/".cargo"

    # Read the pinned nightly version from rust-toolchain.toml included in the tarball
    toolchain = Utils.safe_popen_read("grep", "channel", "rust-toolchain.toml").strip.split('"')[1]
    toolchain = "nightly" if toolchain.blank?

    # Install the toolchain pinned by the project (e.g. nightly-2025-08-14)
    system "rustup", "toolchain", "install", toolchain, "--profile", "minimal", "--component", "rust-src"
    system "rustup", "default", toolchain

    # Add the freshly installed cargo to PATH
    ENV.prepend_path "PATH", buildpath/".cargo/bin"

    # Flag required by the project for the trait solver (see rust-toolchain.toml)
    ENV["RUSTFLAGS"] = "-Zhigher-ranked-assumptions"

    system "cargo", "install", *std_cargo_args(path: "filen-cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/filen-cli --version")
    assert_match(/Failed to log in|Email or password wrong/,
      shell_output("#{bin}/filen-cli --email lol@lol.com --password lol --skip-update ls 2>&1", 1))
  end
end
