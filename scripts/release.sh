#!/bin/sh
# Cross-compile and publish a release: scripts/release.sh v1.2.3 (--dry-run builds only)
# Runs on this machine; replaces the GitHub Actions workflow.
set -eu
cd "$(dirname "$0")/.."
root=$PWD
version=${1:?usage: scripts/release.sh vX.Y.Z [--dry-run]}
out=release-assets; rm -rf $out; mkdir $out
for t in linux/amd64 linux/arm64 windows/amd64 darwin/amd64 darwin/arm64; do
  os=${t%/*}; arch=${t#*/}; ext=; [ $os = windows ] && ext=.exe
  GOOS=$os GOARCH=$arch go build -ldflags="-s -w -X repoctr/internal/version.Version=$version" -o $out/repo-ctr-$os-$arch$ext ./cmd/repo-ctr
done
(cd $out && shasum -a 256 repo-ctr-* > checksums.sha256)
[ "${2:-}" = "--dry-run" ] && { ls -l $out; exit 0; }
pre=; case $version in *-rc*|*-beta*|*-alpha*) pre=--prerelease;; esac
gh release create "$version" $out/* --generate-notes $pre
