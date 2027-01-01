# amantham20/tap

My Homebrew tap.

## Formulae

| Formula | Description | Install |
|---------|-------------|---------|
| [nuke](https://github.com/amantham20/nuke_rm) | Safer, faster and more user-friendly alternative to `rm` | `brew install amantham20/tap/nuke` |

`nuke` needs `--HEAD` until its version 2.0.0 is released, which builds it from source: `brew install --HEAD amantham20/tap/nuke`. Homebrew does not move a `--HEAD` install to a release by itself; do that with `brew uninstall nuke` and a normal install.

## Use

```bash
brew install amantham20/tap/<formula>
```

To use short names instead, tap it first and trust the formula:

```bash
brew tap amantham20/tap
brew trust --formula amantham20/tap/<formula>
brew install <formula>
```

## Add a formula

Put it in `Formula/<name>.rb`. To generate a starting point:

```bash
brew create --tap amantham20/tap <url-of-release-tarball>
```

Before pushing, check it:

```bash
brew install --build-from-source amantham20/tap/<name>
brew test amantham20/tap/<name>
brew audit --strict --online amantham20/tap/<name>
```

The [Tests](.github/workflows/tests.yml) workflow does the same for every formula, on Linux and macOS.

## Updates of nuke

The [Update nuke](.github/workflows/update-nuke.yml) workflow looks for a new release every day, and can be started by hand from the Actions tab. It regenerates `Formula/nuke.rb` from `scripts/nuke.rb.template` and the release's `checksums.txt`, tests it, and commits it. So change the template rather than the formula. To do the same locally:

```bash
scripts/update-nuke.sh v2.0.0 path/to/checksums.txt
scripts/test-update-nuke.sh   # tests the script itself, offline
```

GitHub pauses scheduled workflows in a repository without commits for 60 days. If a release does not show up, enable and run the workflow in the Actions tab.
