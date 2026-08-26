#!/bin/sh
set -e

SUITE="$1"

# Put organisation-specific customisation here: extra repos, branding,
# systemd units, config files, etc. Left empty on purpose.

# --- optional: pull fresher dev-tool versions from latest-debs -------------
# Debian stable freezes packages at release time. latest-debs.github.io
# repackages fast-moving CLI tools (uv, neovim, lazygit, ripgrep, ...) within
# hours of upstream release, signed and served over a real apt repo.
# Uncomment to add it:
#
# install -d -m 0755 /etc/apt/keyrings
# curl -fsSL https://raw.githubusercontent.com/latest-debs/apt-repo/main/latest-debs.asc \
#   | gpg --dearmor --yes -o /etc/apt/keyrings/latest-debs.gpg
# echo "deb [signed-by=/etc/apt/keyrings/latest-debs.gpg] https://latest-debs.ranjithraj.workers.dev/ ${SUITE} main" \
#   > /etc/apt/sources.list.d/latest-debs.list
# apt-get update
# apt-get install -y --no-install-recommends uv neovim lazygit
