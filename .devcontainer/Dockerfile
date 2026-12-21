# x86-64 Linux with what Rattle needs: gcc, Bazelisk as `bazel`, and rustup for the bootstrap.
FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends build-essential gawk \
 && rm -rf /var/lib/apt/lists/*

ARG BAZELISK_VERSION=v1.31.0
ARG BAZELISK_SHA256=37c6c243a5a0d2cb6a16a74012c108c47ae9eb5c0455251881e66e7f393a4ce1
RUN curl -fsSL -o /usr/local/bin/bazel \
      "https://github.com/bazelbuild/bazelisk/releases/download/${BAZELISK_VERSION}/bazelisk-linux-amd64" \
 && echo "${BAZELISK_SHA256}  /usr/local/bin/bazel" | sha256sum --check \
 && chmod +x /usr/local/bin/bazel

USER vscode
# Rattle's antt folder names the Rust toolchain, which rustup installs on first use.
RUN curl -fsSL https://sh.rustup.rs | sh -s -- -y --profile minimal --default-toolchain none \
 && mkdir -p /home/vscode/.cache/bazel /home/vscode/.cache/bazelisk
ENV PATH=/home/vscode/.cargo/bin:$PATH
