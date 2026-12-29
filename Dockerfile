# VitaSDK SoftFP with GCC 10.3, as published before February 2026.
FROM --platform=linux/amd64 ubuntu:24.04

ENV VITASDK=/usr/local/vitasdk
ENV PATH=/usr/local/vitasdk/bin:$PATH

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl git make cmake pkgconf python3 bzip2 xz-utils file

# Toolchain built 2025-12-27, verified by checksum
RUN curl -fsSL -o /tmp/sdk.tar.bz2 https://github.com/vitasdk-softfp/autobuilds/releases/download/master-linux-v2.22/vitasdk-x86_64-linux-gnu-2025-12-27_21-40-50.tar.bz2 \
    && echo "653f566c4c42e6542ef50ab82f456dc583bd0571201d9f11dc31802626a59901  /tmp/sdk.tar.bz2" | sha256sum -c - \
    && mkdir -p $VITASDK \
    && tar xjf /tmp/sdk.tar.bz2 -C $VITASDK --strip-components=1 \
    && rm /tmp/sdk.tar.bz2

# SDK libraries from the SoftFP fork (its "master" package release)
RUN git clone https://github.com/vitasdk-softfp/vdpm.git /tmp/vdpm \
    && cd /tmp/vdpm \
    && git checkout e255587d4deff255db68fcb73f4e05a82751de15 \
    && bash ./install-all.sh \
    && rm -rf /tmp/vdpm

RUN git config --system --add safe.directory '*'
WORKDIR /vita-dev/bgda-vita
