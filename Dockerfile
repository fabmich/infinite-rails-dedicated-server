FROM ubuntu:22.04

RUN apt-get update && apt-get install -y --no-install-recommends \
    libc6 \
    libstdc++6 \
    libgcc-s1 \
    libx11-6 \
    libxcursor1 \
    libxrandr2 \
    libxinerama1 \
    libxi6 \
    libasound2 \
    libgconf-2-4 \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /server

COPY --chmod=755 InfiniteRailsServerLinux/ ./

EXPOSE 64888/udp
EXPOSE 64888/tcp
EXPOSE 65002/tcp

ENTRYPOINT ["./InfiniteRailsServerLinux"]
