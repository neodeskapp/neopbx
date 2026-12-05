# syntax=docker/dockerfile:1.7@sha256:a57df69d0ea827fb7266491f2813635de6f17269be881f696fbfdf2d83dda33e
#
# NeoPBX's Asterisk: one build, two outputs.
#
#   docker buildx build --target tarball --output type=local,dest=dist docker/asterisk
#     writes neopbx-asterisk-<version>-linux-<arch>.tar.gz, the tree under
#     /opt/neopbx/asterisk that the native install unpacks.
#   docker buildx build --target image -t neopbx-asterisk:dev docker/asterisk
#     builds the container image from that same tarball.
#   docker buildx build --target sources --output type=local,dest=dist/src docker/asterisk
#     writes the verified source archives the build used.
#
# docs/asterisk-build.md explains the recipe. ref.sh prints the image tag for
# this recipe; get.sh pulls that image or builds it here.

# Ubuntu 22.04 has the oldest glibc (2.35) of the systems NeoPBX supports, so
# what is built here runs on all of them.
ARG BUILD_BASE=ubuntu:22.04@sha256:b000e69a50ff940390233025e7a337fb8469b509e2334fa4d018ac30f3e18cdb
ARG RUN_BASE=debian:13-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0

FROM ${BUILD_BASE} AS build
COPY packages.sh /recipe/
RUN /recipe/packages.sh
COPY versions.env /recipe/
COPY keys/ /recipe/keys/
COPY fetch.sh /recipe/
RUN /recipe/fetch.sh /recipe
COPY modules.txt build.sh bundle.sh asterisk-launcher.sh openssl.cnf sort-xml-docs.patch /recipe/
RUN /recipe/build.sh /recipe && /recipe/bundle.sh /recipe
# The recipe ref only lands in buildinfo.txt, so a new ref does not rebuild.
ARG RECIPE_REF=unknown
COPY pack.sh /recipe/
RUN /recipe/pack.sh /recipe "$RECIPE_REF"

FROM scratch AS tarball
COPY --from=build /out/ /

# The verified sources the tarball was built from, for the GPL's
# corresponding source.
FROM scratch AS sources
COPY --from=build /src/ /

FROM ${RUN_BASE} AS image
ARG RECIPE_REF=unknown
ARG ASTERISK_VERSION=unknown
# Asterisk runs as this user. Folders mounted for data must be writable by it.
ARG UID=5060
ARG GID=5060
RUN apt-get update -qq \
	&& apt-get install -y -qq --no-install-recommends ca-certificates >/dev/null \
	&& rm -rf /var/lib/apt/lists/* \
	&& groupadd --system --gid "$GID" asterisk \
	&& useradd --system --uid "$UID" --gid asterisk --home-dir /var/lib/asterisk \
		--no-create-home --shell /usr/sbin/nologin asterisk \
	&& mkdir -p /etc/asterisk /var/lib/asterisk /var/spool/asterisk /var/log/asterisk \
		/run/asterisk /var/cache/asterisk \
	&& chown asterisk:asterisk /var/lib/asterisk /var/spool/asterisk /var/log/asterisk \
		/run/asterisk /var/cache/asterisk \
	&& chmod 0750 /var/lib/asterisk /var/spool/asterisk /var/log/asterisk \
		/run/asterisk /var/cache/asterisk
RUN --mount=type=bind,from=build,source=/out,target=/out \
	tar -xzf /out/neopbx-asterisk-*-linux-*.tar.gz -C / \
	&& ln -s /opt/neopbx/asterisk/sbin/asterisk /usr/local/bin/asterisk
COPY --chmod=0755 entrypoint.sh /usr/local/bin/neopbx-asterisk
COPY --chmod=0755 healthcheck.sh /usr/local/bin/neopbx-asterisk-health

LABEL org.opencontainers.image.title="neopbx-asterisk" \
	org.opencontainers.image.description="Asterisk as NeoPBX builds it, configured by NeoPBX" \
	org.opencontainers.image.source="https://github.com/neodeskapp/neopbx" \
	org.opencontainers.image.licenses="GPL-2.0-only" \
	org.opencontainers.image.version="${ASTERISK_VERSION}" \
	io.neopbx.recipe-ref="${RECIPE_REF}"

USER asterisk
WORKDIR /var/lib/asterisk
# SIP over UDP and TCP, SIP over TLS, RTP. NeoPBX writes the real ports into
# the configuration. Asterisk's HTTP server (ARI and SIP over WebSocket) is
# not exposed: it has no TLS and listens on the loopback address only.
EXPOSE 5060/udp 5060/tcp 5061/tcp 10000-10999/udp
HEALTHCHECK --interval=10s --timeout=5s --start-period=30s --retries=3 \
	CMD ["/usr/local/bin/neopbx-asterisk-health"]
ENTRYPOINT ["/usr/local/bin/neopbx-asterisk"]
