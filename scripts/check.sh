#!/bin/sh
# Test and build.
# Runs on this machine; replaces the GitHub Actions workflow.
set -eu
cd "$(dirname "$0")/.."
root=$PWD
go mod download
go test -v ./...
go build -ldflags="-X repoctr/internal/version.Version=dev-$(git rev-parse --short HEAD)" -o repo-ctr ./cmd/repo-ctr
