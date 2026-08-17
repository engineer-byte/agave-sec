#!/usr/bin/env bash
#
# Cloud Agent install script for the Agave (Solana) monorepo.
#
# Installs the system packages required to build the workspace and pre-fetches
# all Rust crate dependencies. It is idempotent and safe to run repeatedly.
#
set -euo pipefail

cd "$(dirname "$0")/.."

# System packages required to build Agave. Mirrors ci/docker/Dockerfile and the
# Ubuntu instructions in README.md. Only the packages missing from the base
# image are strictly required, but installing the full set keeps the environment
# reproducible regardless of the base image.
#
# libstdc++-14-dev is additionally required because the default C/C++ compiler
# on the base image is clang, which looks for GCC 14's libstdc++ headers when
# building the vendored `protobuf-src` crate. Without it, that build fails with
# "A compiler with support for C++11 language features is required".
export DEBIAN_FRONTEND=noninteractive
sudo apt-get update
sudo apt-get install --no-install-recommends -y \
  libssl-dev \
  libudev-dev \
  pkg-config \
  zlib1g-dev \
  llvm \
  clang \
  cmake \
  make \
  libprotobuf-dev \
  protobuf-compiler \
  libclang-dev \
  libhidapi-dev \
  libusb-1.0-0-dev \
  lld \
  jq \
  libstdc++-14-dev

# Running a validator (e.g. scripts/run.sh / solana-test-validator) requires a
# high open-file limit. agave-validator raises RLIMIT_NOFILE to 1,000,000 and
# aborts if the hard limit is lower. Raise the limit durably for the runtime
# user. fs.nr_open on the base image already permits this value.
sudo tee /etc/security/limits.d/90-agave-nofile.conf >/dev/null <<'EOF'
*     soft nofile 1000000
*     hard nofile 1000000
root  soft nofile 1000000
root  hard nofile 1000000
EOF

# The pinned toolchain in rust-toolchain.toml is installed automatically by the
# cargo wrapper on first use. Pre-fetch every workspace dependency so builds and
# tests can run without further network access.
./cargo fetch --locked
