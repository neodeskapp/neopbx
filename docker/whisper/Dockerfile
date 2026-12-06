# Builds whisper.cpp's command line program, whisper-cli, as one static
# binary for the local speech-to-text engine (docs/speech.md). The source
# is the commit docker/whisper/source.env pins; the build runs on the same
# Alpine as the server image, so the binary is linked against musl and
# needs no library on the machine that runs it.
#
#   docker/whisper/build.sh <out folder>
#
# The binary goes into an archive with whisper.cpp's licence; the Speech
# engine workflow publishes it per architecture.
ARG BASE=alpine:3.24@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf
FROM ${BASE} AS build
RUN apk add --no-cache build-base cmake git
ARG WHISPER_REPOSITORY
ARG WHISPER_COMMIT
ARG TARGETARCH
RUN git init -q /src && cd /src \
	&& git remote add origin "$WHISPER_REPOSITORY" \
	&& git fetch -q --depth 1 origin "$WHISPER_COMMIT" \
	&& git checkout -q FETCH_HEAD \
	&& test "$(git rev-parse HEAD)" = "$WHISPER_COMMIT"
# No native CPU tuning: the binary must run on other machines than the
# builder. amd64 needs AVX2 and FMA (x86-64-v3); the server checks the
# CPU before it offers the engine. OpenMP is off: ggml's own thread pool
# works in a static binary.
RUN set -eu; \
	case "$TARGETARCH" in \
	amd64) cpu="-DGGML_AVX=ON -DGGML_AVX2=ON -DGGML_FMA=ON -DGGML_F16C=ON -DGGML_BMI2=ON" ;; \
	arm64) cpu="" ;; \
	*) echo "unsupported architecture $TARGETARCH" >&2; exit 1 ;; \
	esac; \
	cmake -S /src -B /build -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=OFF \
		-DGGML_NATIVE=OFF -DGGML_OPENMP=OFF $cpu \
		-DWHISPER_BUILD_TESTS=OFF -DWHISPER_BUILD_EXAMPLES=ON -DWHISPER_SDL2=OFF -DWHISPER_CURL=OFF \
		-DCMAKE_EXE_LINKER_FLAGS="-static" > /dev/null; \
	cmake --build /build --config Release -j "$(nproc)" --target whisper-cli > /dev/null; \
	strip /build/bin/whisper-cli; \
	/build/bin/whisper-cli --help > /dev/null
RUN mkdir /out && cp /build/bin/whisper-cli /out/ && cp /src/LICENSE /out/LICENSE \
	&& (cd /src && git rev-parse HEAD) > /out/COMMIT

FROM scratch
COPY --from=build /out/ /
