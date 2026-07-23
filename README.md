# Infinite Rails Server Docker

Simple Docker setup for self-hosting an Infinite Rails dedicated server.

## Start

```bash
docker compose up -d
```

## Optional backups

The game does not include built-in rotation for multiple save backups, so this project includes an optional backup sidecar container.

When enabled, it periodically copies world data into `./World_backups` so you can keep multiple restore points. If you do not want backups, just comment out or remove the `infinite-rails-backup-job` service from `docker-compose.yaml`.


## Building your own image

This repository does not include the game server files. You can download them from the official game website, which links to the Google Drive archive.

Extract the server files into the project root so they are available at:

```text
./InfiniteRailsServerLinux
```

This matches the path expected by the `Dockerfile`.
