# Which build of the bridge to package. A release passes its own tag so the
# add-on always contains the binary built from the tagged commit.
ARG APP_TAG=latest
FROM ghcr.io/bsaverino/govee2mqtt:${APP_TAG} AS govee2mqtt
FROM ghcr.io/home-assistant/base-debian:bookworm
COPY run.sh /run.sh
COPY --from=govee2mqtt /app/govee /app/
COPY --from=govee2mqtt /app/assets /app/assets/
COPY --from=govee2mqtt /app/AmazonRootCA1.pem /app/
CMD [ "/run.sh" ]

LABEL \
    org.opencontainers.image.title="Home Assistant Add-on: Govee to MQTT Bridge" \
    org.opencontainers.image.description="Acts as a bridge between Govee devices and Home Assistant, via the Home Assistant MQTT Integration." \
    org.opencontainers.image.source="https://github.com/bsaverino/govee2mqtt" \
    org.opencontainers.image.licenses="MIT"
