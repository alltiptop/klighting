# SPDX-License-Identifier: GPL-3.0-or-later
FROM archlinux:base

COPY packages.arch install.sh /ci/
RUN bash /ci/install.sh

ENV LANG=C.UTF-8 HOME=/home/builder
WORKDIR /workspace
USER builder
