# syntax=docker/dockerfile:1
# KIN evaluation image. Built only by .github/workflows/release.yml, inside CI, from the sealed
# source passed as the named build context "sealed". The source exists only in the build stage; the
# published image holds the stripped, capped, expiring evaluation binary and the acceptance suite.
# Pin both base images by digest before the first release (Dependabot keeps the digests current).
ARG BUILDER_IMAGE=debian:12-slim@sha256:DIGEST_TO_PIN
ARG RUNTIME_IMAGE=debian:12-slim@sha256:DIGEST_TO_PIN

FROM ${BUILDER_IMAGE} AS build
# Unix time after which the binary refuses to run (build time + 30 days), and the engine-specific cap.
ARG EVAL_EXPIRES
ARG EVAL_CAP
WORKDIR /work
COPY --from=sealed src.tar.gz /work/src.tar.gz
COPY eval/build-eval.sh /work/build-eval.sh
RUN test -n "${EVAL_EXPIRES}" \
 && mkdir -p /work/src /out \
 && tar -xzf /work/src.tar.gz -C /work/src --no-same-owner \
 && rm /work/src.tar.gz \
 && /work/build-eval.sh /work/src /out \
 && test -x /out/kin-eval \
 && printf '%s\n' "${EVAL_EXPIRES}" > /out/EXPIRES

FROM ${RUNTIME_IMAGE}
ARG EVAL_EXPIRES
LABEL org.opencontainers.image.source="https://github.com/Vlaander-LTD/kin-proof" \
      org.opencontainers.image.title="KIN evaluation build" \
      org.opencontainers.image.description="Capped evaluation build of KIN; stops working at the time in com.vlaander.eval.expires. Not licensed for production use." \
      com.vlaander.eval.expires="${EVAL_EXPIRES}"
COPY --from=build /out/kin-eval /opt/eval/bin/kin-eval
COPY --from=build /out/EXPIRES /opt/eval/EXPIRES
COPY eval/entrypoint.sh /usr/local/bin/eval-entrypoint
COPY acceptance/ /opt/eval/acceptance/
ENV PATH="/opt/eval/bin:${PATH}"
WORKDIR /opt/eval
USER 65532:65532
ENTRYPOINT ["/usr/local/bin/eval-entrypoint"]
CMD ["kin-eval", "--help"]
