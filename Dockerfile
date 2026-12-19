# rattlec: Rattle's compiler, built, with Bazel and a warm cache of the
# standard library's proofs. The context needs rattle-src.tar.zst, which
# pack.sh makes and the workflow downloads from this repository's releases.
FROM debian:trixie-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl git python3 build-essential zstd \
    && rm -rf /var/lib/apt/lists/* \
    && curl -fsSL -o /usr/local/bin/bazel \
        https://github.com/bazelbuild/bazelisk/releases/latest/download/bazelisk-linux-amd64 \
    && chmod +x /usr/local/bin/bazel

# Bazelisk keeps Bazel here and not under HOME, which a CI job replaces.
ENV BAZELISK_HOME=/opt/bazelisk
ENV RATTLE=/opt/rattle-src/rattle

RUN --mount=type=bind,source=rattle-src.tar.zst,target=/tmp/rattle-src.tar.zst \
    mkdir -p /opt/rattle-src && tar --zstd -xf /tmp/rattle-src.tar.zst -C /opt/rattle-src \
    && ln -s /opt/rattle-src/rattle/build/rattle /usr/local/bin/rattle \
    && rattle --help > /dev/null

COPY bazelrc /etc/bazel.bazelrc
COPY warm /opt/warm

# Builds a small library, a test and an O3 executable, which checks the
# standard library's proofs. Their results stay in Bazel's output base, which
# /etc/bazel.bazelrc has every later build use.
RUN cd /opt/warm && bazel test //... && bazel run //hello && bazel shutdown \
    && rm -rf /root/.cache && du -sh /opt/bazel/output /opt/bazelisk

ARG RATTLE_COMMIT=unknown
LABEL org.opencontainers.image.source="https://github.com/chalfel/rattlec" \
      org.opencontainers.image.description="Rattle's compiler, built, with Bazel and a warm cache of the standard library's proofs" \
      org.opencontainers.image.licenses="Apache-2.0" \
      dev.rattle.commit="${RATTLE_COMMIT}"
WORKDIR /work
