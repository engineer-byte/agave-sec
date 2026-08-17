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

# Note: running a validator (scripts/run.sh or solana-test-validator) requires a
# high open-file limit. agave-validator raises RLIMIT_NOFILE to 1,000,000 and
# aborts if the hard limit is lower (the base image default is 524288). The
# container's PAM limits cannot be changed durably from here, so raise it for the
# current shell right before running a validator, e.g.:
#   sudo prlimit --nofile=1000000:1000000 --pid $$ && ulimit -n 1000000
# fs.nr_open on the base image already permits 1,000,000. Building and testing
# the workspace do not need this.

# The pinned toolchain in rust-toolchain.toml is installed automatically by the
# cargo wrapper on first use. Pre-fetch every workspace dependency so builds and
# tests can run without further network access.
./cargo fetch --locked
