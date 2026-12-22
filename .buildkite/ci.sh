#!/usr/bin/env bash
#
# Shared setup + runner for the Buildkite pipeline.
#
# Buildkite's Linux hosted agents ship `mise`, which reads this repo's
# `.tool-versions` file. We use mise to install the pinned Node.js version, then
# enable pnpm through corepack (the same approach the project's Dockerfile uses),
# install dependencies with a frozen lockfile, and finally run whatever check was
# passed as arguments, e.g. `ci.sh pnpm run test`.
#
set -euo pipefail

NODE_VERSION="$(awk '/nodejs/ {print $2}' .tool-versions)"
PNPM_VERSION="$(awk '/^pnpm/ {print $2}' .tool-versions)"

echo "--- :mise: Installing Node.js ${NODE_VERSION} via mise"
mise install "node@${NODE_VERSION}"
# Put the mise-managed Node (and its bundled corepack) on PATH for this shell.
export PATH="$(dirname "$(mise which node)"):${PATH}"
echo "node $(node --version)"

echo "--- :pnpm: Enabling pnpm ${PNPM_VERSION} via corepack"
corepack enable
corepack prepare "pnpm@${PNPM_VERSION}" --activate
echo "pnpm $(pnpm --version)"

echo "--- :package: Installing dependencies (pnpm install --frozen-lockfile)"
pnpm install --frozen-lockfile

echo "+++ :buildkite: Running check: $*"
"$@"
