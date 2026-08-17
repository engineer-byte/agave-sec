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
  jq

# The pinned toolchain in rust-toolchain.toml is installed automatically by the
# cargo wrapper on first use. Pre-fetch every workspace dependency so builds and
# tests can run without further network access.
./cargo fetch --locked
