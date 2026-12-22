#!/usr/bin/env bash
#
# Shared setup + runner for the Buildkite pipeline.
#
# This script runs inside the node:<version>-slim container provided by the
# Docker plugin (see .buildkite/pipeline.yml), so Node.js is already present and
# matches the version pinned in .tool-versions. We enable pnpm through corepack
# (the same approach the project's Dockerfile uses), install dependencies with a
# frozen lockfile, and run whatever check was passed as arguments, e.g.
# `ci.sh pnpm run test`.
#
set -euo pipefail

PNPM_VERSION="$(awk '/^pnpm/ {print $2}' .tool-versions)"

echo "--- :nodejs: Node $(node --version)"

echo "--- :pnpm: Enabling pnpm ${PNPM_VERSION} via corepack"
corepack enable
corepack prepare "pnpm@${PNPM_VERSION}" --activate
echo "pnpm $(pnpm --version)"

echo "--- :package: Installing dependencies (pnpm install --frozen-lockfile)"
pnpm install --frozen-lockfile

echo "+++ :buildkite: Running check: $*"
"$@"
