# Infinite Rails dedicated server.
# The game itself is not in the image: it is downloaded from Steam on the first
# start and kept up to date from then on, so a new game version needs no rebuild.
FROM debian:bookworm-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates curl gosu jq tini tzdata \
        lib32gcc-s1 \
        libasound2 libatomic1 libpulse0 libx11-6 \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home --uid 1000 steam \
    && mkdir -p /opt/steamcmd /server /config /worlds /backups \
    && curl -fsSL https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz \
        | tar -xz -C /opt/steamcmd \
    && chown -R steam:steam /opt/steamcmd /server /config /worlds /backups \
    # let SteamCMD update itself now instead of on every new container
    && gosu steam env HOME=/home/steam /opt/steamcmd/steamcmd.sh +quit

COPY --chmod=755 rootfs/ /

ENV PUID=1000 \
    PGID=1000 \
    AUTO_UPDATE=true \
    UPDATE_CHECK_MINUTES=30 \
    UPDATE_WARN_MINUTES=5 \
    BACKUP_INTERVAL_MINUTES=10 \
    MAX_COPIES=12 \
    ANIMALS_ENABLED= \
    WEATHER_ENABLED=

VOLUME ["/server", "/config", "/worlds", "/backups"]

# 64888 = game, 65002 = status page (used by the in-game server list)
EXPOSE 64888/udp 65002/tcp

HEALTHCHECK --interval=30s --timeout=5s --retries=5 --start-period=20m CMD ["healthcheck"]

ENTRYPOINT ["tini", "--", "entrypoint"]
