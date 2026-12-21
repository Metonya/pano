# oven/bun 1.4.4
FROM oven/bun:1.4.4@sha256:1d22548f177f4ff38e0c15baa3c2c46c6c2060ba2d1bc573bb4720b407548f1d AS build
WORKDIR /app
COPY . .
RUN bun install --frozen-lockfile --ignore-scripts && bun run build:bin && mkdir -p /app/empty-data

# distroless cc-debian13 nonroot, 2026-12-21
FROM gcr.io/distroless/cc-debian13:nonroot@sha256:147226966a55b5d45e282d5c504872f2b0abcc2ef2a3a7eba44f8e175f872bdd
ENV PANO_HOST=0.0.0.0 PANO_DATA_DIR=/data
COPY --from=build /app/dist/pano /usr/local/bin/pano
COPY --from=build --chown=nonroot:nonroot /app/empty-data /data
USER nonroot
VOLUME ["/data"]
EXPOSE 7777
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 CMD ["/usr/local/bin/pano", "healthcheck"]
ENTRYPOINT ["/usr/local/bin/pano"]
CMD ["serve"]
