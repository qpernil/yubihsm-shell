#!/usr/bin/env bash
# Shared by the authentication and SunPKCS11 integration jobs.
set -euo pipefail

prefix=${1:?Expected an absolute OpenSSL installation prefix}
version=3.5.10
sha256=809c73022dfbda5dc7c6c6908cb838d59cbbace61c02f4e6b5cbf0b3c456ca03
release=openssl-$version

cd "$RUNNER_TEMP"
curl -fsSL --retry 3 -o "$release.tar.gz" \
  "https://github.com/openssl/openssl/releases/download/$release/$release.tar.gz"
echo "$sha256  $release.tar.gz" | sha256sum -c -
tar -xzf "$release.tar.gz"
cd "$release"
./Configure enable-fips no-tests linux-x86_64 shared \
  --prefix="$prefix" --openssldir="$prefix/ssl" --libdir=lib
make -j"$(nproc)"
make install_sw install_ssldirs install_fips
