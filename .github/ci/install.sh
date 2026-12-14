#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail

# Run only while building the CI image, never on the developer's host.
# Keep licenses, headers, QML plugins and translations used by the test suite.
sed -i '/^\[options\]/a NoExtract = usr/share/doc/* usr/share/man/* usr/share/info/* usr/share/cmake/Help/* usr/share/wallpapers/*' /etc/pacman.conf
mapfile -t packages < /ci/packages.arch
pacman -Syu --noconfirm --needed --disable-download-timeout "${packages[@]}"
find /var/cache/pacman/pkg -mindepth 1 -delete
useradd --create-home --uid 1001 builder
mkdir -p /opt/klighting-ci
pacman -Q > /opt/klighting-ci/packages.txt
LC_ALL=C pacman -Qi | awk '/^Name / { name=$3 } /^Installed Size/ { print name, $4, $5 }' \
    > /opt/klighting-ci/package-sizes.txt
