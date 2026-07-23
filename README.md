# Infinite Rails Server Docker

Simple Docker setup for self-hosting an Infinite Rails dedicated server.

## Start

```bash
docker compose up -d
```

## Optional backups

The game does not include built-in rotation for multiple save backups, so this project includes an optional backup sidecar container.

When enabled, it periodically copies world data into `./World_backups` so you can keep multiple restore points. If you do not want backups, just comment out or remove the `infinite-rails-backup-job` service from `docker-compose.yaml`.
