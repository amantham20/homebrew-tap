# amantham20/tap

My Homebrew tap.

## Use

```bash
brew tap amantham20/tap
brew install amantham20/tap/<formula>
```

## Add a formula

Put it in `Formula/<name>.rb`. To generate a starting point:

```bash
brew create --tap amantham20/tap <url-of-release-tarball>
```

`brew create` writes into Homebrew's own clone of this tap
(`$(brew --repository amantham20/tap)`), so commit and push from there.

Before pushing, check it:

```bash
brew install --build-from-source amantham20/tap/<name>
brew test amantham20/tap/<name>
brew audit --strict --online amantham20/tap/<name>
```
