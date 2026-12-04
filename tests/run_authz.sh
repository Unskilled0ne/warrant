#!/usr/bin/env bash
# Run the warrant object-level-authorization proof in a pinned Python image.
set -uo pipefail

cd "$(dirname "$0")/.." || exit 1
docker run --rm -v "$PWD":/w -w /w python:3.12-slim python3 -I tests/test_warrant.py
