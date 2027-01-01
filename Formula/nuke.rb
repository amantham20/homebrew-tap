class Nuke < Formula
  desc "Safer, faster and more user-friendly alternative to rm"
  homepage "https://github.com/amantham20/nuke_rm"
  license "MIT"
  # Head-only until nuke 2.0.0 is released: the 1.x releases are a different,
  # older program. scripts/update-nuke.sh replaces this file then.
  head "https://github.com/amantham20/nuke_rm.git", branch: "main"

  depends_on "rust" => :build

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  service do
    run [opt_bin/"nuke", "--cleanup-trash"]
    run_type :cron
    cron "0 2 * * *"
    log_path var/"log/nuke-cleanup.log"
    error_log_path var/"log/nuke-cleanup.log"
  end

  test do
    ENV["HOME"] = testpath
    (testpath/"notes.txt").write "keep me"

    system bin/"nuke", "--force", "notes.txt"
    refute_path_exists testpath/"notes.txt"
    assert_match "notes.txt", shell_output("#{bin}/nuke --show-trash")

    system bin/"nuke", "--restore=notes.txt"
    assert_equal "keep me", (testpath/"notes.txt").read
  end
end
