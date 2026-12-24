# envfront Homebrew tap

The Homebrew formula for [`envfront`](https://github.com/envfront/cli), the CLI of [envfront](https://envfront.app): signed runtime env for frontends.

## Install

```sh
brew install envfront/tap/envfront
```

macOS and Linux. Write the name in full: Homebrew [trusts only what you name](https://docs.brew.sh/Tap-Trust), and this command trusts this one formula, not the tap. `brew upgrade` then updates it with everything else.

## What gets installed

The formula builds the tagged source of [`envfront/cli`](https://github.com/envfront/cli). The source archive is pinned by SHA-256 in [`Formula/envfront.rb`](Formula/envfront.rb), the Go modules by that repository's `go.sum`, and the build itself runs without network access. No binary from a releases page is involved.

On Apple Silicon with macOS 15 or newer, and on Linux (x86_64 and arm64), Homebrew pours a bottle: the same build, made in this repository's CI by Homebrew's own `brew test-bot` on GitHub-hosted runners. Anywhere else Homebrew runs the build on your machine and installs Go for it.

Every bottle has a build provenance attestation. To check that the one on your machine came out of this repository's workflow:

```sh
brew fetch envfront/tap/envfront
gh attestation verify "$(brew --cache envfront/tap/envfront)" --repo envfront/homebrew-tap
```

`brew test envfront` runs the installed CLI against the published test vector of the release format: a signed envelope has to verify, and has to stop verifying once one byte of it changes.

## Releasing a version

For maintainers. Nothing in `envfront/cli` can write to this repository; a new version arrives as a pull request here.

1. Tag `vX.Y.Z` in `envfront/cli`.
2. The `brew bump` workflow finds the tag and opens a pull request within a day. To open it now: `brew bump-formula-pr --no-fork --version=X.Y.Z envfront/tap/envfront`.
3. `brew test-bot` builds and tests the bottles on the pull request. If the workflow opened it, its run waits for a maintainer to approve it.
4. Read the diff, then run the `brew pr-pull` workflow with the pull request number and the commit SHA you read. It uploads the bottles to a release of this repository, attests them and pushes the formula, with its `bottle do` block, to `main`.

Do not merge the pull request yourself: the formula on its branch has no bottles yet.
